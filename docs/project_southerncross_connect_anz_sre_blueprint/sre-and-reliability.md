---
part_of: ./project_southerncross_connect_anz_sre_blueprint.md
title: SRE & Reliability Engineering
summary: User-journey SLI/SLO/SLA table, Circuit Breaker graceful degradation, Warm Standby DR (ap-southeast-4, RTO < 10m), capacity math, and SEV1-3 workflow.
group: 3. SRE, Security & Verification
related:
- ./non-functional-requirements.md
- ./observability-and-alerting.md
- ./operational-runbooks.md
---

## 11. SRE & RELIABILITY ENGINEERING

### 11.1. Service Level Objectives (SLIs, SLOs, SLAs & Error Budgets)

| User Journey | SLI (Measurement Indicator) | SLO (Internal Target) | SLA (Bank Commitment) | Error Budget ($30$ days) |
| :--- | :--- | :--- | :--- | :--- |
| **1. IVR Call Entry & Auth** | Ratio of IVR authentication requests returning valid HTTP 200/401 within **$< 500\text{ms}$** total latency | **$99.99\%$** | $99.95\%$ | **$4.38\text{ minutes}$** (or $0.01\%$ of requests) |
| **2. Core Banking Card Freeze / Lookup** | Ratio of transactions completed successfully via the Adapter with latency **$\text{p99} < 800\text{ms}$** | **$99.95\%$** | $99.90\%$ | **$21.9\text{ minutes}$** ($0.05\%$ of requests) |
| **3. Contact State & Ledger Reconciliation** | Ratio of CTR events reconciled with the Core Ledger within **$< 60\text{ seconds}$** | **$99.90\%$** | $99.50\%$ | **$43.8\text{ minutes}$** ($0.10\%$ of events) |

### 11.2. High Availability & Graceful Degradation
* **Multi-AZ Active-Active:** API Gateway, Lambda, ECS Tasks, and DynamoDB automatically distribute across $3\text{ AZs}$ (`ap-southeast-2a`, `2b`, `2c`).
* **Circuit Breaker Pattern:** Inside `Core Banking Adapter`, implement a Circuit Breaker library (`sony/gobreaker` or a custom state machine): if $50\%$ of requests to Core Banking fail within $10$ seconds, the circuit trips (Open State) for $30$ seconds, returning a fast fallback response so the IVR switches to **Graceful Degradation** (enqueueing the request in SQS for asynchronous processing instead of blocking the entire contact centre).

### 11.3. Disaster Recovery (DR Strategy)
* **Model:** Warm Standby in secondary Region `ap-southeast-4` (Melbourne).
* **Data Replication Mechanisms:** DynamoDB Global Tables automatically replicate data cross-region ($< 1\text{ second}$ replication lag); S3 Cross-Region Replication (CRR) synchronizes call recordings and audit logs; a PostgreSQL Read Replica in Melbourne stands ready to be promoted to Primary.
* **Failover Testing:** Uses Route 53 Health Checks + DNS Failover Routing Policy. Conduct regular DR drills (failing the Sydney health check and verifying that traffic automatically shifts to Melbourne with zero loss of reconciliation data in $< 10\text{ minutes}$).

### 11.4. Capacity Planning
* **Lambda Concurrency Formula:**
  $$\text{Concurrency} = \text{RPS} \times \text{Average Duration (seconds)}$$
  *Example:* At a peak load of $2,250\text{ RPS}$ with an average execution duration of $0.12\text{s}$, the system requires:
  $$2,250 \times 0.12 = 270\text{ concurrent executions}$$
  We configure **Reserved Concurrency $= 500$** for the Tier-0 function group ($\sim 85\%$ headroom) and **Provisioned Concurrency $= 100$** for the IVR Auth function to eliminate cold starts.

### 11.5. Incident Management & 24x7 On-Call Workflow
* **Severity Levels:**
  * **SEV1 (Critical):** Widespread contact centre call drops or complete customer inability to authenticate via IVR (Error Budget burn rate $> 14.4\times$). *On-Call Response SLA: $< 5\text{ minutes}$.*
  * **SEV2 (Major):** Degradation of a critical feature (e.g., automated card freeze failing, requiring fallback to human agents) or SLO latency breach (Error Budget burn rate $> 6\times$). *Response SLA: $< 15\text{ minutes}$.*
  * **SEV3 (Minor):** Asynchronous reconciliation lag $> 5\text{ minutes}$, or a single non-critical node failure with automatic recovery. *Handled during business hours.*
* **5-Step On-Call Workflow:** `Acknowledge Alert (5m)` $\rightarrow$ `Triage & Assess Customer Impact` $\rightarrow$ `Mitigate First (Rollback / Failover / Feature Flag)` $\rightarrow$ `Deep RCA` $\rightarrow$ `Blameless Postmortem (within 48h) & JIRA Action Items`.

---
