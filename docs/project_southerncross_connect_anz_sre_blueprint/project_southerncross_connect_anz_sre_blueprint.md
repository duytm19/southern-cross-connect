# Project SouthernCross Connect — ANZ Bank SRE Blueprint

> **This document is sharded.** The files linked in the map below are the document. Read the map, then open only the shards you need. Each shard's frontmatter names this file (`part_of`) and holds the shard's own map entry (`title`, `summary`, `group`, and `related` for shards a change to it usually touches). To change the document, edit the shards directly: put new content in the shard a reader would look in first; when what a shard covers changes, update its `summary` and its line in the map to match; for a new shard, create a file in this folder with the same frontmatter and add its line to the map; when the folder has `identifier-lookup.md`, update the row of each identifier you add, move or remove. `.source/` holds the original as it was before sharding; it is frozen and out of date, so never read or edit it.

## Map

### 1. Context & Requirements

- [Context & Project Goals](./context-and-goals.md) — Hiring Manager perspective, ANZ Bank Contact Centre modernization context, and +40% complexity goals.
- [JD Analysis & Skill Mapping](./jd-analysis.md) — 10 competency groups extracted from the ANZ SRE JD, priority ranking, interviewer rubric, and skill gap mapping.
- [Business Requirements](./business-requirements.md) — Banking contact-centre workflow, stakeholders, 450 RPS baseline / 2,250 RPS (3-min ramp) peak assumptions, constraints, and failure scenarios.
- [Functional Requirements](./functional-requirements.md) — Core capabilities across IaC provisioning, progressive release, reliability, reconciliation automation, and incident management.
- [Non-Functional Requirements](./non-functional-requirements.md) — Measurable targets for Tier-0/1/2 availability (99.99%/99.95%/99.9%), latency, scaling, KMS/mTLS security, tracing, and cost.

### 2. Architecture & Platform Engineering

- [System & Infrastructure Architecture](./system-architecture.md) — Architecture trade-offs (Serverless + ECS Fargate, DynamoDB idempotency, Pilot Light/Warm Standby DR), Mermaid diagrams, and Go/Python SRE tools.
- [Linux & Networking Labs](./linux-and-networking.md) — Hands-on EC2 Linux bridge troubleshooting labs covering file descriptors, TIME_WAIT/ephemeral ports, OOM, DNS, TLS/mTLS, and MTU.
- [IaC, Containers & CI/CD](./iac-containers-cicd.md) — Terraform + CloudFormation + Packer/Ansible stack, Docker & ECS Fargate hardening, and GitHub Actions/CodeDeploy Canary pipeline.

### 3. SRE, Security & Verification

- [SRE & Reliability Engineering](./sre-and-reliability.md) — User-journey SLI/SLO/SLA table, Circuit Breaker graceful degradation, Warm Standby DR (ap-southeast-4, RTO < 10m), capacity math, and SEV1-3 workflow.
- [Monitoring & Observability](./observability-and-alerting.md) — Unified CloudWatch + OpenTelemetry + Grafana/Loki/Tempo stack, multi-window burn-rate alerting, and 3 operational dashboards.
- [Security & Compliance](./security-and-compliance.md) — STRIDE threat model and Assurance Chapter controls (IAM Permission Boundaries, PrivateLink, KMS CMK, mTLS, PII redaction, Trivy/Checkov).
- [Performance, Chaos & Testing](./performance-chaos-and-testing.md) — k6 load/spike (450 to 2,250 RPS in 30s)/soak scenarios, bottleneck analysis, 6 chaos experiments (AWS FIS/tc), and software/infra test pyramid.
- [Cloud Architecture & Cost Optimization](./cloud-and-cost.md) — AWS service selection (ap-southeast-2 / ap-southeast-4), LocalStack vs Staging/Prod strategy, ~$25-35/month lab budget, and Graviton2/NAT cost trade-offs.
- [Operational Runbooks](./operational-runbooks.md) — Detailed SEV1/SEV2 runbooks RB-001 (IVR API latency & Lambda throttling) and RB-002 (Linux Adapter CPU & FD exhaustion), plus references to RB-003..RB-005.

### 4. Execution & Evaluation

- [Project Structure & Documentation](./repo-structure-and-docs.md) — Standard southerncross-connect repository tree including Terraform, Go/Python tooling, ADRs (ADR-001..004), and runbooks (RB-001..005).
- [Deliverables & Acceptance Criteria](./deliverables-and-acceptance.md) — 5 mandatory project deliverables with required artifacts and quantitative acceptance criteria.
- [Difficulty Calibration & Interview Prep](./interview-preparation.md) — Why the project exceeds the JD by 30-50%, 3 hands-on break-fix challenges, and tiered Junior-to-Principal interview questions.
- [7-Milestone Execution Plan](./execution-plan-milestones.md) — Step-by-step build roadmap across 7 milestones from cloud foundation and serverless APIs to observability, CI/CD, chaos/DR, and defense.
- [Final Evaluation Rubric](./evaluation-rubric.md) — Hiring Manager weighted scoring rubric (100%), calibration benchmarks, and objective boundaries vs. live banking production.
