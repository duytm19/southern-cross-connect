---
part_of: ./project_southerncross_connect_anz_sre_blueprint.md
title: Project Structure & Documentation
summary: Standard southerncross-connect repository tree including Terraform, Go/Python tooling, ADRs (ADR-001..004), and runbooks (RB-001..005).
group: 4. Execution & Evaluation
related:
- ./operational-runbooks.md
- ./execution-plan-milestones.md
---

## 20. PROJECT STRUCTURE & DOCUMENTATION

Production-grade GitHub repository structure (`southerncross-connect-sre`):

```text
southerncross-connect-sre/
├── README.md                          # Architecture overview, quickstart guide, CI/CD & SLO badges
├── Makefile                           # Standardized commands: make lab-up, lab-down, test, chaos-run
├── docs/
│   ├── architecture/
│   │   ├── system-architecture.md     # Detailed breakdown of 10 architectural perspectives
│   │   ├── network-security.md        # VPC, PrivateLink, mTLS, and IAM Boundaries design
│   │   └── cost-estimation.md         # AWS cost estimation sheet & optimization guide
│   ├── adr/                           # Architecture Decision Records
│   │   ├── ADR-001-serverless-plus-ecs-vs-eks.md
│   │   ├── ADR-002-dynamodb-single-table-and-idempotency.md
│   │   ├── ADR-003-multi-window-burn-rate-alerting.md
│   │   └── ADR-004-warm-standby-dr-melbourne.md
│   ├── incidents/
│   │   ├── INC-2026-001-core-banking-timeout-storm.md
│   │   └── POSTMORTEM-TEMPLATE.md     # SRE-standard Blameless Postmortem template
│   └── guides/
│       ├── deployment-guide.md
│       └── disaster-recovery-drill.md
├── runbooks/
│   ├── RB-001-ivr-api-latency-throttling.md
│   ├── RB-002-linux-adapter-socket-exhaustion.md
│   ├── RB-003-dynamodb-reconciliation-lag.md
│   ├── RB-004-mtls-certificate-expiry.md
│   └── RB-005-dr-regional-failover.md
├── infrastructure/
│   ├── terraform/
│   │   ├── bootstrap/                 # S3 State & DynamoDB Lock
│   │   ├── envs/
│   │   │   ├── staging/
│   │   │   └── prod/
│   │   └── modules/
│   │       ├── networking/            # VPC, Subnets, VPC Endpoints, Flow Logs
│   │       ├── iam-assurance/         # Least Privilege Roles & Permission Boundaries
│   │       ├── serverless-contact/    # API Gateway, Lambda, EventBridge, SQS
│   │       ├── core-bridge-ecs/       # ECS Fargate, ALB, EC2 Linux Bridge
│   │       ├── data-persistence/      # DynamoDB Global Tables, Redis, S3, KMS
│   │       └── observability/         # CloudWatch Alarms, Metric Streams
│   ├── cloudformation/
│   │   └── connect-flow-integration.yaml # Amazon Connect & SAM Canary integration stack
│   └── packer-ansible/
│       ├── golden-ami.pkr.hcl         # Build CIS-hardened Amazon Linux 2023 AMI
│       └── playbook-hardening.yml     # Install OTel, sysctl tuning, disable SSH
├── applications/
│   ├── ivr-auth-lambda/               # Python 3.12 (ARM64) - IVR authentication & rate limiting
│   ├── connect-router-lambda/         # Python 3.12 - ACD routing & 8s timeout handling
│   └── core-banking-adapter/          # Python FastAPI - Circuit Breaker, mTLS, Conn Pool
├── tools/                             # Custom SRE & Security Engineering Tools
│   ├── recon-guard/                   # Go - Automated Financial & CTR Reconciliation Engine
│   ├── sec-posture-auditor/           # Python - Assurance Chapter Compliance & Drift Auditor
│   └── connect-load-chaos/            # Go - Connect CTR Event Generator & Chaos CLI
├── observability/
│   ├── otel-collector/config.yaml     # Collect & scrub PII before exporting to Tempo/Loki
│   ├── prometheus/
│   │   ├── prometheus.yml
│   │   └── alert-rules-slo.yml        # Multi-window Burn-Rate Alerts
│   └── grafana/dashboards/            # JSON provisioning for 3 strategic dashboards
├── ci-cd/
│   └── .github/workflows/
│       ├── ci-validate-scan.yml       # Lint, Pytest, Go Test, Checkov, Trivy
│       ├── cd-canary-deploy.yml       # OIDC Auth, ServiceNow CR Gate, Canary Rollout
│       └── scheduled-drift-audit.yml  # Detect Terraform & Security Drift every 6h
├── load-testing/
│   └── k6/
│       ├── baseline-load.js
│       ├── rba-spike-test.js
│       └── soak-test.js
├── chaos-engineering/
│   ├── fis-experiments/               # JSON templates for AWS Fault Injection Service
│   └── linux-netem-scripts/           # Fault-injection scripts for CPU, FD, Packet Loss, Latency
└── tests/
    ├── terratest/                     # Go integration tests for Terraform modules
    └── smoke/                         # Post-deployment verification scripts
```

---
