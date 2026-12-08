---
part_of: ./project_southerncross_connect_anz_sre_blueprint.md
title: Functional Requirements
summary: Core capabilities across IaC provisioning, progressive release, reliability, reconciliation automation, and incident management.
group: 1. Context & Requirements
related:
- ./system-architecture.md
- ./deliverables-and-acceptance.md
---

## 4. FUNCTIONAL REQUIREMENTS

### 4.1. Infrastructure Provisioning
* **Automated Provisioning:** All VPCs, Subnets, NAT Gateways, IAM Roles/Boundaries, DynamoDB Tables, Lambda Functions, ECS Cluster, EC2 Linux Bridge, and the Observability Stack are provisioned entirely using **Modular Terraform** (alongside **CloudFormation** stacks for AWS Connect / SAM integration resources).
* **Environment Management:** Strict separation across $3$ environments (`dev`, `staging`, `prod`) via Terraform workspaces/tfvars and isolated directory structures, ensuring zero hardcoded IDs.
* **Configuration Management:** Use **Packer** + **Ansible** to build Golden AMIs (CIS Hardened Amazon Linux 2023) for the EC2 Linux Core-Banking Bridge / Observability node.

### 4.2. Deployment & Release Management
* **Automated CI/CD:** Use **GitHub Actions** (CI + Security/IaC Gates) combined with **AWS CodeDeploy / Codefresh workflows** (CD).
* **Progressive Delivery:** Implement **Canary Deployment** for Lambda APIs ($10\%$ traffic for $5$ minutes $\rightarrow$ validate CloudWatch Alarms $\rightarrow$ shift $100\%$) and **Blue-Green Deployment** for the ECS Core Banking Adapter.
* **Automated Rollback & Release Validation:** Automatically execute Smoke Tests post-deploy; if the HTTP 5xx error rate exceeds $1\%$ or p99 latency exceeds $500\text{ms}$, the system automatically rolls back to the previous version within $< 60$ seconds without manual intervention.

### 4.3. Reliability Engineering
* **Health Checks:** Shallow health check (`/healthz` verifying process liveness) and Deep health check (`/readyz` verifying connectivity to DynamoDB, Redis, and the Core Banking socket).
* **Self-Healing:** ECS Service automatically restarts failed tasks; Auto Scaling Group automatically replaces unhealthy EC2 instances; DLQ (Dead Letter Queue) paired with the `recon-guard` tool automatically reprocesses stalled transaction events.
* **Graceful Degradation:** When Core Banking is unavailable, IVR automatically transitions into *Degraded Mode* (allowing customers to queue urgent requests into SQS and receive a reference number instead of failing and disconnecting the call).

### 4.4. Infrastructure Automation
* **Configuration & Security Drift Detection:** Pipeline automatically runs `terraform plan -detailed-exitcode` every $6$ hours and the `sec-posture-auditor` tool runs every $15$ minutes to detect unauthorized changes to IAM, Security Groups, and S3 Bucket Policies.
* **Automated Remediation:** Automatically revokes Security Group rules exposing `0.0.0.0/0` on sensitive ports and dispatches immediate alerts via Slack/Alertmanager.
* **Scheduled Jobs:** Automated secrets rotation (Secrets Manager), old log cleanup via S3 lifecycle policies, and scheduled start/stop of the `staging` environment outside business hours to reduce cost.

### 4.5. Incident Management
* **Detection & Alerting:** Symptom-based incident detection (SLO Burn-Rate Alerts) via CloudWatch Alarms & Prometheus Alertmanager.
* **ITSM Integration (ServiceNow & JIRA):** Automatically creates Incident Tickets in ServiceNow (simulated via Webhook/Mock API) upon SEV1/SEV2 alerts, attaching the relevant Grafana Dashboard link, sample Trace ID, and corresponding Runbook.
* **RCA & Postmortem:** Standardized workflow for storing Incident Reports and Blameless Postmortems with Action Items synchronized to JIRA.

---
