---
part_of: ./project_southerncross_connect_anz_sre_blueprint.md
title: Deliverables & Acceptance Criteria
summary: 5 mandatory project deliverables with required artifacts and quantitative acceptance criteria.
group: 4. Execution & Evaluation
related:
- ./functional-requirements.md
- ./execution-plan-milestones.md
---

## 21. PROJECT DELIVERABLES & ACCEPTANCE CRITERIA

| Component | Technology | Purpose | Implementation | Acceptance Criteria (Measurable) |
| :--- | :--- | :--- | :--- | :--- |
| **1. Secure Network & IAM Foundation** | Terraform, AWS VPC, PrivateLink, IAM Boundaries, KMS | Establish isolated network zones and Assurance Chapter–compliant Zero-Trust access controls | VPC $3\text{ AZs}$, Private/Isolated Subnets, VPC Endpoints for S3/DDB/KMS, IAM Permission Boundary | `Checkov` reports **$0$ High/Critical findings**; AWS CLI verification proves Lambda/ECS cannot create IAM Users and DDB traffic does not traverse the NAT Gateway. |
| **2. Contact Centre & IVR Serverless API** | API Gateway, Lambda (ARM64), DynamoDB, Redis | Handle IVR authentication, call routing, and idempotent state persistence | $3$ Lambda services + Custom Authorizer + DynamoDB Global Table + Redis | Sustains **$450\text{ RPS}$** continuously with **$\text{p99} < 180\text{ms}$** and **$0\%$ 5xx errors**; accurately rejects duplicate `IdempotencyKey` requests without re-executing the transaction. |
| **3. Core Banking Linux Adapter** | Docker (Distroless), ECS Fargate / EC2 Linux, FastAPI, mTLS | Secure communication bridge to the Core Banking Ledger with Circuit Breaker protection | Multi-stage Docker image ($< 120\text{MB}$), non-root execution, mTLS + Circuit Breaker | When blocking connections to the Core DB, the Circuit Breaker transitions to `OPEN` after **$\le 5$ failures** and returns a fallback response in **$< 50\text{ms}$** (without waiting for timeout). |
| **4. Reconciliation Engine (`recon-guard`)** | Go, SQS, DynamoDB, PostgreSQL | Automatically detect and self-heal data discrepancies between Contact Centre and Core Ledger | Go worker pool consuming SQS + batch reconciler running every $5\text{ minutes}$ + Graceful Shutdown | Intentionally drop $50$ response records from the Core DB; within **$< 60\text{ seconds}$**, `recon-guard` automatically reconciles **$100\%$ ($50/50$)** of records with zero duplicates created. |
| **5. Security Auditor (`sec-posture-auditor`)** | Python, Boto3, Pytest, Moto | Continuously monitor security compliance and auto-remediate misconfigurations | CLI/Daemon checking SG, IAM, KMS, and PII logs; supports `--auto-remediate` flag | When port 22 `0.0.0.0/0` is manually opened on a Security Group, the tool detects it in **$< 15\text{ minutes}$**, automatically revokes the violating rule, and outputs a JSON report. |
| **6. Observability & SLO Alerting** | CloudWatch, OpenTelemetry, Prometheus, Grafana, Loki, Tempo | Comprehensive $3$-pillar observability and Error Budget Burn-Rate alerting | OTel Collector scrubs PII and propagates `ContactId` + `trace_id` across $5$ services; $3$ Grafana Dashboards | Clicking $1$ `ContactId` in Grafana Loki immediately opens **$1$ complete Distributed Trace** in Tempo from API Gateway to PostgreSQL; credit card PII is masked as `****`. |
| **7. Progressive CI/CD Pipeline** | GitHub Actions, CodeDeploy, Trivy, Checkov | Automate testing, security scanning, and Canary deployments with automatic rollback | Workflow using AWS OIDC, executing Canary $10\% \rightarrow 50\% \rightarrow 100\%$ with Smoke Tests | Deploy a release containing a simulated 500 error $\rightarrow$ the system automatically detects it via CloudWatch Alarm and **rolls back to the stable version in $< 60\text{ seconds}$**. |
| **8. Chaos & Runbook Validation** | AWS FIS, `tc/netem`, `stress-ng`, k6 | Validate real-world fault tolerance and 24x7 On-Call operational procedures | Successfully execute $10$ fault-injection scenarios and complete $5$ Runbooks + $2$ Postmortems | Complete a full $1\text{ AZ}$ outage drill (`ap-southeast-2a`) and a $5\text{s}$ latency-injection test while maintaining **$\text{Availability} \ge 99.95\%$**. |

---
