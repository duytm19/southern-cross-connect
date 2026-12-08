---
part_of: ./project_southerncross_connect_anz_sre_blueprint.md
title: IaC, Containers & CI/CD
summary: Terraform + CloudFormation + Packer/Ansible stack, Docker & ECS Fargate hardening, and GitHub Actions/CodeDeploy Canary pipeline.
group: 2. Architecture & Platform Engineering
related:
- ./system-architecture.md
- ./security-and-compliance.md
---

## 8. INFRASTRUCTURE AS CODE & CONFIGURATION MANAGEMENT

### 8.1. IaC Architecture (Terraform + CloudFormation + Packer/Ansible)
To match the exact JD stack (`Terraform, CloudFormation`), responsibilities are cleanly separated:
* **Terraform (Manages $90\%$ of core infrastructure):** VPC, Subnets, VPC Endpoints, IAM Roles & Permission Boundaries, DynamoDB Global Tables, S3 Buckets, KMS Keys, Lambda Functions, ECS Cluster, EC2 Linux Nodes, and CloudWatch Alarms.
* **CloudFormation (Manages $10\%$ of AWS-native integrations):** Deploys resources tightly coupled to the AWS Serverless/Connect ecosystem (e.g., AWS SAM / CloudFormation templates for API Gateway Stage Canary & Connect Event Subscriptions) to demonstrate dual-IaC proficiency at ANZ Bank.
* **Packer + Ansible:** Builds Golden AMIs for Linux Bridge nodes hardened to CIS Benchmark Level 1 (root SSH disabled, `auditd` configured, and OpenTelemetry Collector and Node Exporter pre-installed).

### 8.2. Enterprise IaC Standards
* **Modular Design:** Structured into reusable modules under `infrastructure/terraform/modules/`: `networking`, `iam-assurance`, `serverless-contact-api`, `core-bridge-ecs`, `data-persistence`, and `observability`.
* **Remote State & Locking:** Stores `terraform.tfstate` in an S3 bucket with Versioning + KMS encryption enabled, with concurrent state locking via the `terraform-state-lock` DynamoDB table.
* **Policy-as-Code & Validation:** Every Pull Request must pass `terraform fmt -check`, `terraform validate`, `tflint`, and **Checkov / tfsec** (blocking merges if a public S3 bucket or IAM wildcard `*` is introduced).
* **Drift Detection:** GitHub Actions runs on a $6$-hour schedule executing `terraform plan -detailed-exitcode`; if the exit code equals $2$ (indicating out-of-band manual changes outside Terraform), it automatically posts an alert to `#sre-drift-alerts`.

### 8.3. Infrastructure Lifecycle Management (Provision $\rightarrow$ Update $\rightarrow$ Drift $\rightarrow$ Destroy)
1. **Bootstrap:** Run the bootstrap script to provision the S3 State Bucket, DynamoDB Lock Table, and KMS Master Key.
2. **Provision:** `terraform apply -var-file=envs/prod.tfvars` creates infrastructure in dependency order (`VPC -> IAM/KMS -> Data Tier -> Compute Tier -> Observability & Alarms`).
3. **Rolling/Canary Update:** Update Lambda/ECS image versions via the `app_version` variable; Terraform updates only the changed resources (Idempotency).
4. **Teardown (Destroy):** Run the teardown script in reverse order (emptying versioned S3 buckets before invoking `terraform destroy`) to ensure no orphaned resources remain to incur charges.

---

## 9. CONTAINERIZATION & ORCHESTRATION

### 9.1. Docker Best Practices
For `core-banking-adapter` (Python/FastAPI) and `recon-guard` (Go):
* **Multi-stage Build:** Compile the Go binary or Python wheel in the `builder` stage, then copy artifacts into a `gcr.io/distroless/static-debian12` (for Go) or `python:3.12-slim` (for Python) base image—shrinking image size from $\sim 900\text{MB}$ down to **$18\text{MB}$ (Go)** and **$115\text{MB}$ (Python)** while stripping shells, `curl`, and package managers to minimize the attack surface.
* **Non-root Execution:** Run containers as `appuser` (UID `10001`) with a `ReadOnlyRootFilesystem: true` filesystem (mounting only `/tmp` as an `emptyDir`).
* **Native Healthcheck:** Define a `HEALTHCHECK` probing the `/readyz` endpoint.

### 9.2. Orchestration with Amazon ECS Fargate (and Kubernetes Equivalence)
* **Task Definitions & Resource Limits:** Enforce strict CPU ($512\text{ units}$) and Memory ($1024\text{ MiB}$) limits per container, paired with an **OpenTelemetry Collector** sidecar container collecting local traces/metrics over `localhost:4317`.
* **Service & Load Balancing:** Attached to an Application Load Balancer (IP Target Group mode) with `deregistration_delay = 15s` to guarantee Graceful Shutdown during scale-in.
* **IAM Task Roles (Equivalent to Kubernetes IRSA/RBAC):** Each ECS Task receives a dedicated IAM Role to access Secrets Manager and DynamoDB—never a shared EC2 Instance Profile.
* **Security Groups per Task (Equivalent to Kubernetes Network Policies):** The `recon-guard` Security Group permits egress only to the DynamoDB VPC Endpoint and PostgreSQL port `5432`.
* **Auto Scaling & Deployment Circuit Breaker:** Target Tracking Scaling on CPU ($60\%$) and ALB Request Count; **ECS Deployment Circuit Breaker** enabled with automatic rollback if new containers fail to reach `HEALTHY`.

### 9.3. Container & Orchestration Troubleshooting Exercises
1. **`EssentialContainerExited` / CrashLoop Scenario:** Misconfigure the Secret ARN path in the ECS Task Definition so the container exits immediately at startup with exit code `1`. Practice diagnosing via `aws ecs describe-tasks` (`stoppedReason`) and CloudWatch Logs.
2. **CPU Throttling & `OOMKilled` (Exit Code 137) Scenario:** Set an overly restrictive memory limit ($128\text{MiB}$) on the Python Adapter while handling large JSON payloads from Core Banking. Practice inspecting Container Insights / Prometheus `container_memory_working_set_bytes` to right-size resource limits.
3. **Rolling Update Stuck (Drain Timeout) Scenario:** The application fails to catch `SIGTERM` from the orchestrator, forcing every deployment to wait the full `stopTimeout` ($120\text{s}$) before terminating old tasks. Fix by implementing `signal.Notify` in Go / a `lifespan` shutdown hook in Python.

---

## 10. CI/CD & RELEASE ENGINEERING

### 10.1. Production-Grade Pipeline Architecture (GitHub Actions + CodeDeploy / Codefresh)
```mermaid
flowchart LR
    Commit["Git Push / PR"] --> CI_Lint["1. Lint & Static Analysis<br/>(Ruff, GoVet, TFLint)"]
    CI_Lint --> CI_Sec["2. Security & IaC Scan<br/>(Checkov, Trivy, Gitleaks)"]
    CI_Sec --> CI_Test["3. Unit & Integration Tests<br/>(Pytest, Go Test, LocalStack)"]
    CI_Test --> CI_Build["4. Multi-stage Build & Push<br/>(ECR + SBOM + Image Scan)"]
    CI_Build --> Gate{"5. Release Governance Gate<br/>(ServiceNow CR Approved?)"}
    Gate -->|Approved| CD_Stage["6. Deploy Staging &<br/>Smoke + k6 Mini Load Test"]
    CD_Stage --> CD_Canary["7. Prod Canary Deploy<br/>(10% -> 50% -> 100%)"]
    CD_Canary --> Verify{"8. Post-Deploy SLI Check<br/>(5 mins Observation)"}
    Verify -->|SLI Breach| Rollback["Auto-Rollback (< 60s) +<br/>Create SEV2 Incident"]
    Verify -->|Healthy| Done["Release Complete &<br/>Update JIRA / QlikSense"]
```

### 10.2. Core Principles & Mechanisms
* **CI vs. CD & GitOps:** CI handles code quality verification, security scanning, and immutable artifact packaging (tagged by Git SHA—never `:latest`). CD reconciles declarative state from Git into AWS environments via **AWS OIDC Federation** (storing zero long-lived AWS Access Keys in GitHub Secrets!).
* **Deployment Strategies:**
  * *Lambda APIs:* Use **AWS CodeDeploy Canary (`Canary10Percent5Minutes`)**—shift $10\%$ of traffic to the new Lambda Alias for $5$ minutes; if a CloudWatch Alarm detects 5xx errors or latency spikes, CodeDeploy immediately shifts $100\%$ of traffic back to the previous Alias.
  * *ECS Core Banking Adapter:* Use **Blue-Green Deployment** across two ALB Target Groups (Blue & Green), running Smoke Tests against the test listener port before swapping production traffic.
* **Release Governance (Enterprise Banking):** Models **ServiceNow Change Request (CR)** integration—the pipeline validates CR status via API and permits Production deployments only within an approved Change Window (unless flagged `emergency-hotfix` with a valid SEV1 incident ID).

---
