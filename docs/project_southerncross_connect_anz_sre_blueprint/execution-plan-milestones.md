---
part_of: ./project_southerncross_connect_anz_sre_blueprint.md
title: 7-Milestone Execution Plan
summary: Step-by-step build roadmap across 7 milestones from cloud foundation and serverless APIs to observability, CI/CD, chaos/DR, and defense.
group: 4. Execution & Evaluation
related:
- ./repo-structure-and-docs.md
- ./deliverables-and-acceptance.md
- ./evaluation-rubric.md
---

## 23. PROJECT EXECUTION PLAN (7-MILESTONE IMPLEMENTATION ROADMAP)

Each milestone is designed to complete a full capability layer in approximately $3 - 5$ days of focused hands-on work ($\sim 4$ weeks total).

### Milestone 1: Secure Cloud Foundation & IaC Backbone
* **Objective:** Build a Multi-AZ VPC network foundation, IAM Permission Boundaries, KMS Encryption, and an enterprise-grade Terraform Remote State workflow.
* **Prerequisites:** AWS account, Terraform $\ge 1.8$, AWS CLI v2, Checkov, TFLint.
* **Technical Concepts:** CIDR subnetting (Public/Private/Isolated), VPC Endpoints (PrivateLink), IAM Policy Evaluation Logic, Permission Boundaries, KMS Key Policies.
* **Tasks:**
  1. Write a `bootstrap` script to provision the S3 State Bucket, DynamoDB Lock Table, and KMS Master Key.
  2. Build $2$ Terraform modules: `networking` (VPC $3\text{ AZs}$, Subnets, VPC Endpoints, VPC Flow Logs) and `iam-assurance` (Permission Boundaries, Base Execution Roles).
  3. Integrate `Checkov` and `tflint` into pre-commit hooks.
* **Expected Output:** Network and security infrastructure fully provisioned via Terraform; $0$ Checkov High/Critical findings.
* **Testing:** Run `Terratest` to verify subnet routing tables and confirm VPC Endpoint functionality.
* **Acceptance Criteria:** Create a test IAM Role with `assurance_boundary` attached and prove that the Role is denied when invoking `iam:CreateUser` or `cloudtrail:StopLogging`.
* **Common Mistakes:** Forgetting to set `private_dns_enabled = true` on VPC Interface Endpoints, causing SDKs to still resolve public IPs; provisioning $3\text{ NAT Gateways}$ upfront and incurring unnecessary cost before running HA tests.
* **Troubleshooting Exercise:** Intentionally remove the route to the S3 VPC Gateway Endpoint from the Private Route Table and observe the timeout error when running `aws s3 ls` from inside the VPC.

### Milestone 2: Serverless Contact Centre & Idempotent API Tier
* **Objective:** Deploy the contact centre event-processing tier (`IVR Auth`, `Connect Flow Router`, `CTI Events`) using API Gateway, Lambda (ARM64), DynamoDB, and Redis.
* **Prerequisites:** Milestone 1 completed; Python 3.12, LocalStack.
* **Technical Concepts:** Amazon Connect $8$-second execution budget, DynamoDB Single-Table Design, Conditional Writes for Idempotency, API Gateway Custom Authorizer.
* **Tasks:**
  1. Implement $2$ Lambda functions (`ivr-auth-lambda` and `connect-router-lambda`) with structured JSON logging and PII masking.
  2. Build the `serverless-contact` Terraform module and the CloudFormation stack integrating Connect event subscriptions.
  3. Deploy ElastiCache Redis (or a Redis container on the Bridge node for cost efficiency) for Rate Limiting.
* **Expected Output:** Fully operational API suite supporting token authentication, rate-limit enforcement, and idempotency handling.
* **Testing:** Run `pytest` with `moto` achieving $\ge 85\%$ coverage; send $20$ concurrent requests with the same `Idempotency-Key` and verify that only $1$ transaction is recorded.
* **Acceptance Criteria:** Auth API $\text{p99}$ latency $< 150\text{ms}$; when Core Banking is simulated with a $3\text{-second}$ delay, `connect-router-lambda` cuts off at $1.5\text{s}$ and returns a Graceful Degradation payload.
* **Common Mistakes:** Initializing the boto3 client or Redis connection inside `lambda_handler` instead of global scope (losing connection reuse across warm invocations).
* **Troubleshooting Exercise:** Reduce Lambda memory to `128MB` and observe the sharp spike in execution duration (since Lambda CPU scales proportionally with allocated memory).

### Milestone 3: Linux Core Banking Adapter & Custom Go/Python Tooling
* **Objective:** Package a golden AMI with Packer/Ansible, deploy the `Core Banking Adapter` on ECS Fargate/EC2 Linux, and complete $2$ custom tools: **`recon-guard` (Go)** and **`sec-posture-auditor` (Python)**.
* **Prerequisites:** Milestone 2 completed; Docker, Go 1.22+, Packer, Ansible.
* **Technical Concepts:** Multi-stage Distroless Docker builds, mTLS handshake, Circuit Breaker pattern, Go Goroutines & Graceful Shutdown, Linux `systemd` & `sysctl` tuning.
* **Tasks:**
  1. Use Packer + Ansible to build a hardened Golden AMI (disable SSH, enable SSM, tune `fs.file-max` and `net.ipv4.tcp_tw_reuse`).
  2. Build the `Core Banking Adapter` (FastAPI) connecting over mTLS to the PostgreSQL Mock Core Ledger.
  3. Implement `recon-guard` in Go to consume SQS and periodically reconcile against PostgreSQL; implement `sec-posture-auditor` in Python.
* **Expected Output:** End-to-end transaction flow working across IVR $\rightarrow$ Adapter $\rightarrow$ PostgreSQL with automated asynchronous reconciliation via the Go worker.
* **Testing:** Run `go test -race ./...` for `recon-guard` (race condition detection) and `goss` validation on the Golden AMI.
* **Acceptance Criteria:** Disconnect PostgreSQL for $1\text{ minute}$ under active load; once DB connectivity is restored, `recon-guard` automatically heals $100\%$ of stalled transactions without duplicates; `sec-posture-auditor` successfully detects and revokes a Security Group opened to `0.0.0.0/0`.
* **Common Mistakes:** Omitting context timeouts on SQL/HTTP calls in Go, causing goroutines to hang indefinitely (goroutine leak) when downstream services stop responding.
* **Troubleshooting Exercise:** Run the lab exercise lowering `LimitNOFILE=128` on the Linux Adapter and diagnose the failure using `lsof`, `ss`, and `strace`.

### Milestone 4: Full-Stack Observability & Burn-Rate SLOs
* **Objective:** Deploy a unified observability stack (CloudWatch + OpenTelemetry + Prometheus + Grafana + Loki + Tempo) and configure Error Budget Burn-Rate alerting.
* **Prerequisites:** Milestone 3 completed.
* **Technical Concepts:** Three Pillars of Observability, W3C Trace Context propagation, Multi-window Burn-rate math, PII log scrubbing.
* **Tasks:**
  1. Configure the OpenTelemetry Collector to ingest traces/metrics from Lambda (via the AWS OTel Layer) and the ECS Adapter.
  2. Provision $3$ Grafana Dashboards (SRE Golden Signals, Business/QlikSense KPI, Linux/DB Deep-Dive) as JSON code.
  3. Configure Prometheus Alertmanager & CloudWatch Alarms using Burn-Rate formulas ($1\text{h}/5\text{m}$ and $6\text{h}/30\text{m}$).
* **Expected Output:** Every request is traceable end-to-end from ingress to database; pages fire only when the Error Budget is genuinely burning.
* **Testing:** Send a request containing a mock credit card string `4532015112830366` and verify it is masked as `4532********0366` in both CloudWatch Logs and Grafana Loki.
* **Acceptance Criteria:** From an error log line in Loki, jump directly to the corresponding Trace in Tempo in $< 3\text{ seconds}$ and pinpoint the slow span.
* **Common Mistakes:** Attaching high-cardinality values (such as `ContactId` or `UserId`) as Prometheus metric labels, causing Prometheus OOM (these IDs belong only in Logs and Traces).
* **Troubleshooting Exercise:** Intentionally misconfigure the OTel Collector endpoint on Lambda and trace why spans are dropped while logs continue to arrive normally.

### Milestone 5: Production CI/CD, Progressive Canary & Governance
* **Objective:** Build a GitHub Actions + CodeDeploy pipeline covering automated testing, security scanning, a simulated ServiceNow CR approval gate, and Canary deployments with automatic rollback.
* **Prerequisites:** Milestone 4 completed.
* **Technical Concepts:** OIDC Keyless Authentication, Canary Traffic Shifting, Automated Rollback, SBOM & Container Vulnerability Scanning.
* **Tasks:**
  1. Set up an AWS OIDC Identity Provider so GitHub Actions deploys without storing static AWS Access Keys.
  2. Author the CI workflow (`lint -> checkov/trivy -> unit test -> build & push ECR`) and CD workflow (`ServiceNow CR check -> Staging -> Prod Canary 10% -> Smoke Test -> 100%`).
  3. Wire CloudWatch Alarms to CodeDeploy to trigger automatic rollback when the error rate exceeds $1\%$.
* **Expected Output:** Closed-loop release pipeline taking changes safely from Pull Request to Production.
* **Testing:** Push a commit that intentionally induces HTTP 500 errors on $20\%$ of requests in the Auth branch and observe the pipeline aborting the rollout automatically.
* **Acceptance Criteria:** Time from fault onset in the $10\%$ Canary slice until CodeDeploy completes rollback to the previous version is **$< 60\text{ seconds}$**.
* **Common Mistakes:** Setting the CloudWatch Alarm evaluation period too long (e.g., $5\text{ minutes/datapoint}$), causing the $5\text{-minute}$ Canary stage to finish and shift $100\%$ traffic before the Alarm ever transitions to `ALARM` (use `10s` or `30s` periods for Canary alarms).
* **Troubleshooting Exercise:** Fix a misconfiguration causing GitHub Actions OIDC authentication to fail with `Not authorized to perform sts:AssumeRoleWithWebIdentity` (due to an incorrect `sub` claim condition in the Trust Policy).

### Milestone 6: Performance Engineering, Chaos Injection & DR Drill
* **Objective:** Validate system load limits using k6, execute $10$ Chaos Engineering scenarios, and run a Disaster Recovery (DR) Failover drill.
* **Prerequisites:** Milestone 5 completed.
* **Technical Concepts:** Spike/Soak testing, Linux `tc/netem`, AWS FIS, DynamoDB Global Tables failover, RTO/RPO measurement.
* **Tasks:**
  1. Write k6 scripts (`baseline`, `rba-spike-test` at $2,250\text{ RPS}$, `soak-test`).
  2. Execute all $10$ fault-injection scenarios from Section 15 in sequence and record observed measurements.
  3. Activate the DR region `ap-southeast-4` (Melbourne) and execute an outage test on the primary region `ap-southeast-2`.
* **Expected Output:** Load Test report (latency and throughput charts) and Chaos/DR drill report meeting $\text{RTO} < 10\text{ minutes}$ and $\text{RPO} < 1\text{ minute}$.
* **Testing:** Compare transaction record counts before and after executing DR Failover.
* **Acceptance Criteria:** The system withstands a sudden $5\times$ traffic surge (Spike Test) with an error rate $< 0.1\%$ and passes all $10$ fault-injection tests with zero lost transaction data.
* **Common Mistakes:** Running the Load Test from an undersized EC2 instance so the k6 load generator hits a CPU/network bottleneck before the target system reaches its limit.
* **Troubleshooting Exercise:** Analyze a Soak Test chart revealing a slow $15\text{MB/hour}$ memory growth in `Core Banking Adapter` and use `tracemalloc` (Python) to locate an unbounded global cache variable.

### Milestone 7: Enterprise Documentation, Runbooks & Interview Defense
* **Objective:** Complete all architecture documentation, ADRs, $5$ Runbooks, and $2$ Blameless Postmortems, and rehearse defending the design to a Hiring Manager.
* **Prerequisites:** Milestone 6 completed.
* **Technical Concepts:** Architecture Decision Records (ADR), Blameless Postmortem culture, Executive communication.
* **Tasks:**
  1. Write all $4$ ADR files explaining the project's major architectural decisions and trade-offs.
  2. Write $2$ complete Postmortems grounded in real incidents encountered during Milestones 5 & 6.
  3. Clean up the codebase, capture screenshots of Grafana Dashboards and Trace Waterfalls, and embed them cleanly in `README.md`.
* **Expected Output:** A GitHub Portfolio Repository matching the quality standard of a Senior SRE at an international bank.
* **Acceptance Criteria:** Any Principal Engineer reviewing `README.md` and `docs/` for $10\text{ minutes}$ can grasp the business problem, system architecture, operational model, and your engineering depth.

---
