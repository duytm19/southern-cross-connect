package terratest

import (
	"os"
	"path/filepath"
	"strings"
	"testing"

	"github.com/gruntwork-io/terratest/modules/terraform"
	tfjson "github.com/hashicorp/terraform-json"
	"github.com/stretchr/testify/require"
)

const (
	testAccountID          = "123456789012"
	testPrimaryKMSCMKARN   = "arn:aws:kms:ap-southeast-2:123456789012:key/11111111-2222-3333-4444-555555555555"
	testDRKMSCMKARN        = "arn:aws:kms:ap-southeast-4:123456789012:key/aaaaaaaa-bbbb-cccc-dddd-eeeeeeeeeeee"
	testAssuranceBoundary  = "arn:aws:iam::123456789012:policy/assurance_boundary-staging"
	testCloudFrontPrefixID = "pl-0123456789abcdef0"
)

const mockProviderOverrideTF = `
provider "aws" {
  region                      = "ap-southeast-2"
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  access_key                  = "mock"
  secret_key                  = "mock"
}
`

const mockBootstrapProviderOverrideTF = `
provider "aws" {
  region                      = var.aws_region
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  access_key                  = "mock"
  secret_key                  = "mock"
}

provider "aws" {
  alias                       = "dr"
  region                      = var.dr_region
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  access_key                  = "mock"
  secret_key                  = "mock"
}
`

func repoRoot(t *testing.T) string {
	t.Helper()
	wd, err := os.Getwd()
	require.NoError(t, err)

	dir := wd
	for {
		if _, err := os.Stat(filepath.Join(dir, "infrastructure", "terraform")); err == nil {
			return dir
		}
		parent := filepath.Dir(dir)
		if parent == dir {
			t.Fatalf("could not locate repository root from %s", wd)
		}
		dir = parent
	}
}

func localPluginDir(t *testing.T) string {
	t.Helper()
	candidate := filepath.Join(repoRoot(t), "infrastructure", "terraform", "bootstrap", ".terraform", "providers")
	if info, err := os.Stat(candidate); err == nil && info.IsDir() {
		return candidate
	}
	return ""
}

func stageTerraformDir(t *testing.T, relPath string, extraFiles map[string]string) string {
	t.Helper()
	srcDir := filepath.Join(repoRoot(t), relPath)
	dstDir := t.TempDir()

	entries, err := os.ReadDir(srcDir)
	require.NoError(t, err)

	for _, entry := range entries {
		if entry.IsDir() || !strings.HasSuffix(entry.Name(), ".tf") {
			continue
		}
		content, err := os.ReadFile(filepath.Join(srcDir, entry.Name()))
		require.NoError(t, err)
		err = os.WriteFile(filepath.Join(dstDir, entry.Name()), content, 0o600)
		require.NoError(t, err)
	}

	for name, content := range extraFiles {
		err := os.WriteFile(filepath.Join(dstDir, name), []byte(content), 0o600)
		require.NoError(t, err)
	}

	return dstDir
}

func newTerraformOptions(t *testing.T, dir string, vars map[string]interface{}) *terraform.Options {
	t.Helper()
	opts := &terraform.Options{
		TerraformDir: dir,
		Vars:         vars,
		NoColor:      true,
		PlanFilePath: filepath.Join(dir, "tfplan.out"),
	}
	if pluginDir := localPluginDir(t); pluginDir != "" {
		opts.PluginDir = pluginDir
	}
	return opts
}

func planModule(t *testing.T, dir string, vars map[string]interface{}) *terraform.PlanStruct {
	t.Helper()
	opts := newTerraformOptions(t, dir, vars)
	return terraform.InitAndPlanAndShowWithStruct(t, opts)
}

func planModuleExpectError(t *testing.T, dir string, vars map[string]interface{}) error {
	t.Helper()
	opts := newTerraformOptions(t, dir, vars)
	_, err := terraform.InitAndPlanE(t, opts)
	return err
}

func findConfigResource(t *testing.T, plan *terraform.PlanStruct, address string) *tfjson.ConfigResource {
	t.Helper()
	require.NotNil(t, plan.RawPlan)
	require.NotNil(t, plan.RawPlan.Config)
	require.NotNil(t, plan.RawPlan.Config.RootModule)

	for _, res := range plan.RawPlan.Config.RootModule.Resources {
		if res.Address == address {
			return res
		}
	}
	t.Fatalf("config resource %q not found in RawPlan.Config.RootModule", address)
	return nil
}

func assertExpressionReferences(t *testing.T, res *tfjson.ConfigResource, attr string, expectedRef string) {
	t.Helper()
	expr, ok := res.Expressions[attr]
	require.Truef(t, ok, "resource %s missing expression %q", res.Address, attr)
	require.Containsf(t, expr.References, expectedRef,
		"resource %s attribute %q references %v do not contain %q",
		res.Address, attr, expr.References, expectedRef,
	)
}

func plannedAfterValues(t *testing.T, plan *terraform.PlanStruct, address string) map[string]interface{} {
	t.Helper()
	rc, ok := plan.ResourceChangesMap[address]
	require.Truef(t, ok, "resource change %q not found in plan", address)
	require.NotNil(t, rc.Change)
	after, ok := rc.Change.After.(map[string]interface{})
	require.Truef(t, ok, "resource %q Change.After is not a map", address)
	return after
}

func resourcesOfType(plan *terraform.PlanStruct, resourceType string) map[string]map[string]interface{} {
	out := make(map[string]map[string]interface{})
	for addr, rc := range plan.ResourceChangesMap {
		if rc.Type != resourceType || rc.Change == nil {
			continue
		}
		if after, ok := rc.Change.After.(map[string]interface{}); ok {
			out[addr] = after
		}
	}
	return out
}

func assertDenyInsecureTransportBucketPolicy(
	t *testing.T,
	plan *terraform.PlanStruct,
	policyDocAddr string,
	bucketPolicyAddr string,
	bucketARNRef string,
) {
	t.Helper()

	docCfg := findConfigResource(t, plan, policyDocAddr)
	stmtExpr, ok := docCfg.Expressions["statement"]
	require.Truef(t, ok, "%s missing statement block", policyDocAddr)
	require.Len(t, stmtExpr.NestedBlocks, 1)

	stmt := stmtExpr.NestedBlocks[0]
	require.Equal(t, "Deny", stmt["effect"].ConstantValue)
	require.Contains(t, stmt["actions"].ConstantValue, "s3:*")
	require.Contains(t, stmt["resources"].References, bucketARNRef)

	condExpr, ok := stmt["condition"]
	require.Truef(t, ok, "%s missing condition block", policyDocAddr)
	require.Len(t, condExpr.NestedBlocks, 1)
	cond := condExpr.NestedBlocks[0]
	require.Equal(t, "Bool", cond["test"].ConstantValue)
	require.Equal(t, "aws:SecureTransport", cond["variable"].ConstantValue)
	require.Equal(t, []interface{}{"false"}, cond["values"].ConstantValue)

	bpCfg := findConfigResource(t, plan, bucketPolicyAddr)
	assertExpressionReferences(t, bpCfg, "policy", policyDocAddr+".json")
}
