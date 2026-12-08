---
part_of: ./project_southerncross_connect_anz_sre_blueprint.md
title: Cloud Architecture & Cost Optimization
summary: AWS service selection (ap-southeast-2 / ap-southeast-4), LocalStack vs Staging/Prod strategy, ~$25-35/month lab budget, and Graviton2/NAT cost trade-offs.
group: 3. SRE, Security & Verification
related:
- ./non-functional-requirements.md
- ./system-architecture.md
---

## 17. CLOUD ARCHITECTURE (AWS) & COST ESTIMATION

### 17.1. Cloud Provider & Service Selection
* **Primary Cloud Provider:** **AWS** (100% aligned with the ANZ Bank job description: *AWS Connect, Lambda, DynamoDB, S3, CloudWatch, IAM, CloudFormation*).
* **Regions:** `ap-southeast-2` (Sydney — Production Primary) and `ap-southeast-4` (Melbourne — DR Warm Standby).

| Architectural Layer | AWS Services Used | Selection Rationale & Optimization |
| :--- | :--- | :--- |
| **Networking** | VPC, Subnets (3 AZs), VPC Endpoints (PrivateLink), Route 53, AWS WAF | Completely isolates internal traffic from the public Internet; eliminates NAT Gateway fees using Gateway Endpoints for S3/DynamoDB. |
| **Contact Centre & Compute** | Amazon Connect (Flow/CTR architecture), API Gateway, AWS Lambda (ARM64), ECS Fargate (ARM64), EC2 (`t4g.small` Linux Bridge) | Pairs the JD-aligned Serverless architecture with Linux/Container compute for hands-on OS and networking engineering. |
| **Data & Messaging** | DynamoDB Global Tables, ElastiCache Redis, RDS PostgreSQL (Mock Core Ledger), EventBridge, SQS + DLQ, S3 | DynamoDB delivers < 15ms latency for contact centre sessions; SQS + DLQ guarantees zero loss of reconciliation events. |
| **Security & Governance** | IAM (Permission Boundaries), KMS CMK, Secrets Manager, AWS CloudTrail, AWS Config, SSM Session Manager | Meets Assurance Chapter and Australian banking compliance standards (APRA CPS 234). |
| **Observability & Release** | CloudWatch (Alarms, Metric Streams, Logs), CodeDeploy (Canary), AWS FIS (Chaos) | Deep native integration with Lambda/Connect, streaming metrics to the Grafana stack. |

### 17.2. Environment Strategy (Production vs. Dev/Staging)
* **Dev / Local Loop:** Uses **LocalStack** via Docker Compose on a local machine to develop Lambda, DynamoDB, SQS, and S3 completely free ($0).
* **Staging & Production Simulation on AWS:** Managed via Terraform workspaces (`staging` and `prod`), strictly isolated by resource prefixes, separate KMS keys, and dedicated IAM Permission Boundaries.

### 17.3. Cost Estimation (Optimized for Personal Budget)
* **Active Lab Mode (Running 3–4 hours/day, automatically running `terraform destroy` or scaling to 0 outside study hours):**
  * API Gateway + Lambda + DynamoDB + SQS + S3 + KMS: **~$3–$5 / month** (largely covered under AWS Free Tier / Pay-per-use).
  * EC2 `t4g.small` (Linux Bridge + Grafana/Prometheus) & ECS Fargate (running 4h/day): **~$8–$12 / month**.
  * NAT Gateway (1 AZ during lab sessions, maximizing VPC Endpoint usage): **~$12–$15 / month**.
  * **Actual cost with disciplined lab practice:** **~$25–$35 / month**. *(Note: Running 24/7 without shutting down NAT Gateway and RDS would cost ~$110/month — therefore we will provide `make lab-up` and `make lab-down` scripts using Terraform/AWS CLI).*

---

## 18. COST OPTIMIZATION

1. **Migrate All Compute to ARM64 (AWS Graviton2):** Apply `architectures = ["arm64"]` across all Lambda functions and ECS Fargate tasks → immediate 20% compute cost savings and improved execution performance.
2. **Network Cost Optimization (NAT Gateway Elimination):** Traffic between Lambda/ECS and S3/DynamoDB accounts for > 70% of internal bandwidth. Provisioning **free VPC Gateway Endpoints** for S3 and DynamoDB avoids the $0.045/GB NAT Gateway data processing fee.
3. **Storage Lifecycle & Log Retention:**
   * Set CloudWatch Logs retention to `14 days` on AWS (avoiding expensive CloudWatch storage fees) and stream logs to S3 Glacier / Loki for long-term retention at 85% lower cost.
   * Enable DynamoDB **TTL** to automatically expire temporary IVR session records after 24 hours.
4. **Trade-offs Across Cost, Performance, and Reliability:**
   * *Real-world Example:* In true Production at ANZ Bank, we deploy **3 NAT Gateways across 3 AZs** to guarantee AZ-independent HA (~$100/month). However, in `staging` or a personal lab, we trade off a measure of HA by using a **single NAT Gateway** (saving 66% on networking costs) and only spinning up 3 NAT Gateways when executing Chaos AZ Isolation tests. Explaining this trade-off clearly in an interview will score top marks with the Hiring Manager.

---
