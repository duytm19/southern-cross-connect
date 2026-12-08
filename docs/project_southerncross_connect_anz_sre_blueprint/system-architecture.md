---
part_of: ./project_southerncross_connect_anz_sre_blueprint.md
title: System & Infrastructure Architecture
summary: Architecture trade-offs (Serverless + ECS Fargate, DynamoDB idempotency, Pilot Light/Warm Standby DR), Mermaid diagrams, and Go/Python SRE tools.
group: 2. Architecture & Platform Engineering
related:
- ./sre-and-reliability.md
- ./iac-containers-cicd.md
- ./cloud-and-cost.md
---

## 6. SYSTEM & INFRASTRUCTURE ARCHITECTURE

### 6.1. Architecture Design & Trade-offs

As a Principal SRE & Cloud Architect, technology choices are driven by ANZ Bank's real-world problem space and targeted deep-skill development rather than industry hype:

1. **Serverless (Lambda/Connect/DynamoDB) + ECS Fargate vs. Kubernetes (EKS):**
   * *Choice:* Use **AWS Serverless** for the Contact Centre & API Edge tier ($100\%$ aligned with the ANZ JD stack) combined with **ECS Fargate + EC2 Linux** for the *Core Banking Adapter & Observability Gateway* tier rather than standing up an EKS cluster.
   * *Rationale & Trade-off:* Running EKS costs at least $\sim \$150 - \$200/\text{month}$ for the Control Plane + Worker nodes alone and does not appear anywhere in the JD. By contrast, **Lambda + DynamoDB** accurately mirrors ANZ's Contact Centre architecture, while **ECS Fargate + EC2 Linux** provides hands-on practice with containerization, multi-stage Docker builds, `systemd`, TCP/mTLS connection pooling, and Linux kernel troubleshooting at $1/5$ the cost.
2. **Microservices (Event-Driven) vs. Monolithic:**
   * *Choice:* Split into $4$ lightweight domain services (`Auth & IVR Service`, `CTI & Routing Service`, `Core Banking Adapter`, `Reconciliation Engine`) communicating via EventBridge/SQS.
   * *Rationale & Trade-off:* Enables fault isolation (Bulkhead pattern)—if the reconciliation service slows down, customer calls continue uninterrupted. The trade-off is higher distributed debugging complexity, which is mitigated with OpenTelemetry Distributed Tracing.
3. **Single Region (Multi-AZ) + Warm Standby DR vs. Active-Active Multi-Region:**
   * *Choice:* Run Active-Active across **$3\text{ AZs}$** in `ap-southeast-2` (Sydney) and deploy a **Pilot Light / Warm Standby DR** setup (DynamoDB Global Tables + Terraform DR module) in `ap-southeast-4` (Melbourne).
   * *Rationale & Trade-off:* Active-Active Multi-Region doubles infrastructure cost and introduces severe complexity for banking transaction locking. Multi-AZ survives an entire Data Center outage, and automated DR failover to Melbourne satisfies Australian banking APRA compliance standards.
4. **Public vs. Private & Isolated Subnets:**
   * *Choice:* Place only the ALB and NAT Gateways in Public Subnets; place all Lambda functions, ECS Tasks, and EC2 Linux nodes in Private Subnets; and place Databases (PostgreSQL Core Ledger & Redis) in Isolated Subnets (with no route to the Internet).
5. **Managed Services vs. Self-Hosted:**
   * *Choice:* Use Managed Services for core stateful/messaging infrastructure (`DynamoDB`, `SQS`, `KMS`, `CloudWatch`) to reduce operational toil, while self-hosting **Prometheus + Grafana + Loki + Tempo** on EC2/ECS to gain deep Observability mastery and lower costs compared to CloudWatch Logs Insights/X-Ray at high volume.
6. **Push vs. Pull Monitoring:**
   * *Choice:* Combine both—**Push** metrics from Lambda (since Lambda is short-lived and cannot be scraped) via the OpenTelemetry Collector / CloudWatch Metric Streams, and **Pull** metrics from ECS Fargate & EC2 Linux via Prometheus.
7. **Synchronous vs. Asynchronous Communication:**
   * *Choice:* **Synchronous (HTTPS/mTLS)** for IVR authentication and real-time balance lookup flows; **Asynchronous (EventBridge + SQS + DLQ)** for Contact Trace Records (CTR) ingestion, financial reconciliation, and notifications.

### 6.2. Overall Architecture Diagrams (Mermaid Architecture Diagrams)

#### Diagram 1: System, Network & Security Architecture (AWS `ap-southeast-2`)
```mermaid
flowchart TB
    subgraph External["External / Customer Edge"]
        Caller["Customer Voice / Mobile App<br/>(Amazon Connect Simulator)"]
        Agent["Contact Centre Agent<br/>(CTI WebSocket Client)"]
        WAF["AWS WAF + Route 53<br/>(DNS & DDoS Protection)"]
    end

    subgraph VPC["AWS VPC (10.0.0.0/16) - ap-southeast-2 (3 AZs)"]
        subgraph PublicSubnets["Public Subnets (10.0.1.0/24, 10.0.2.0/24)"]
            ALB["Application Load Balancer<br/>(TLS 1.3 Termination)"]
            NAT["NAT Gateways (Multi-AZ)"]
            Bastion["SSM Session Manager<br/>(Zero-SSH Access)"]
        end

        subgraph PrivateSubnets["Private Subnets (10.0.11.0/24, 10.0.12.0/24)"]
            APIGW["Amazon API Gateway<br/>(Custom Lambda Authorizer)"]
            
            subgraph ServerlessTier["Serverless Contact & API Tier"]
                L_Auth["Lambda: IVR Auth & Pin Verify<br/>(ARM64, Provisioned Conc.)"]
                L_Flow["Lambda: Connect Flow & ACD Router<br/>(Timeout Budget: 1.5s)"]
                L_CTI["Lambda: CTI Screen-Pop & Events"]
            end

            subgraph EventBus["Async Event & Streaming Tier"]
                EB["Amazon EventBridge"]
                SQS_CTR["SQS: CTR & Txn Queue + DLQ"]
            end

            subgraph ContainerLinuxTier["Container & Linux Bridge Tier (ECS / EC2)"]
                Adapter["ECS Fargate / Linux Bridge:<br/>Core Banking Adapter (mTLS)"]
                Recon["Go Service: recon-guard<br/>(Reconciliation & Self-Healing)"]
                SecAudit["Python Service: sec-posture-auditor<br/>(Assurance Compliance)"]
                Otel["OpenTelemetry Collector +<br/>Prometheus / Grafana / Tempo / Loki"]
            end
        end

        subgraph IsolatedSubnets["Isolated Data Subnets (10.0.21.0/24, 10.0.22.0/24)"]
            DDB[("DynamoDB Global Tables<br/>(Sessions, CTRs, Idempotency)")]
            Redis[("ElastiCache Redis<br/>(IVR State & Rate Limiter)")]
            CoreDB[("PostgreSQL RDS / Linux Node<br/>(Mock Core Banking Ledger)")]
            S3[("S3 Encrypted Buckets<br/>(Recordings, Audit Logs, KMS)")]
        end

        VPCE["VPC Interface & Gateway Endpoints<br/>(PrivateLink: KMS, Secrets, S3, DDB)"]
    end

    Caller --> WAF
    Agent --> WAF
    WAF --> APIGW
    WAF --> ALB

    APIGW --> L_Auth
    APIGW --> L_Flow
    APIGW --> L_CTI

    L_Auth <--> Redis
    L_Auth <--> DDB
    L_Flow --> EB
    L_Flow --> Adapter
    L_CTI --> EB

    EB --> SQS_CTR
    SQS_CTR --> Recon
    Recon <--> DDB
    Recon <--> CoreDB

    ALB --> Adapter
    Adapter <-->|"mTLS + Conn Pool"| CoreDB

    ServerlessTier -.-> VPCE
    ContainerLinuxTier -.-> VPCE
    VPCE -.-> S3
    ServerlessTier -.-> Otel
    ContainerLinuxTier -.-> Otel
    SecAudit -.->|"Audit IAM/SG/KMS"| VPCE
```

#### Diagram 2: Data & Reconciliation Flow
```mermaid
sequenceDiagram
    autonumber
    actor Customer as Customer (IVR/App)
    participant Connect as Connect Flow / API GW
    participant AuthLambda as Lambda: IVR Auth & Flow
    participant Redis as ElastiCache Redis
    participant DDB as DynamoDB (Contact State)
    participant Adapter as Core Banking Adapter (Linux/ECS)
    participant CoreDB as Core Banking Ledger (Postgres)
    participant SQS as EventBridge / SQS
    participant Recon as Go: recon-guard

    Customer->>Connect: Call contact centre & request emergency card freeze
    Connect->>AuthLambda: Invoke (ContactId, CorrelationId, Token)
    AuthLambda->>Redis: Check Rate Limit & Session State (< 3ms)
    Redis-->>AuthLambda: OK (Authenticated)
    AuthLambda->>DDB: Record Intent + IdempotencyKey (Status: PENDING)
    AuthLambda->>Adapter: POST /v1/cards/freeze (mTLS, IdempotencyKey)
    Adapter->>CoreDB: BEGIN TXN -> Update Card Status -> COMMIT
    
    alt Timely response (< 1.5s)
        CoreDB-->>Adapter: 200 OK (TxnId: CB-9981)
        Adapter-->>AuthLambda: 200 OK
        AuthLambda->>DDB: Update Status: COMPLETED (TxnId: CB-9981)
        AuthLambda-->>Connect: Play audio confirming card freeze succeeded
    else Core Banking slow / Timeout (> 1.5s)
        Adapter--xAuthLambda: Timeout / 504 Gateway Timeout
        AuthLambda->>DDB: Update Status: RECON_NEEDED
        AuthLambda->>SQS: Push reconciliation event (ContactId, IdempotencyKey)
        AuthLambda-->>Connect: Graceful Degradation: Issue receipt code & notify background processing
        SQS->>Recon: Consume reconciliation event
        Recon->>CoreDB: Query by IdempotencyKey
        CoreDB-->>Recon: Confirm transaction was COMMITTED (CB-9981)
        Recon->>DDB: Auto-heal state: RECONCILED_COMPLETED
    end
```

### 6.3. Software Architecture for Infrastructure (Custom SRE Tooling in Go & Python)

To meet the JD requirements for *"Software Engineering, reconciliation, integrations, abstractions"* and *"security controls posture"*, you will build $3$ purpose-built tools:

1. **`recon-guard` (Written in Go):**
   * *Function:* A continuously running worker on ECS Fargate that consumes events from SQS and executes a periodic reconciliation scan every $5$ minutes between the `ContactTransactions` table (DynamoDB) and `CoreLedger` (PostgreSQL). It automatically heals state discrepancies (idempotent state healing) and exports Prometheus metrics (`recon_discrepancies_total`, `recon_lag_seconds`).
   * *Engineering Practices:* Concurrency-bounded goroutine worker pool (semaphore), Context cancellation & Graceful Shutdown upon receiving `SIGTERM` from ECS, and Exponential Backoff with Jitter.
2. **`sec-posture-auditor` (Written in Python + Boto3):**
   * *Function:* Models the tooling of the **Assurance Chapter** at ANZ Bank. Automatically scans the AWS Account every $15$ minutes to check for: (a) IAM Roles missing a Permission Boundary, (b) Security Groups with inbound `0.0.0.0/0` open, (c) S3 Buckets or DynamoDB Tables without KMS CMK encryption enabled, and (d) CloudWatch Log Groups containing strings matching a credit card number regex (PCI-DSS leak check). Includes an `--auto-remediate` mode to automatically revoke violating rules and emit a compliance report.
   * *Engineering Practices:* SOLID principles (separating `ScannerInterface`, `RemediationEngine`, and `Reporter`), Structured JSON logging, and Unit testing with `pytest` and `moto` (mocked AWS services).
3. **`connect-load-chaos` (Written in Go):**
   * *Function:* An Amazon Connect call-traffic simulator (generating hundreds of concurrent IVR $\rightarrow$ Auth $\rightarrow$ API $\rightarrow$ CTR event sessions) combined with fault-injection capabilities (injecting latency, dropping packets, and sending duplicate idempotency keys).

*Build vs. Buy Decision Principle:* We do **not** build our own log storage, metrics backend, or secret manager (we use Prometheus, Loki, and AWS Secrets Manager), but we **do build** `recon-guard` and `sec-posture-auditor` because banking business-reconciliation logic and organization-specific security control rules are domain-specific and cannot be fully addressed by off-the-shelf tools.

---
