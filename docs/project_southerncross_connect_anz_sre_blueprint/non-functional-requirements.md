---
part_of: ./project_southerncross_connect_anz_sre_blueprint.md
title: Non-Functional Requirements
summary: Measurable targets for Tier-0/1/2 availability (99.99%/99.95%/99.9%), latency, scaling, KMS/mTLS security, tracing, and cost.
group: 1. Context & Requirements
related:
- ./sre-and-reliability.md
- ./security-and-compliance.md
- ./cloud-and-cost.md
---

## 5. NON-FUNCTIONAL REQUIREMENTS (MEASURABLE TARGETS)

### 5.1. Reliability
* **Availability Target:**
  * **Tier-0 (Voice IVR Routing & Customer Auth API):** **$99.99\%$** (maximum **$4.38\text{ minutes}$** downtime/month).
  * **Tier-1 (Self-Service Transactions & CTI Screen-Pop):** **$99.95\%$** (maximum **$21.9\text{ minutes}$** downtime/month).
  * **Tier-2 (Async Reconciliation & Reporting):** **$99.9\%$** (maximum **$43.8\text{ minutes}$** downtime/month).
* **SLI / SLO / SLA:**
  * *SLI Availability:* Ratio of valid requests returning HTTP `2xx/3xx/4xx` (excluding `429` caused by system overload) over total requests.
  * *SLI Latency:* Ratio of requests completing under the committed latency threshold.
  * *Error Budget Policy:* If $> 50\%$ of the monthly Error Budget is consumed within $7$ days, trigger a full Feature Freeze allowing only stability and security patches to deploy.
* **MTTR & Recovery:**
  * **MTTD (Mean Time to Detect):** $< 2\text{ minutes}$.
  * **MTTR (Mean Time to Recover):** $< 15\text{ minutes}$ for SEV1 incidents (via automated rollback & failover).
  * **RPO (Recovery Point Objective):** $< 1\text{ minute}$ (via DynamoDB Global Tables & Point-in-Time Recovery).
  * **RTO (Recovery Time Objective):** $< 10\text{ minutes}$ for DR regional failover (`ap-southeast-2` $\rightarrow$ `ap-southeast-4`).

### 5.2. Performance
* **API Response Time:**
  * IVR Auth & Routing API: **$\text{p50} < 60\text{ms}$**, **$\text{p95} < 120\text{ms}$**, **$\text{p99} < 180\text{ms}$** (total end-to-end IVR budget $< 1,500\text{ms}$ to maintain safe headroom under the $8,000\text{ms}$ AWS Connect limit).
  * Lambda Cold Start: **$\text{p99} < 250\text{ms}$** (using ARM64 Graviton2, lean Go/Python runtimes without bloated SDK bundles).
* **Database & Cache Performance:**
  * DynamoDB Single-Item Read/Write: **$\text{p99} < 15\text{ms}$**, **$0\%$ ThrottledRequests** at $2,250\text{ RPS}$ peak load.
  * ElastiCache Redis Session Lookup: **$\text{p99} < 3\text{ms}$**.
* **Linux Core Banking Adapter:**
  * CPU Utilization maintained at **$40\% - 65\%$** under peak load; stable Memory RSS (no linear growth over a $12\text{h}$ soak test); TCP `TIME_WAIT` sockets $< 2,000$ sockets.

### 5.3. Scalability
* **Horizontal & Auto Scaling:**
  * Lambda: Configure Reserved Concurrency for Tier-0 functions to prevent starvation by Tier-2 functions, combined with Provisioned Concurrency for the hottest Auth functions.
  * ECS Fargate (Core Banking Adapter): Target Tracking Auto Scaling based on CPU ($60\%$ threshold) and ALB RequestCountPerTarget ($300\text{ req/task}$ threshold), scaling from **$2$ to $12$ tasks within $< 90\text{ seconds}$**.
  * DynamoDB: On-Demand capacity mode to absorb unpredictable banking contact centre traffic spikes (instantly handling $2\times$ surges in $< 1\text{ second}$).

### 5.4. Security (Assurance Chapter Standards)
* **IAM & Least Privilege:** Dedicated IAM Role per Lambda function and ECS Task; mandatory **IAM Permission Boundary** blocking privilege escalation (`iam:*`, `organizations:*`).
* **Network Segmentation:** $100\%$ of Compute (Lambda, ECS, EC2) and Data tiers (DynamoDB, RDS/PostgreSQL, Redis) reside in **Private / Isolated Subnets**; AWS service communication uses **VPC Interface/Gateway Endpoints (PrivateLink)** with zero public Internet egress.
* **Encryption:**
  * *At Rest:* Encrypt all DynamoDB tables, S3 buckets, EBS volumes, SQS queues, and Secrets Manager entries using **AWS KMS Customer Managed Keys (CMK)** with annual automatic key rotation enabled.
  * *In Transit:* Enforce **TLS 1.3** from Client to API Gateway/ALB, and **mTLS (Mutual TLS)** between the Core Banking Adapter and the Mock Core Banking Ledger.
* **Vulnerability & Supply Chain:** $0$ `CRITICAL` or `HIGH` vulnerabilities (from Trivy/Checkov) permitted to pass the CI pipeline.

### 5.5. Observability
* **$100\%$ Trace Propagation:** Every request carries `X-Correlation-ID` and Amazon Connect `ContactId` end-to-end from Edge $\rightarrow$ Lambda $\rightarrow$ SQS $\rightarrow$ ECS Adapter $\rightarrow$ Database.
* **Structured JSON Logging:** All logs emit standardized JSON (`timestamp`, `level`, `service`, `contact_id`, `trace_id`, `latency_ms`, `status_code`) and pass through a **PII Redaction** filter prior to storage.

### 5.6. Cost Optimization
* **Controlled Budget:** AWS Budgets alerts configured at $50\%$, $80\%$, and $100\%$ thresholds.
* **Hardware & Storage Optimization:** Use **ARM64 (Graviton2)** architecture across all Lambda functions and ECS Fargate tasks ($\sim 20\%$ cost reduction, $\sim 15\%$ performance gain); S3 Lifecycle rules transition recordings/CTRs to `S3 Intelligent-Tiering` after $30$ days and `Glacier Deep Archive` after $365$ days; DynamoDB **TTL (Time-to-Live)** automatically expires temporary sessions after $24$ hours.

---
