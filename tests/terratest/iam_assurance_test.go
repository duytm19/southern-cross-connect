package terratest

import (
	"encoding/json"
	"os"
	"path/filepath"
	"regexp"
	"strings"
	"testing"

	"github.com/stretchr/testify/require"
)

var contractExplicitDenies = []string{
	"iam:CreateUser",
	"iam:CreateAccessKey",
	"iam:DeleteRolePermissionsBoundary",
	"iam:PutRolePermissionsBoundary",
	"cloudtrail:StopLogging",
	"cloudtrail:DeleteTrail",
	"kms:ScheduleKeyDeletion",
}

type iamPolicyDocument struct {
	Version   string         `json:"Version"`
	Statement []iamStatement `json:"Statement"`
}

type iamStatement struct {
	Sid      string      `json:"Sid"`
	Effect   string      `json:"Effect"`
	Action   interface{} `json:"Action"`
	Resource interface{} `json:"Resource"`
}

func toStringSlice(v interface{}) []string {
	switch val := v.(type) {
	case string:
		return []string{val}
	case []interface{}:
		out := make([]string, 0, len(val))
		for _, item := range val {
			if s, ok := item.(string); ok {
				out = append(out, s)
			}
		}
		return out
	default:
		return nil
	}
}

func iamActionMatches(pattern, action string) bool {
	if pattern == "*" {
		return true
	}
	if strings.HasSuffix(pattern, "*") {
		return strings.HasPrefix(strings.ToLower(action), strings.ToLower(strings.TrimSuffix(pattern, "*")))
	}
	return strings.EqualFold(pattern, action)
}

func evaluateWithBoundary(identity iamPolicyDocument, boundary iamPolicyDocument, action string) string {
	evalSingle := func(doc iamPolicyDocument) (allowed bool, explicitDeny bool) {
		for _, st := range doc.Statement {
			actions := toStringSlice(st.Action)
			resources := toStringSlice(st.Resource)
			resMatch := false
			for _, r := range resources {
				if r == "*" {
					resMatch = true
					break
				}
			}
			if !resMatch {
				continue
			}
			for _, a := range actions {
				if iamActionMatches(a, action) {
					if st.Effect == "Deny" {
						explicitDeny = true
					} else if st.Effect == "Allow" {
						allowed = true
					}
				}
			}
		}
		return allowed, explicitDeny
	}

	idAllow, idDeny := evalSingle(identity)
	bAllow, bDeny := evalSingle(boundary)
	if idDeny || bDeny {
		return "ExplicitDeny"
	}
	if idAllow && bAllow {
		return "Allowed"
	}
	return "ImplicitDeny"
}

func TestIAMAssurancePlanAndBoundary(t *testing.T) {
	t.Parallel()

	dir := stageTerraformDir(t, "infrastructure/terraform/modules/iam-assurance", map[string]string{
		"provider_test.tf": mockProviderOverrideTF,
	})

	plan := planModule(t, dir, map[string]interface{}{
		"env":                 "staging",
		"primary_kms_cmk_arn": testPrimaryKMSCMKARN,
		"account_id":          testAccountID,
	})

	// INV-5: Every IAM role must attach assurance_boundary in RawPlan.Config
	roles := resourcesOfType(plan, "aws_iam_role")
	require.NotEmpty(t, roles)
	for addr := range roles {
		cfg := findConfigResource(t, plan, addr)
		assertExpressionReferences(t, cfg, "permissions_boundary", "aws_iam_policy.assurance_boundary.arn")
	}

	// Verify SSM instance profile references ssm_bridge role
	profileCfg := findConfigResource(t, plan, "aws_iam_instance_profile.ssm_bridge")
	assertExpressionReferences(t, profileCfg, "role", "aws_iam_role.ssm_bridge.name")

	// Verify SSM audit S3 bucket configuration
	auditBucket := plannedAfterValues(t, plan, "aws_s3_bucket.ssm_audit")
	require.Equal(t, "southerncross-staging-ssm-audit-"+testAccountID, auditBucket["bucket"])

	versioning := plannedAfterValues(t, plan, "aws_s3_bucket_versioning.ssm_audit")
	vCfg := versioning["versioning_configuration"].([]interface{})[0].(map[string]interface{})
	require.Equal(t, "Enabled", vCfg["status"])

	sse := plannedAfterValues(t, plan, "aws_s3_bucket_server_side_encryption_configuration.ssm_audit")
	rule := sse["rule"].([]interface{})[0].(map[string]interface{})
	def := rule["apply_server_side_encryption_by_default"].([]interface{})[0].(map[string]interface{})
	require.Equal(t, "aws:kms", def["sse_algorithm"])
	require.Equal(t, testPrimaryKMSCMKARN, def["kms_master_key_id"])

	pab := plannedAfterValues(t, plan, "aws_s3_bucket_public_access_block.ssm_audit")
	require.Equal(t, true, pab["block_public_acls"])
	require.Equal(t, true, pab["block_public_policy"])
	require.Equal(t, true, pab["ignore_public_acls"])
	require.Equal(t, true, pab["restrict_public_buckets"])

	assertDenyInsecureTransportBucketPolicy(
		t,
		plan,
		"data.aws_iam_policy_document.ssm_audit_bucket_policy",
		"aws_s3_bucket_policy.ssm_audit",
		"aws_s3_bucket.ssm_audit.arn",
	)

	// Contract outputs present
	for _, outName := range []string{
		"assurance_boundary_policy_arn",
		"ssm_bridge_instance_profile_name",
		"ssm_session_audit_bucket_name",
	} {
		_, exists := plan.RawPlan.Config.RootModule.Outputs[outName]
		require.Truef(t, exists, "missing contract output %q", outName)
	}
}

func TestIAMAssuranceBoundaryNegativeEvaluation(t *testing.T) {
	t.Parallel()

	dir := stageTerraformDir(t, "infrastructure/terraform/modules/iam-assurance", map[string]string{
		"provider_test.tf": mockProviderOverrideTF,
	})

	plan := planModule(t, dir, map[string]interface{}{
		"env":                 "staging",
		"primary_kms_cmk_arn": testPrimaryKMSCMKARN,
		"account_id":          testAccountID,
	})

	boundaryPolicyRes := plannedAfterValues(t, plan, "aws_iam_policy.assurance_boundary")
	var boundary iamPolicyDocument
	require.NoError(t, json.Unmarshal([]byte(boundaryPolicyRes["policy"].(string)), &boundary))

	// Even with an overly broad Allow * identity policy, boundary MUST explicitly deny all 7 contract actions.
	adminIdentityPolicy := iamPolicyDocument{
		Version: "2012-10-17",
		Statement: []iamStatement{
			{
				Effect:   "Allow",
				Action:   "*",
				Resource: "*",
			},
		},
	}

	for _, deniedAction := range contractExplicitDenies {
		decision := evaluateWithBoundary(adminIdentityPolicy, boundary, deniedAction)
		require.Equalf(t, "ExplicitDeny", decision, "expected ExplicitDeny for %s", deniedAction)
	}

	// Verify permitted platform operations remain allowed under the boundary
	for _, allowedAction := range []string{"ssm:StartSession", "s3:PutObject", "kms:Decrypt"} {
		decision := evaluateWithBoundary(adminIdentityPolicy, boundary, allowedAction)
		require.Equalf(t, "Allowed", decision, "expected Allowed for %s", allowedAction)
	}

	// Sanity-check no SSH key/port artifacts exist in iam-assurance directory
	matches, err := filepath.Glob(filepath.Join(repoRoot(t), "infrastructure/terraform/modules/iam-assurance/*.tf"))
	require.NoError(t, err)
	require.NotEmpty(t, matches)

	port22Pattern := regexp.MustCompile(`(?m)^[^#]*\b(?:from_port|to_port|port)\s*=\s*22\b`)
	sshRulePattern := regexp.MustCompile(`(?im)^[^#]*(aws_key_pair|ssh_port_22\s*=\s*true|ingress\s*\{)`)
	for _, tfPath := range matches {
		raw, err := os.ReadFile(tfPath)
		require.NoError(t, err)
		content := string(raw)
		require.NotContainsf(t, content, "aws_key_pair", "unexpected aws_key_pair in %s", tfPath)
		require.Falsef(t, port22Pattern.MatchString(content), "unexpected port 22 rule in %s", tfPath)
		require.Falsef(t, sshRulePattern.MatchString(content), "unexpected SSH/ingress artifact in %s", tfPath)
	}
}
