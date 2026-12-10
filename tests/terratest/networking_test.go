package terratest

import (
	"fmt"
	"testing"

	"github.com/stretchr/testify/require"
)

var expectedInterfaceVPCEServices = []string{
	"com.amazonaws.ap-southeast-2.kms",
	"com.amazonaws.ap-southeast-2.secretsmanager",
	"com.amazonaws.ap-southeast-2.ssm",
	"com.amazonaws.ap-southeast-2.ssmmessages",
	"com.amazonaws.ap-southeast-2.ec2messages",
	"com.amazonaws.ap-southeast-2.logs",
	"com.amazonaws.ap-southeast-2.ecr.api",
	"com.amazonaws.ap-southeast-2.ecr.dkr",
	"com.amazonaws.ap-southeast-2.sqs",
	"com.amazonaws.ap-southeast-2.events",
	"com.amazonaws.ap-southeast-2.sts",
	"com.amazonaws.ap-southeast-2.monitoring",
}

func networkingBaseVars(env string, natCount int, enableInterfaceVPCE bool) map[string]interface{} {
	return map[string]interface{}{
		"env":                           env,
		"nat_gateway_count":             natCount,
		"enable_interface_vpce":         enableInterfaceVPCE,
		"primary_kms_cmk_arn":           testPrimaryKMSCMKARN,
		"dr_kms_cmk_arn":                testDRKMSCMKARN,
		"assurance_boundary_policy_arn": testAssuranceBoundary,
		"cloudfront_prefix_list_id":     testCloudFrontPrefixID,
	}
}

func TestNetworkingStagingVsProdToggles(t *testing.T) {
	t.Parallel()

	cases := []struct {
		name              string
		env               string
		natCount          int
		enableInterface   bool
		expectedVPCECount int
	}{
		{
			name:              "staging",
			env:               "staging",
			natCount:          1,
			enableInterface:   false,
			expectedVPCECount: 0,
		},
		{
			name:              "prod",
			env:               "prod",
			natCount:          3,
			enableInterface:   true,
			expectedVPCECount: 12,
		},
	}

	for _, tc := range cases {
		tc := tc
		t.Run(tc.name, func(t *testing.T) {
			t.Parallel()

			dir := stageTerraformDir(t, "infrastructure/terraform/modules/networking", map[string]string{
				"provider_test.tf": mockProviderOverrideTF,
			})
			plan := planModule(t, dir, networkingBaseVars(tc.env, tc.natCount, tc.enableInterface))

			// Primary VPC 10.0.0.0/16 & DR VPC 10.1.0.0/16
			primaryVPC := plannedAfterValues(t, plan, "aws_vpc.primary")
			require.Equal(t, "10.0.0.0/16", primaryVPC["cidr_block"])
			require.Equal(t, true, primaryVPC["enable_dns_support"])
			require.Equal(t, true, primaryVPC["enable_dns_hostnames"])

			drVPC := plannedAfterValues(t, plan, "aws_vpc.dr")
			require.Equal(t, "10.1.0.0/16", drVPC["cidr_block"])
			require.Equal(t, "ap-southeast-4", drVPC["region"])

			// 9 Primary + 6 DR subnets with exact CIDRs & AZs, zero auto-assign public IPs
			expectedSubnets := map[string]struct {
				az   string
				cidr string
			}{
				"aws_subnet.primary_public[0]":   {az: "ap-southeast-2a", cidr: "10.0.1.0/24"},
				"aws_subnet.primary_public[1]":   {az: "ap-southeast-2b", cidr: "10.0.2.0/24"},
				"aws_subnet.primary_public[2]":   {az: "ap-southeast-2c", cidr: "10.0.3.0/24"},
				"aws_subnet.primary_private[0]":  {az: "ap-southeast-2a", cidr: "10.0.11.0/24"},
				"aws_subnet.primary_private[1]":  {az: "ap-southeast-2b", cidr: "10.0.12.0/24"},
				"aws_subnet.primary_private[2]":  {az: "ap-southeast-2c", cidr: "10.0.13.0/24"},
				"aws_subnet.primary_isolated[0]": {az: "ap-southeast-2a", cidr: "10.0.21.0/24"},
				"aws_subnet.primary_isolated[1]": {az: "ap-southeast-2b", cidr: "10.0.22.0/24"},
				"aws_subnet.primary_isolated[2]": {az: "ap-southeast-2c", cidr: "10.0.23.0/24"},
				"aws_subnet.dr_public[0]":        {az: "ap-southeast-4a", cidr: "10.1.1.0/24"},
				"aws_subnet.dr_public[1]":        {az: "ap-southeast-4b", cidr: "10.1.2.0/24"},
				"aws_subnet.dr_private[0]":       {az: "ap-southeast-4a", cidr: "10.1.11.0/24"},
				"aws_subnet.dr_private[1]":       {az: "ap-southeast-4b", cidr: "10.1.12.0/24"},
				"aws_subnet.dr_isolated[0]":      {az: "ap-southeast-4a", cidr: "10.1.21.0/24"},
				"aws_subnet.dr_isolated[1]":      {az: "ap-southeast-4b", cidr: "10.1.22.0/24"},
			}
			allSubnets := resourcesOfType(plan, "aws_subnet")
			require.Len(t, allSubnets, 15)
			for addr, want := range expectedSubnets {
				sub := plannedAfterValues(t, plan, addr)
				require.Equal(t, want.az, sub["availability_zone"], addr)
				require.Equal(t, want.cidr, sub["cidr_block"], addr)
				require.Equal(t, false, sub["map_public_ip_on_launch"], addr)
			}

			// NAT Gateway count toggle (1 vs 3)
			nats := resourcesOfType(plan, "aws_nat_gateway")
			require.Len(t, nats, tc.natCount)

			// Always-on Gateway VPC Endpoints
			s3VPCE := plannedAfterValues(t, plan, "aws_vpc_endpoint.s3")
			require.Equal(t, "Gateway", s3VPCE["vpc_endpoint_type"])
			require.Equal(t, "com.amazonaws.ap-southeast-2.s3", s3VPCE["service_name"])

			ddbVPCE := plannedAfterValues(t, plan, "aws_vpc_endpoint.dynamodb")
			require.Equal(t, "Gateway", ddbVPCE["vpc_endpoint_type"])
			require.Equal(t, "com.amazonaws.ap-southeast-2.dynamodb", ddbVPCE["service_name"])

			// Interface VPC Endpoint toggle (0 vs 12)
			vpces := resourcesOfType(plan, "aws_vpc_endpoint")
			interfaceServices := make([]string, 0)
			for _, vpce := range vpces {
				if vpce["vpc_endpoint_type"] == "Interface" {
					require.Equal(t, true, vpce["private_dns_enabled"])
					interfaceServices = append(interfaceServices, vpce["service_name"].(string))
				}
			}
			require.Len(t, interfaceServices, tc.expectedVPCECount)
			if tc.enableInterface {
				for _, svc := range expectedInterfaceVPCEServices {
					require.Contains(t, interfaceServices, svc)
				}
			}

			// KMS-encrypted ALL Flow Logs for both VPCs + INV-5 boundary on role
			for _, flowAddr := range []string{"aws_flow_log.primary", "aws_flow_log.dr"} {
				fl := plannedAfterValues(t, plan, flowAddr)
				require.Equal(t, "ALL", fl["traffic_type"])
				require.Equal(t, "cloud-watch-logs", fl["log_destination_type"])
			}
			primaryLG := plannedAfterValues(t, plan, "aws_cloudwatch_log_group.primary_flow_logs")
			require.Equal(t, testPrimaryKMSCMKARN, primaryLG["kms_key_id"])
			require.Equal(t, float64(365), primaryLG["retention_in_days"])

			drLG := plannedAfterValues(t, plan, "aws_cloudwatch_log_group.dr_flow_logs")
			require.Equal(t, testDRKMSCMKARN, drLG["kms_key_id"])
			require.Equal(t, "ap-southeast-4", drLG["region"])
			require.Equal(t, float64(365), drLG["retention_in_days"])

			flowRoleCfg := findConfigResource(t, plan, "aws_iam_role.vpc_flow_logs")
			assertExpressionReferences(t, flowRoleCfg, "permissions_boundary", "var.assurance_boundary_policy_arn")

			// Contract outputs check (all 19 outputs)
			for _, outName := range []string{
				"primary_vpc_id", "dr_vpc_id",
				"public_subnet_ids", "private_subnet_ids", "isolated_subnet_ids",
				"dr_public_subnet_ids", "dr_private_subnet_ids", "dr_isolated_subnet_ids",
				"gateway_vpce_s3_id", "gateway_vpce_dynamodb_id",
				"sg_alb_edge_id", "sg_internal_alb_adapter_id", "sg_lambda_contact_id",
				"sg_core_adapter_id", "sg_recon_guard_id", "sg_linux_bridge_redis_id",
				"sg_rds_core_ledger_id", "sg_vpce_interface_id", "dr_sg_rds_replica_id",
			} {
				_, exists := plan.RawPlan.Config.RootModule.Outputs[outName]
				require.Truef(t, exists, "missing contract output %q", outName)
			}
		})
	}
}

func TestNetworkingSecurityGroupMatrix(t *testing.T) {
	t.Parallel()

	dir := stageTerraformDir(t, "infrastructure/terraform/modules/networking", map[string]string{
		"provider_test.tf": mockProviderOverrideTF,
	})
	plan := planModule(t, dir, networkingBaseVars("staging", 1, false))

	// All 9 contract security groups + 2 locked-down default SGs
	sgs := resourcesOfType(plan, "aws_security_group")
	require.Len(t, sgs, 9)
	defaultSGs := resourcesOfType(plan, "aws_default_security_group")
	require.Len(t, defaultSGs, 2)
	for addr, dsg := range defaultSGs {
		require.Empty(t, dsg["ingress"], addr)
		require.Empty(t, dsg["egress"], addr)
	}

	// Zero port 22 rules and zero 0.0.0.0/0 ingress anywhere
	ingressRules := resourcesOfType(plan, "aws_vpc_security_group_ingress_rule")
	egressRules := resourcesOfType(plan, "aws_vpc_security_group_egress_rule")

	for addr, r := range ingressRules {
		require.NotEqualf(t, float64(22), r["from_port"], "SSH port 22 ingress prohibited in %s", addr)
		require.NotEqualf(t, float64(22), r["to_port"], "SSH port 22 ingress prohibited in %s", addr)
		require.NotEqualf(t, "0.0.0.0/0", r["cidr_ipv4"], "0.0.0.0/0 ingress prohibited in %s", addr)
	}
	for addr, r := range egressRules {
		require.NotEqualf(t, float64(22), r["from_port"], "SSH port 22 egress prohibited in %s", addr)
		require.NotEqualf(t, float64(22), r["to_port"], "SSH port 22 egress prohibited in %s", addr)
	}

	// DR RDS replica ingress: 5432 from 10.1.11.0/24 and 10.1.12.0/24 in ap-southeast-4
	drCIDRs := make([]string, 0, 2)
	for _, key := range []string{"az_a", "az_b"} {
		addr := fmt.Sprintf("aws_vpc_security_group_ingress_rule.dr_rds_5432_private_compute[%q]", key)
		rule := plannedAfterValues(t, plan, addr)
		require.Equal(t, float64(5432), rule["from_port"])
		require.Equal(t, float64(5432), rule["to_port"])
		require.Equal(t, "ap-southeast-4", rule["region"])
		drCIDRs = append(drCIDRs, rule["cidr_ipv4"].(string))
	}
	require.ElementsMatch(t, []string{"10.1.11.0/24", "10.1.12.0/24"}, drCIDRs)

	// Verify RawPlan.Config references on every contract SG ingress/egress rule
	type sgRuleExpectation struct {
		addr      string
		sgRef     string
		port      float64
		targetKey string
		targetRef string
	}

	expectedRuleRefs := []sgRuleExpectation{
		// sg_alb_edge (443 CloudFront ingress, 8443 -> sg_internal_alb_adapter)
		{
			addr:      "aws_vpc_security_group_ingress_rule.alb_edge_443_cloudfront",
			sgRef:     "aws_security_group.sg_alb_edge.id",
			port:      443,
			targetKey: "prefix_list_id",
			targetRef: "local.cloudfront_prefix_list_id",
		},
		{
			addr:      "aws_vpc_security_group_egress_rule.alb_edge_8443_internal_alb",
			sgRef:     "aws_security_group.sg_alb_edge.id",
			port:      8443,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_internal_alb_adapter.id",
		},
		// sg_internal_alb_adapter (8443 <- sg_lambda_contact, sg_alb_edge; 8443 -> sg_core_adapter)
		{
			addr:      "aws_vpc_security_group_ingress_rule.internal_alb_8443_lambda_contact",
			sgRef:     "aws_security_group.sg_internal_alb_adapter.id",
			port:      8443,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_lambda_contact.id",
		},
		{
			addr:      "aws_vpc_security_group_ingress_rule.internal_alb_8443_alb_edge",
			sgRef:     "aws_security_group.sg_internal_alb_adapter.id",
			port:      8443,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_alb_edge.id",
		},
		{
			addr:      "aws_vpc_security_group_egress_rule.internal_alb_8443_core_adapter",
			sgRef:     "aws_security_group.sg_internal_alb_adapter.id",
			port:      8443,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_core_adapter.id",
		},
		// sg_lambda_contact egress (6379, 8443, 4317, 4318, 443 VPCE)
		{
			addr:      "aws_vpc_security_group_egress_rule.lambda_contact_6379_redis",
			sgRef:     "aws_security_group.sg_lambda_contact.id",
			port:      6379,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_linux_bridge_redis.id",
		},
		{
			addr:      "aws_vpc_security_group_egress_rule.lambda_contact_8443_internal_alb",
			sgRef:     "aws_security_group.sg_lambda_contact.id",
			port:      8443,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_internal_alb_adapter.id",
		},
		{
			addr:      "aws_vpc_security_group_egress_rule.lambda_contact_4317_otel",
			sgRef:     "aws_security_group.sg_lambda_contact.id",
			port:      4317,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_linux_bridge_redis.id",
		},
		{
			addr:      "aws_vpc_security_group_egress_rule.lambda_contact_4318_otel",
			sgRef:     "aws_security_group.sg_lambda_contact.id",
			port:      4318,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_linux_bridge_redis.id",
		},
		{
			addr:      "aws_vpc_security_group_egress_rule.lambda_contact_443_interface_vpce",
			sgRef:     "aws_security_group.sg_lambda_contact.id",
			port:      443,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_vpce_interface.id",
		},
		// sg_core_adapter (8443 <- internal_alb; 5432 -> rds; 4317 -> bridge; 443 -> vpce)
		{
			addr:      "aws_vpc_security_group_ingress_rule.core_adapter_8443_internal_alb",
			sgRef:     "aws_security_group.sg_core_adapter.id",
			port:      8443,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_internal_alb_adapter.id",
		},
		{
			addr:      "aws_vpc_security_group_egress_rule.core_adapter_5432_rds",
			sgRef:     "aws_security_group.sg_core_adapter.id",
			port:      5432,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_rds_core_ledger.id",
		},
		{
			addr:      "aws_vpc_security_group_egress_rule.core_adapter_4317_otel",
			sgRef:     "aws_security_group.sg_core_adapter.id",
			port:      4317,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_linux_bridge_redis.id",
		},
		{
			addr:      "aws_vpc_security_group_egress_rule.core_adapter_443_interface_vpce",
			sgRef:     "aws_security_group.sg_core_adapter.id",
			port:      443,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_vpce_interface.id",
		},
		// sg_recon_guard (5432 -> rds; 4317 -> bridge; 443 -> vpce)
		{
			addr:      "aws_vpc_security_group_egress_rule.recon_guard_5432_rds",
			sgRef:     "aws_security_group.sg_recon_guard.id",
			port:      5432,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_rds_core_ledger.id",
		},
		{
			addr:      "aws_vpc_security_group_egress_rule.recon_guard_4317_otel",
			sgRef:     "aws_security_group.sg_recon_guard.id",
			port:      4317,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_linux_bridge_redis.id",
		},
		{
			addr:      "aws_vpc_security_group_egress_rule.recon_guard_443_interface_vpce",
			sgRef:     "aws_security_group.sg_recon_guard.id",
			port:      443,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_vpce_interface.id",
		},
		// sg_linux_bridge_redis (6379 <- lambda; 4317 <- lambda/core_adapter/recon_guard; 4318 <- lambda; 443 -> vpce)
		{
			addr:      "aws_vpc_security_group_ingress_rule.linux_bridge_6379_lambda_contact",
			sgRef:     "aws_security_group.sg_linux_bridge_redis.id",
			port:      6379,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_lambda_contact.id",
		},
		{
			addr:      "aws_vpc_security_group_ingress_rule.linux_bridge_4317_lambda_contact",
			sgRef:     "aws_security_group.sg_linux_bridge_redis.id",
			port:      4317,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_lambda_contact.id",
		},
		{
			addr:      "aws_vpc_security_group_ingress_rule.linux_bridge_4317_core_adapter",
			sgRef:     "aws_security_group.sg_linux_bridge_redis.id",
			port:      4317,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_core_adapter.id",
		},
		{
			addr:      "aws_vpc_security_group_ingress_rule.linux_bridge_4317_recon_guard",
			sgRef:     "aws_security_group.sg_linux_bridge_redis.id",
			port:      4317,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_recon_guard.id",
		},
		{
			addr:      "aws_vpc_security_group_ingress_rule.linux_bridge_4318_lambda_contact",
			sgRef:     "aws_security_group.sg_linux_bridge_redis.id",
			port:      4318,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_lambda_contact.id",
		},
		{
			addr:      "aws_vpc_security_group_egress_rule.linux_bridge_443_interface_vpce",
			sgRef:     "aws_security_group.sg_linux_bridge_redis.id",
			port:      443,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_vpce_interface.id",
		},
		// sg_rds_core_ledger (5432 <- core_adapter, recon_guard)
		{
			addr:      "aws_vpc_security_group_ingress_rule.rds_5432_core_adapter",
			sgRef:     "aws_security_group.sg_rds_core_ledger.id",
			port:      5432,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_core_adapter.id",
		},
		{
			addr:      "aws_vpc_security_group_ingress_rule.rds_5432_recon_guard",
			sgRef:     "aws_security_group.sg_rds_core_ledger.id",
			port:      5432,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_recon_guard.id",
		},
		// sg_vpce_interface (443 <- lambda, core_adapter, recon_guard, linux_bridge)
		{
			addr:      "aws_vpc_security_group_ingress_rule.vpce_443_lambda_contact",
			sgRef:     "aws_security_group.sg_vpce_interface.id",
			port:      443,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_lambda_contact.id",
		},
		{
			addr:      "aws_vpc_security_group_ingress_rule.vpce_443_core_adapter",
			sgRef:     "aws_security_group.sg_vpce_interface.id",
			port:      443,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_core_adapter.id",
		},
		{
			addr:      "aws_vpc_security_group_ingress_rule.vpce_443_recon_guard",
			sgRef:     "aws_security_group.sg_vpce_interface.id",
			port:      443,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_recon_guard.id",
		},
		{
			addr:      "aws_vpc_security_group_ingress_rule.vpce_443_linux_bridge",
			sgRef:     "aws_security_group.sg_vpce_interface.id",
			port:      443,
			targetKey: "referenced_security_group_id",
			targetRef: "aws_security_group.sg_linux_bridge_redis.id",
		},
	}

	for _, exp := range expectedRuleRefs {
		after := plannedAfterValues(t, plan, exp.addr)
		require.Equal(t, exp.port, after["from_port"], exp.addr)
		require.Equal(t, exp.port, after["to_port"], exp.addr)
		require.Equal(t, "tcp", after["ip_protocol"], exp.addr)

		cfg := findConfigResource(t, plan, exp.addr)
		assertExpressionReferences(t, cfg, "security_group_id", exp.sgRef)
		assertExpressionReferences(t, cfg, exp.targetKey, exp.targetRef)
	}

	// Verify Gateway VPCE 443 egress rules reference local.gateway_vpce_prefix_lists via for_each
	for _, baseAddr := range []string{
		"aws_vpc_security_group_egress_rule.lambda_contact_443_gateway_vpce",
		"aws_vpc_security_group_egress_rule.core_adapter_443_gateway_vpce",
		"aws_vpc_security_group_egress_rule.recon_guard_443_gateway_vpce",
		"aws_vpc_security_group_egress_rule.linux_bridge_443_gateway_vpce",
	} {
		cfg := findConfigResource(t, plan, baseAddr)
		require.NotNil(t, cfg.ForEachExpression, baseAddr)
		require.Contains(t, cfg.ForEachExpression.References, "local.gateway_vpce_prefix_lists", baseAddr)
		assertExpressionReferences(t, cfg, "prefix_list_id", "each.value")
		for _, epKey := range []string{"s3", "dynamodb"} {
			instAddr := fmt.Sprintf("%s[%q]", baseAddr, epKey)
			after := plannedAfterValues(t, plan, instAddr)
			require.Equal(t, float64(443), after["from_port"], instAddr)
			require.Equal(t, float64(443), after["to_port"], instAddr)
			require.Equal(t, "tcp", after["ip_protocol"], instAddr)
		}
	}
}

func TestNetworkingVariableValidation(t *testing.T) {
	t.Parallel()

	dir := stageTerraformDir(t, "infrastructure/terraform/modules/networking", map[string]string{
		"provider_test.tf": mockProviderOverrideTF,
	})

	// Reject nat_gateway_count outside {1, 3}
	err := planModuleExpectError(t, dir, networkingBaseVars("staging", 2, false))
	require.Error(t, err)
	require.Contains(t, err.Error(), "nat_gateway_count")

	// Reject non-CloudWatch discrete retention value >= 365
	badRetention := networkingBaseVars("staging", 1, false)
	badRetention["flow_log_retention_days"] = 366
	err = planModuleExpectError(t, dir, badRetention)
	require.Error(t, err)
	require.Contains(t, err.Error(), "flow_log_retention_days")

	// Reject retention < 365
	tooShort := networkingBaseVars("staging", 1, false)
	tooShort["flow_log_retention_days"] = 30
	err = planModuleExpectError(t, dir, tooShort)
	require.Error(t, err)
	require.Contains(t, err.Error(), "flow_log_retention_days")
}
