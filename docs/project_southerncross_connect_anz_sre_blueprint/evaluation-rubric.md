---
part_of: ./project_southerncross_connect_anz_sre_blueprint.md
title: Final Evaluation Rubric
summary: Hiring Manager weighted scoring rubric (100%), calibration benchmarks, and objective boundaries vs. live banking production.
group: 4. Execution & Evaluation
related:
- ./jd-analysis.md
- ./interview-preparation.md
---

## 24. FINAL EVALUATION RUBRIC (HIRING MANAGER SCORING MATRIX)

Upon project completion, the following Hiring Manager & Principal SRE evaluation rubric on a **$100$-point** scale applies:

| Category | Weight | Evaluation Criteria (Full-Marks Standard) |
| :--- | :---: | :--- |
| **1. Cloud Infrastructure (AWS)** | **$12\%$** | Multi-AZ architecture, clean separation of Public/Private/Isolated Subnets, appropriate use of VPC Endpoints, and deep mastery of Amazon Connect / Lambda / DynamoDB characteristics. |
| **2. Reliability Engineering (SRE)** | **$14\%$** | Well-defined SLIs/SLOs, Multi-window Burn-rate alerting, Circuit Breaker, Graceful Degradation, and DR drills with measured real-world RTO/RPO. |
| **3. Security & Assurance Posture** | **$12\%$** | Enforces IAM Permission Boundaries, KMS CMK, mTLS, PII log scrubbing, and automated compliance verification via `sec-posture-auditor`. |
| **4. Automation & Software Engineering** | **$12\%$** | Clean `recon-guard` (Go) and `sec-posture-auditor` (Python) codebases applying SOLID principles, sound concurrency/graceful shutdown handling, and $\ge 80\%$ unit test coverage. |
| **5. Observability** | **$10\%$** | Seamless integration of CloudWatch + the OTel/Grafana stack; `ContactId` & `trace_id` propagated across every layer; intuitive, actionable dashboards. |
| **6. Infrastructure as Code (IaC)** | **$10\%$** | Complete modular Terraform + CloudFormation integration + Packer/Ansible; remote state locking, drift detection, and $0$ Checkov High/Critical findings. |
| **7. CI/CD & Release Engineering** | **$8\%$** | Keyless OIDC pipeline without static credentials, integrated security scanning, and Canary deployments with automatic rollback in $< 60\text{s}$ driven by CloudWatch Alarms. |
| **8. Linux & Networking** | **$8\%$** | Demonstrates OS tuning (`ulimit`, `sysctl`), mTLS/connection pooling configuration, and fluency with `ss`, `tcpdump`, `lsof`, and `strace`. |
| **9. Troubleshooting & Chaos** | **$8\%$** | Successfully executes all $10$ fault-injection scenarios; applies systematic layer-by-layer diagnosis (Edge $\rightarrow$ Compute $\rightarrow$ OS $\rightarrow$ Network $\rightarrow$ Data) rather than guesswork. |
| **10. Documentation & Communication** | **$6\%$** | Crisp README, clear Mermaid diagrams, thorough ADRs, detailed Runbooks, and Blameless Postmortems written to international engineering culture standards. |
| **TOTAL SCORE** | **$100\%$** | |

### Competency Calibration Benchmark
* **$< 60\text{ points}$ — Junior DevOps Engineer:** Can provision basic infrastructure with Terraform and run applications on AWS, but lacks self-healing mechanisms, has loose security controls, and does not yet think in terms of SLO measurement.
* **$60 - 74\text{ points}$ — Middle DevOps Engineer:** Delivers working CI/CD pipelines, monitoring, and stable services, but data reconciliation (`recon-guard`), Linux/Network-level troubleshooting, and Chaos Engineering remain only at a basic level.
* **$75 - 89\text{ points}$ — Senior DevOps / Site Reliability Engineer (Meets ANZ Bank Hiring Bar):** Commands the entire Serverless + Container + Linux Bridge architecture; demonstrates automated reconciliation, Assurance Chapter–grade security controls, SLO Burn-rate design, and systematic 24x7 incident response.
* **$90 - 100\text{ points}$ — Staff / Infrastructure Software Engineer:** Not only operates systems at an exceptional level, but also builds production-grade infrastructure tooling (Go/Python) and evaluates cost/performance/reliability trade-offs at an architect level.

### Objective Reality: What This Project Proves vs. What Still Requires Live Production
* **Capabilities proven $100\%$ through this Project:** Distributed systems architecture on AWS; Go/Python engineering for financial reconciliation & security auditing; mastery of Terraform, Canary CI/CD, and OpenTelemetry; and deep Linux/Network/Chaos debugging skills. These provide concrete proof to clear technical and System Design interview rounds.
* **Experiences unique to live Production at ANZ Bank:** The high-stakes pressure of a SEV1 Bridge Call at $2\text{ AM}$ with dozens of managers and teams across multiple time zones; real-world cross-departmental Change Management approvals in ServiceNow; and idiosyncratic failure modes from decades-old legacy banking Mainframe/Core Banking infrastructure. Completing this project equips you with an established "operational muscle memory" to onboard into that environment many times faster than a typical candidate.
