---
part_of: ./project_southerncross_connect_anz_sre_blueprint.md
title: Difficulty Calibration & Interview Prep
summary: Why the project exceeds the JD by 30-50%, 3 hands-on break-fix challenges, and tiered Junior-to-Principal interview questions.
group: 4. Execution & Evaluation
related:
- ./linux-and-networking.md
- ./evaluation-rubric.md
---

## 22. DIFFICULTY CALIBRATION & INTERVIEW PREPARATION

### 22.1. Why Is This Project $30 - 50\%$ Harder Than the JD?
* **What the JD asks for:** Operate AWS Connect/Lambda/DynamoDB, write Terraform/CloudFormation, know CloudWatch, and handle incidents.
* **How this project raises the bar (+40%):** Instead of merely configuring off-the-shelf managed services, you **build a financial reconciliation engine in Go (`recon-guard`)** and **a security posture auditing tool in Python (`sec-posture-auditor`) from scratch**; you **directly solve Linux Kernel / TCP Socket / mTLS problems** at the Adapter tier; and you implement **Multi-Window Burn-Rate SLOs + OpenTelemetry + Chaos Engineering** — the exact engineering capabilities expected of a true Senior SRE / Platform Engineer at Big Tech and major banks.

### 22.2. Hands-On Technical Verification (Technical Break-Fix Challenges)
After completing the project, validate your operational readiness through $6$ time-boxed challenges ($30\text{ minutes}$ each):

1. **Challenge 1 (Mystery Latency):** Silently configure `tcp_tw_reuse=0` and shrink the ephemeral port range on the Linux Adapter, then run k6 at $800\text{ RPS}$. Identify the root cause of the network bottleneck using only Linux CLI tools in $< 15\text{ minutes}$.
2. **Challenge 2 (Silent Data Divergence):** Stop `recon-guard`, inject $10\%$ packet loss into the DB connection for $2\text{ minutes}$, then restart `recon-guard` and write SQL/DynamoDB queries proving that $0$ transactions were lost.
3. **Challenge 3 (IAM Permission Boundary Trap):** Create a new Lambda function that needs to read from Secrets Manager, which fails with `AccessDenied` even though its Identity Policy grants `secretsmanager:GetSecretValue`. Pinpoint the cause in `PermissionsBoundary` and fix it in accordance with Least Privilege.
4. **Challenge 4 (Poison Pill Message in SQS):** Push a malformed JSON message onto the SQS queue that causes the worker to crash repeatedly. Configure `maxReceiveCount` and a DLQ Redrive Policy to isolate the poison pill without blocking valid transactions behind it.
5. **Challenge 5 (Canary Stuck):** Create a CloudWatch Alarm stuck in `INSUFFICIENT_DATA` that prevents a CodeDeploy Canary from completing. Diagnose the alarm's `TreatMissingData` configuration.
6. **Challenge 6 (Cost Spike Investigation):** Simulate a surging NAT Gateway bill caused by S3/DynamoDB traffic routing out through the Internet path; diagnose it via VPC Flow Logs and optimize it with VPC Gateway Endpoints.

### 22.3. Tiered Interview Questions (Junior $\rightarrow$ Mid $\rightarrow$ Senior/Principal)

* **Junior / Mid-Level:**
  1. *What is the difference between an SLI, SLO, and SLA? Provide a concrete example for an IVR contact centre authentication API.*
  2. *Why do we need a DynamoDB Lock Table when using S3 for Terraform Remote State? What happens if $2$ pipelines run `terraform apply` simultaneously without locking?*
  3. *Explain the difference between a Security Group and a Network ACL (NACL) in an AWS VPC. When would you use both?*
  4. *A Pod/Container reports `OOMKilled` (Exit Code 137). What is your step-by-step investigation process?*
* **Senior SRE / ANZ Bank Focus:**
  5. *(Real-World Scenario)* *"The Contact Centre reports a spike in HTTP 504 errors from API Gateway at 10:00 AM on Monday. CloudWatch shows Lambda duration jumping from $120\text{ms}$ to $7.9\text{s}$, yet both DynamoDB and Core Banking DB CPU remain very low ($< 20\%$). What do you inspect next?"*
     * *Senior-Level Answer Guide:* Check for **Connection Pool exhaustion** on the Core Banking Adapter, **SNAT port exhaustion** on the NAT Gateway, or **Lock Contention** at the application/database layer (many threads waiting on the same row lock keeps DB CPU low while lock wait time skyrockets). Use Distributed Tracing (Tempo) to immediately spot which span consumes $7.8\text{s}$.
  6. *"How do you design an Idempotency mechanism for a funds transfer or card-lock API call so that if a client retries $3$ times due to flaky connectivity, the system executes the operation exactly $1$ time?"*
     * *Answer Guide:* Use an `Idempotency-Key` (UUIDv4) combined with DynamoDB **Conditional Writes (`attribute_not_exists(pk)`)** storing an `IN_PROGRESS` state (with a short TTL) $\rightarrow$ execute the Core Banking call $\rightarrow$ update to `COMPLETED` and cache the response payload to replay for subsequent retries.
  7. *"The Security team (Assurance Chapter) requires guarantees that no developer can accidentally deploy a non-compliant AWS resource (e.g., public S3 bucket or missing KMS encryption), without slowing down the Product team's release velocity. How do you design a Defense-in-Depth control system?"*
     * *Answer Guide:* Combine $3$ layers: (1) **Preventive** in CI via `Checkov/OPA` + in AWS via **IAM Permission Boundaries & SCPs** (blocking violations at creation time); (2) **Detective** via `sec-posture-auditor` & AWS Config; (3) **Corrective** via auto-remediation that automatically revokes non-compliant rules.
  8. *"Compare the pros and cons of On-Call alerting based on static thresholds (e.g., Error Rate $> 1\%$ over $5\text{ minutes}$) versus Multi-Window Burn-Rate Alerting. Why do mature SRE teams move to Burn-Rate?"*

---
