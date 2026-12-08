---
part_of: ./project_southerncross_connect_anz_sre_blueprint.md
title: JD Analysis & Skill Mapping
summary: 10 competency groups extracted from the ANZ SRE JD, priority ranking, interviewer rubric, and skill gap mapping.
group: 1. Context & Requirements
related:
- ./context-and-goals.md
- ./evaluation-rubric.md
---

## 2. JOB DESCRIPTION ANALYSIS (JD ANALYSIS)

### 2.1. Requirement Breakdown Across 10 Competency Groups

| Competency Group | Extracted JD Details & Implicit Expectations |
| :--- | :--- |
| **1. Core Technical Skills** | $\ge 5$ years of SRE experience; engineering mindset for API-based applications, event-driven architecture, distributed systems, and data synchronization/reconciliation. |
| **2. Infrastructure & Cloud Skills** | **AWS** as the core platform: **Amazon Connect**, **Lambda**, **DynamoDB**, **S3**, **CloudWatch**, **IAM**. Deep understanding of Serverless architecture, concurrency limits, and Multi-AZ resilience. |
| **3. DevOps & Automation** | **Terraform** and **CloudFormation** (IaC); **GitHub Actions** and **Codefresh** (CI/CD); deployment workflow automation and minimizing manual operations (toil reduction). |
| **4. SRE & Reliability Engineering** | **24x7 On-Call** rotation, Incident Management, defining & operating **SLIs, SLOs, SLAs**, Error Budgets, strong Ownership mindset, and proactive incident prevention. |
| **5. Networking & Linux** | Network fundamentals for Contact Centre & API systems: HTTP/HTTPS, TLS/mTLS, DNS, WebRTC/SIP signaling, TCP connection pooling, VPC routing/PrivateLink, and Linux troubleshooting for adapter services. |
| **6. Monitoring & Observability** | **CloudWatch** (Metrics, Logs, Alarms) combined with a modern Observability ecosystem (Distributed Tracing, end-to-end Correlation ID across call $\rightarrow$ IVR $\rightarrow$ API $\rightarrow$ Core Banking). |
| **7. Security & Compliance** | *(Critical — located in the Assurance Chapter section)*: Managing and uplifting **Security Controls Posture**, IAM Least Privilege, AuthN/AuthZ (OAuth2/JWT/mTLS), Secure Coding Practices, and protecting financial/PII data. |
| **8. Software Engineering & Scripting** | Passion for **Software Engineering**, building *abstractions, integrations, reconciliation* layers in Python/Go/TypeScript; writing clean, unit-tested code with rigorous error handling. |
| **9. Production Operations** | Enterprise operational workflows: **JIRA**, **ServiceNow** (Change Request, Incident Ticket, CMDB), **QlikSense** (KPI/SLA reporting for management), resolving incidents following standardized processes. |
| **10. Communication & Collaboration** | Working in an Agile/Lean environment, partnering with Security Partners (Assurance Chapter), Product Squads, and teams based in Australia (ANZ Bank). |

### 2.2. Priority Assessment

* **Must-have (Mandatory strengths to pass the technical interview rounds):**
  * AWS Core & Serverless (`IAM`, `Lambda`, `DynamoDB`, `S3`, `CloudWatch`, `API Gateway`, architecture and execution flow of `Amazon Connect`).
  * Infrastructure as Code (`Terraform` — writing production-grade modules, state management; reading and understanding `CloudFormation`).
  * SRE Core & On-Call (`SLI/SLO/SLA`, Incident Triage, Root Cause Analysis, troubleshooting distributed systems).
  * Security Posture (`IAM Least Privilege`, `AuthN/AuthZ`, KMS encryption, API security).
* **Important (Creates a strong competitive advantage):**
  * CI/CD (`GitHub Actions`, understanding safe deployment strategies such as Canary/Blue-Green similar to `Codefresh`).
  * Software Engineering for SRE (building tools/services for `Reconciliation`, `Integration`, and `Abstraction` in Python or Go).
  * Contact Centre Domain (`IVR` - Interactive Voice Response, `ACD` - Automatic Call Distribution, `CTI` - Computer Telephony Integration, Contact Trace Records - CTR).
* **Nice-to-have (Process familiarity for fast onboarding):**
  * ITSM workflows with `ServiceNow`, task tracking with `JIRA`, and exporting metrics for `QlikSense`.
* **Advanced / Bonus (Differentiators for Senior/Principal level):**
  * End-to-end OpenTelemetry Distributed Tracing across Serverless + Containers, controlled Chaos Engineering, and diagnosing bottlenecks down to the Linux Kernel / TCP stack.

### 2.3. Assessment of True Required Capabilities (Interviewer Perspective)

1. **AWS Connect & Contact Centre Domain (IVR, ACD, CTI, WFM):**
   * *What does the interviewer want to verify?* Do you understand how a customer voice call/chat session translates into technical cloud events? When a customer presses keys in the IVR or authenticates via voice/PIN, Lambda is invoked synchronously with an ultra-tight timeout (the $8$-second limit of Amazon Connect!) — if the API slows down, the call drops immediately.
   * *Real-world scenario:* During peak load (e.g., an ANZ Internet Banking outage), inbound call volume to the contact centre spikes $10\times$. Lambda hits `ConcurrentExecutionLimitExceeded`, DynamoDB gets throttled, and Contact Trace Records (CTR) streamed via Kinesis lag behind.
   * *Interview question:* *"Amazon Connect limits a Lambda invocation inside a Contact Flow to 8 seconds. If the Core Banking API takes 6–10 seconds to respond during peak traffic, how do you design the architecture and fallback mechanism so customers don't experience dropped calls?"*
2. **Reconciliation, Integrations & Abstractions:**
   * *What does the interviewer want to verify?* In banking, state between the engagement channel (Contact Centre / API Gateway) and the system of record (Core Banking Ledger) must never diverge. Do you know how to design **Idempotency** (preventing duplicate processing on retries) and **Async Reconciliation** (asynchronous reconciliation to detect and self-heal data discrepancies)?
   * *Interview question:* *"An emergency card-lock request via IVR updated state in the Contact Centre channel, but timed out when calling Core Banking. How does the system detect and automatically reconcile the mismatch without locking the wrong card or dropping the request?"*
3. **Security Controls Posture & AuthN/AuthZ (Assurance Chapter):**
   * *What does the interviewer want to verify?* You don't just "make it work" — you "make it secure and provably compliant." You can distinguish Authentication (mTLS, Cognito/OIDC, STS) from Authorization (IAM Policies, API Gateway Custom Authorizer, Fine-grained access control), and automatically detect misconfigurations (drift/misconfiguration).
   * *Interview question:* *"How do you design guardrails to prevent a Lambda function in one squad from unauthorized access to another squad's DynamoDB table even if a developer accidentally attaches overly broad permissions?"* (Expected answer: IAM Permission Boundaries, Resource-based Policies, KMS Key Policies, and SCPs).
4. **24x7 On-Call SRE & Troubleshooting:**
   * *What does the interviewer want to verify?* Composure under pressure, systematic elimination (hypothesis-driven debugging), prioritizing **Mitigate (restore service first) $\rightarrow$ Investigate (find root cause second)**, and writing high-quality Blameless Postmortems.

### 2.4. Skill Gap Analysis & Project Mapping

| JD Requirement | Technical Competency | Project Implementation (SouthernCross Connect) | Expected Outcome |
| :--- | :--- | :--- | :--- |
| **AWS Connect + IVR/ACD/CTI** | Event-driven voice/chat flow, $8\text{s}$ timeout budget, CTR streaming | Build a **Connect Flow Simulator & IVR Orchestrator** simulating the full IVR $\rightarrow$ Lambda $\rightarrow$ Core Banking $\rightarrow$ Kinesis/SQS CTR stream flow. | Deep understanding of a Contact session lifecycle, timeout budgets, and graceful degradation. |
| **Lambda, DynamoDB, S3, IAM** | Serverless performance, single-table design, KMS encryption, Permission Boundaries | Deploy Serverless APIs handling auth & balance lookup on DynamoDB Global Tables, storing audits/recordings in S3 with IAM least privilege. | Optimize cold starts, prevent DynamoDB hot partitions, and design zero-trust IAM. |
| **Reconciliation & Abstractions** | Idempotency keys, Eventual consistency, Automated state healing | Implement **`recon-guard` (Go)** for real-time & batch reconciliation between Contact Events (DynamoDB/S3) and Core Banking Ledger (PostgreSQL). | Mastery of designing zero-data-loss financial systems. |
| **Assurance & Security Posture** | Continuous compliance, mTLS, Secrets rotation, Static & Runtime scanning | Implement **`sec-posture-auditor` (Python)** + integrate Checkov, Trivy, KMS CMK, AWS Secrets Manager, and API Custom Authorizer. | Ability to audit infrastructure security posture and auto-remediate misconfigurations. |
| **Terraform & CloudFormation** | Modular IaC, Remote state locking, Drift detection, Multi-env | 100% infrastructure written in Modular Terraform + CloudFormation Stack for Connect/SAM + GitHub Actions drift detection pipeline. | Enterprise-grade infrastructure lifecycle management with zero manual Console changes. |
| **CI/CD (GitHub Actions / Codefresh)** | Automated testing, Canary release, Auto-rollback, Change gating | Multi-stage GitHub Actions pipeline + AWS CodeDeploy Canary traffic shifting ($10\% \rightarrow 50\% \rightarrow 100\%$) with a ServiceNow CR mock gate. | Zero-downtime deployments and automated rollback in $< 60$ seconds on failure. |
| **Observability & SRE (SLI/SLO)** | Golden signals, OpenTelemetry tracing, Multi-window burn-rate alerts | CloudWatch + Prometheus/Grafana/Loki/Tempo; propagate `ContactId` & `trace_id` across every tier; configure SLO Burn-Rate Alerting. | Reduce MTTR below $10$ minutes and eliminate alert fatigue. |
| **Linux & Networking (+40% Depth)** | Kernel tuning, TCP/TLS debugging, FD/CPU/Memory profiling | Operate **Core Banking & CTI Adapter** on EC2 Linux / ECS Fargate; practice debugging with `ss`, `tcpdump`, `strace`, `perf`, `lsof`. | Resolve complex OS and network-layer failures where Serverless-only engineers get stuck. |

---
