---
part_of: ./project_southerncross_connect_anz_sre_blueprint.md
title: Context & Project Goals
summary: Hiring Manager perspective, ANZ Bank Contact Centre modernization context, and +40% complexity goals.
group: 1. Context & Requirements
related:
- ./jd-analysis.md
---

# PRODUCTION-GRADE MOCK PROJECT BLUEPRINT: PROJECT "SOUTHERNCROSS CONNECT"

**Target Role:** Site Reliability Engineering (SRE - 24x7 On-Call) — Strategic Partner to ANZ Bank (Big 4 Bank in Australia)  
**Design Complexity:** +40% above JD requirements (Enterprise Banking Production-Grade)  
**Document Purpose:** Overall architecture, technical specifications, 7-Milestone execution roadmap, and Hiring Manager-grade evaluation criteria.

---

## 1. CONTEXT AND GOALS

### 1.1. Realistic Assessment from a Hiring Manager & Principal SRE Perspective
This Job Description (JD) is not a conventional web-application DevOps role. When analyzing the full JD — combining the **SRE 24x7 On-Call** title, the **Assurance Chapter / Cloud Security Controls** section, and the technical requirements covering **AWS Connect, Lambda, DynamoDB, Reconciliation, AuthN/AuthZ, Terraform/CloudFormation, GitHub Actions/Codefresh, ServiceNow/JIRA** — the actual engineering context at ANZ Bank becomes very clear:

ANZ Bank is modernizing its **Contact Centre & Omnichannel Banking Platform** — migrating from legacy telecommunications systems (Legacy IVR/ACD/CTI) to a **Cloud-Native Event-Driven Architecture on AWS (Amazon Connect + Serverless + API Microservices)** serving millions of financial transactions daily under strict Australian banking regulatory oversight (APRA CPS 234, PCI-DSS).

### 1.2. Mock Project Goals
Rather than building a disconnected Kubernetes cluster unrelated to the JD, we will build **Project SouthernCross Connect** — a **Cloud-Native Banking Contact Centre, API Gateway & Automated Financial/Call-State Reconciliation Platform** on AWS, engineered at **+40%** higher difficulty than the JD through:

1. **Realistic Hybrid Architecture (Hybrid Serverless + Containerized Linux Bridge):** Combines AWS Serverless (`Amazon Connect` simulation, `API Gateway`, `Lambda`, `DynamoDB`, `EventBridge`, `SQS`) with an `ECS Fargate` & `EC2 Linux` cluster acting as the **Core Banking Adapter & SIP/CTI Telemetry Bridge** — enabling mastery of both the JD's Serverless architecture and Linux OS Internals, TCP/IP/TLS Networking, and Container orchestration.
2. **Custom SRE & Security Tooling in Go and Python:** Builds an automated data reconciliation engine (*Reconciliation Engine*) and a security compliance auditing tool (*Assurance Posture Auditor*) directly addressing *"reconciliation, integrations, abstractions, authorizations, authentication"* and *"security controls posture"* in the JD.
3. **True 24x7 SRE Operations:** Applies Multi-window Burn-rate SLO Alerts, Canary Deployment with automated rollback, Chaos Engineering (injecting network faults, database failures, file descriptor exhaustion, and CPU saturation), and an Enterprise-grade incident response Runbook suite integrated with ServiceNow/JIRA workflows.

---
