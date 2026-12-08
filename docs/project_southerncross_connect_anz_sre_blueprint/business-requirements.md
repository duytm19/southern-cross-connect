---
part_of: ./project_southerncross_connect_anz_sre_blueprint.md
title: Business Requirements
summary: Banking contact-centre workflow, stakeholders, 450 RPS baseline / 2,250 RPS (3-min ramp) peak assumptions, constraints, and failure scenarios.
group: 1. Context & Requirements
related:
- ./non-functional-requirements.md
- ./performance-chaos-and-testing.md
---

## 3. BUSINESS REQUIREMENTS

### 3.1. Business Context
**ANZ (Australia & New Zealand Banking Group)** operates **SouthernCross Connect** — a cloud contact centre platform and API integration gateway serving **$4.5$ million retail and commercial customers**. When a customer calls the contact centre (or sends a message via the Mobile Banking app), the platform must:

1. Identify and authenticate the customer via **IVR (Interactive Voice Response)** using a Customer Registration Number (CRN) and PIN/OTP or Voice Biometrics token in **under $2$ seconds**.
2. Intelligently route calls (**ACD - Automatic Call Distribution**) based on urgency (e.g., lost card/financial fraud reports receive VIP queue priority) and agent availability (**WFM - Workforce Management**).
3. Deliver real-time contextual data to the agent desktop (**CTI Screen-Pop**) and execute self-service transactions (card lock, recent transaction inquiry, interest rate lookup).
4. Ensure **$100\%$ of transactions and Contact Trace Records (CTR)** are accurately reconciled with the Core Banking system and retained for $7$ years to satisfy banking audit regulations.

### 3.2. Stakeholders
* **Retail & Commercial Banking Customers:** Require fast contact centre connection, zero dropped calls, secure authentication, and seamless self-service.
* **Contact Centre Agents ($2,500+$ agents across Melbourne, Sydney, and Manila):** Require CTI Screen-Pop customer context to load in $< 500\text{ms}$ as soon as the phone rings.
* **Assurance Chapter & CISO Office:** Mandate strict compliance with APRA CPS 234 and PCI-DSS (card numbers and PINs must never appear in plaintext in logs), with all IAM permissions enforcing Least Privilege.
* **Core Banking Platform Team:** Owns the internal Ledger system; requires Contact Centre APIs to implement Rate Limiting, Circuit Breakers, and Idempotency to protect Core Banking from overload.
* **SRE & Operations Squad (24x7 On-Call — Your Role):** Accountable for Availability, Latency SLOs, Incident Response, Automation, and Cost Efficiency.

### 3.3. System & Infrastructure Requirements
* **Multi-protocol Support:** REST/HTTPS (TLS 1.3) for API Gateway & IVR webhooks; mTLS for downstream connections to the Core Banking Adapter; WebSocket/SSE for CTI Screen-Pop; Event Streaming (SQS/Kinesis) for CTR & Reconciliation.
* **Mandatory Multi-AZ Architecture:** All stateful and compute components must be distributed across at least $3$ Availability Zones in AWS Region `ap-southeast-2` (Sydney), with Disaster Recovery failover to `ap-southeast-4` (Melbourne).
* **Zero-Trust & Auditability:** Every API call must be authenticated and authorized (JWT/OAuth2 + IAM); all infrastructure changes must go through IaC and be logged by AWS CloudTrail.

### 3.4. Expected Traffic & Growth Assumptions
* **Normal Traffic (Baseline):**
  * $120$ Concurrent Calls, averaging $15$ new calls/second.
  * $450\text{ Requests/sec (RPS)}$ to the Banking & IVR API cluster (averaging $30$ API calls/call across IVR, Auth, CTI, and Ledger lookup).
  * $1,200\text{ events/minute}$ ingested into the Reconciliation Stream.
* **Peak / Banking Incident Surge Traffic (Peak / Surge):**
  * **$5\times$ Baseline ($2,250\text{ RPS}$, $600$ concurrent calls)** within $3$ minutes during Reserve Bank of Australia (RBA) interest rate announcements or Mobile Banking app maintenance/outages.
* **Growth Assumptions ($12$ months):** $35\%$ growth in AI-assisted IVR self-service call volume and $50\%$ growth in API integrations from new squads.

### 3.5. Production Constraints
1. **Amazon Connect $8$-second Constraint:** Every synchronous Lambda invoked from a Contact Flow must return a result under $8$ seconds (internal target $< 1.5\text{s}$); otherwise, the call immediately transitions to the Error Branch.
2. **Sensitive Data Protection (PCI-DSS & PII):** PINs, CVVs, and full card numbers must never appear in CloudWatch Logs, Loki, X-Ray/Tempo traces, or DynamoDB.
3. **Optimized Operational Budget:** Must be runnable in a personal AWS account with controlled cost (Lab mode under $\$45/\text{month}$ using scheduled start/stop, Graviton2, and LocalStack for the local dev loop).

### 3.6. Failure Scenarios & Operational Challenges
* **Operational Challenge 1 (Split-Brain State):** A customer requests a card lock via IVR $\rightarrow$ Core Banking locks the card successfully, but the response times out at API Gateway $\rightarrow$ IVR reports an error to the customer and fails to record the state in Contact Centre $\rightarrow$ State divergence between the $2$ systems.
* **Operational Challenge 2 (Thundering Herd / Retry Storm):** Core Banking slows down (latency spikes from $100\text{ms}$ to $4\text{s}$), and Lambdas retry simultaneously without jitter or circuit breakers, exhausting the Linux Core Banking Adapter's connection pool and causing a cascading outage.
* **Operational Challenge 3 (Security & Configuration Drift):** An engineer widens an IAM policy or opens a Security Group port while debugging an incident at $2\text{ AM}$ and forgets to revert it, introducing a compliance gap for the Assurance Chapter.

---
