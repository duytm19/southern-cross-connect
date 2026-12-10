package terratest

import (
	"testing"

	"github.com/stretchr/testify/require"
)

func TestBootstrapPlanStagingAndProd(t *testing.T) {
	t.Parallel()

	for _, env := range []string{"staging", "prod"} {
		env := env
		t.Run(env, func(t *testing.T) {
			t.Parallel()

			dir := stageTerraformDir(t, "infrastructure/terraform/bootstrap", map[string]string{
				"override.tf": mockBootstrapProviderOverrideTF,
			})

			plan := planModule(t, dir, map[string]interface{}{
				"env":        env,
				"account_id": testAccountID,
			})

			// 3 rotating KMS CMKs (state, primary, dr)
			for _, addr := range []string{"aws_kms_key.state", "aws_kms_key.primary", "aws_kms_key.dr"} {
				after := plannedAfterValues(t, plan, addr)
				require.Equal(t, true, after["enable_key_rotation"], addr)
				require.Equal(t, float64(30), after["deletion_window_in_days"], addr)
			}

			// DR KMS key uses aws.dr provider config
			drKeyCfg := findConfigResource(t, plan, "aws_kms_key.dr")
			require.Equal(t, "aws.dr", drKeyCfg.ProviderConfigKey)

			// S3 remote state bucket
			expectedBucket := "southerncross-tfstate-" + env + "-" + testAccountID
			s3Bucket := plannedAfterValues(t, plan, "aws_s3_bucket.tfstate")
			require.Equal(t, expectedBucket, s3Bucket["bucket"])

			// Versioning enabled
			versioning := plannedAfterValues(t, plan, "aws_s3_bucket_versioning.tfstate")
			vCfg := versioning["versioning_configuration"].([]interface{})[0].(map[string]interface{})
			require.Equal(t, "Enabled", vCfg["status"])

			// KMS CMK SSE referencing state KMS key
			sseCfg := findConfigResource(t, plan, "aws_s3_bucket_server_side_encryption_configuration.tfstate")
			ruleBlocks := sseCfg.Expressions["rule"].NestedBlocks
			require.Len(t, ruleBlocks, 1)
			defaultBlocks := ruleBlocks[0]["apply_server_side_encryption_by_default"].NestedBlocks
			require.Len(t, defaultBlocks, 1)
			require.Equal(t, "aws:kms", defaultBlocks[0]["sse_algorithm"].ConstantValue)
			require.Contains(t, defaultBlocks[0]["kms_master_key_id"].References, "aws_kms_key.state.arn")

			// Public Access Block all true
			pab := plannedAfterValues(t, plan, "aws_s3_bucket_public_access_block.tfstate")
			require.Equal(t, true, pab["block_public_acls"])
			require.Equal(t, true, pab["block_public_policy"])
			require.Equal(t, true, pab["ignore_public_acls"])
			require.Equal(t, true, pab["restrict_public_buckets"])

			// Bucket policy denies non-TLS transport
			assertDenyInsecureTransportBucketPolicy(
				t,
				plan,
				"data.aws_iam_policy_document.tfstate_bucket_policy",
				"aws_s3_bucket_policy.tfstate",
				"aws_s3_bucket.tfstate.arn",
			)

			// DynamoDB lock table
			ddb := plannedAfterValues(t, plan, "aws_dynamodb_table.lock")
			require.Equal(t, "terraform-state-lock", ddb["name"])
			require.Equal(t, "LockID", ddb["hash_key"])
			require.Equal(t, "PAY_PER_REQUEST", ddb["billing_mode"])
			pitr := ddb["point_in_time_recovery"].([]interface{})[0].(map[string]interface{})
			require.Equal(t, true, pitr["enabled"])
			sse := ddb["server_side_encryption"].([]interface{})[0].(map[string]interface{})
			require.Equal(t, true, sse["enabled"])

			ddbCfg := findConfigResource(t, plan, "aws_dynamodb_table.lock")
			ddbSSEBlocks := ddbCfg.Expressions["server_side_encryption"].NestedBlocks
			require.Len(t, ddbSSEBlocks, 1)
			require.Contains(t, ddbSSEBlocks[0]["kms_key_arn"].References, "aws_kms_key.state.arn")

			// Contract outputs present
			for _, outName := range []string{
				"state_bucket_name",
				"state_lock_table_name",
				"state_kms_key_arn",
				"primary_kms_cmk_arn",
				"dr_kms_cmk_arn",
			} {
				_, exists := plan.RawPlan.Config.RootModule.Outputs[outName]
				require.Truef(t, exists, "missing contract output %q", outName)
			}
		})
	}
}

func TestBootstrapVariableValidation(t *testing.T) {
	t.Parallel()

	dir := stageTerraformDir(t, "infrastructure/terraform/bootstrap", map[string]string{
		"override.tf": mockBootstrapProviderOverrideTF,
	})

	err := planModuleExpectError(t, dir, map[string]interface{}{
		"env":        "dev",
		"account_id": testAccountID,
	})
	require.Error(t, err)
	require.Contains(t, err.Error(), "staging")

	err = planModuleExpectError(t, dir, map[string]interface{}{
		"env":                  "staging",
		"account_id":           testAccountID,
		"deletion_window_days": 5,
	})
	require.Error(t, err)
	require.Contains(t, err.Error(), "deletion_window_days")

	err = planModuleExpectError(t, dir, map[string]interface{}{
		"env":                  "staging",
		"account_id":           testAccountID,
		"deletion_window_days": 31,
	})
	require.Error(t, err)
	require.Contains(t, err.Error(), "deletion_window_days")
}
