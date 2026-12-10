# SouthernCross Connect — Architecture Diagrams

This document provides the end-to-end Mermaid architecture diagrams for **SouthernCross Connect**, synthesized from the [Architecture Spine](../../_bmad-output/initiative-southerncross-connect/arch-spine-southerncross-connect/arch-spine-southerncross-connect.md) and the [ANZ SRE Blueprint](../project_southerncross_connect_anz_sre_blueprint/system-architecture.md).

The standalone Mermaid source for the full-system diagram is also available at [system-architecture.mmd](./system-architecture.mmd).

## 1. Full-Project System, Security, Observability, DR & CI/CD Architecture

```mermaid
flowchart TB
    subgraph External["External Edge & Verification"]
        Caller["Customer Voice / Mobile App\n(Amazon Connect Simulator)"]
        Agent["Contact Centre Agent\n(CTI WebSocket Client)"]
        ChaosLoad["Verification & Chaos\nk6 (450 / 2,250 RPS), connect-load-chaos (Go)\nAWS FIS & linux-netem"]
        R53["Route 53 + AWS WAF\nTLS 1.3, DNS Failover, Rate Rules"]
    end

    subgraph Delivery["CI/CD, IaC & Release Governance"]
        GitHub["GitHub Actions (AWS OIDC Federation)\nRuff, GoVet, TFLint, Checkov, Trivy, Gitleaks\nPytest, Go Test (-race), Terratest"]
        Gate["Governance Gate\nServiceNow CR Check & 6h Drift Audit"]
        IaC["Dual IaC & Image Pipeline\nTerraform (~90%) + CloudFormation/SAM (~10%)\nPacker + Ansible CIS Golden AMI + ECR"]
        Deploy["Progressive CD\nCodeDeploy Lambda Canary10Percent5Minutes\nECS Blue-Green (< 60s Auto-Rollback)"]
    end

    subgraph PrimaryRegion["AWS ap-southeast-2 (Sydney) — 3-AZ VPC (10.0.0.0/16)"]
        subgraph PublicSubnets["Public Subnets (10.0.1.0/24, 10.0.2.0/24)"]
            ALB["Application Load Balancer\nTLS 1.3 Termination & Blue-Green TGs"]
            NAT["NAT Gateways\n(1 Lab / 3 Prod-Chaos)"]
            SSM["AWS SSM Session Manager\n(Zero-SSH Admin Access)"]
        end

        subgraph PrivateSubnets["Private Subnets (10.0.11.0/24, 10.0.12.0/24)"]
            APIGW["Amazon API Gateway\nIAM SigV4 / Custom JWT Authorizer"]

            subgraph ServerlessTier["Serverless Contact Tier (Lambda Python 3.12 ARM64)"]
                L_Auth["ivr-auth-lambda\nProv. Conc. 100 / Reserved 500"]
                L_Router["connect-router-lambda\n1.5s Budget / 8s Connect Limit"]
                L_CTI["cti-events-lambda\nCTI Screen-Pop & Events"]
            end

            subgraph AsyncTier["Async Event & Healing Bus"]
                EB["Amazon EventBridge\nHMAC-SHA256 Signed CTRs"]
                SQS["SQS Queues + DLQ\nSync Fallback & CTR Stream"]
            end

            subgraph ECSFargate["ECS Fargate Tier (ARM64, Non-Root UID 10001)"]
                Adapter["core-banking-adapter (FastAPI)\nmTLS + Conn Pool + Circuit Breaker (50%/10s -> 30s)"]
                Recon["recon-guard (Go)\nIdempotent Worker Pool (5m Sweep)"]
            end

            subgraph LinuxBridge["EC2 t4g.small Linux Bridge & Assurance"]
                BridgeRedis["Lab Redis 7 Container\n(< 3ms Rate Limit & Session State)"]
                ObsStack["Observability Stack\nOTel Collector (PII Masking)\nPrometheus + Grafana + Loki + Tempo"]
                SecAudit["sec-posture-auditor (Python)\n15m IAM/SG/KMS/PCI Scan & Auto-Remediate"]
            end
        end

        subgraph IsolatedSubnets["Isolated Data Subnets (10.0.21.0/24, 10.0.22.0/24)"]
            DDB[("DynamoDB Global Table\nContact Session & Idempotency (24h TTL)")]
            ElastiCache[("ElastiCache Redis (Prod)\nIVR State & Token Bucket")]
            CoreDB[("PostgreSQL RDS (CoreLedger)\nmTLS + postgres_exporter")]
            S3[("S3 Encrypted Buckets\nRecordings, Audit Logs, TF State")]
        end

        subgraph SecurityObsPlane["Zero-Trust Seams & AWS Native Telemetry"]
            VPCE["VPC Endpoints (Gateway & Interface)\nS3, DynamoDB, KMS, Secrets Manager"]
            IAM_KMS["IAM assurance_boundary + KMS CMK\nSecrets Manager CA (30d Rotation)"]
            CW["CloudWatch Logs & Metric Streams\nMulti-Window Burn-Rate & Canary Alarms"]
        end
    end

    subgraph DRRegion["AWS ap-southeast-4 (Melbourne) — Warm Standby DR"]
        DDB_DR[("DynamoDB Global Table Replica\n(< 1s Replication Lag)")]
        CoreDB_DR[("PostgreSQL Read Replica\nPromotable to Primary")]
        S3_DR[("S3 CRR Replica\nRecordings & Audit Logs")]
        StandbyDR["Terraform DR Standby\nRTO < 10m / RPO < 1m"]
    end

    %% Edge & Ingress
    Caller --> R53
    Agent --> R53
    ChaosLoad -->|"Load & Fault Injection"| R53
    R53 -->|"Primary HTTPS"| APIGW
    R53 -->|"TLS 1.3"| ALB
    R53 -.->|"DNS Failover"| StandbyDR

    %% Serverless Flow
    APIGW --> L_Auth
    APIGW --> L_Router
    APIGW --> L_CTI
    L_Auth <-->|"Lab Rate Limit (< 3ms)"| BridgeRedis
    L_Auth <-->|"Prod Rate Limit"| ElastiCache
    L_Auth <-->|"ConditionalWrite"| VPCE
    L_Router <-->|"Idempotency State"| VPCE

    %% Sync Core Banking & Async Fallback
    L_Router -->|"mTLS (< 1.5s)"| ALB
    ALB -->|"IP Target Group"| Adapter
    Adapter <-->|"mTLS + Conn Pool"| CoreDB
    L_Router -->|"Timeout / 503 Fallback"| SQS
    L_Router -->|"Normal CTR"| EB
    L_CTI -->|"CTI Events"| EB
    EB --> SQS

    %% Reconciliation Flow
    SQS -->|"Consume Fallback / CTR"| Recon
    Recon <-->|"Reconcile (< 60s)"| DDB
    Recon <-->|"Idempotent Query"| CoreDB

    %% VPC Endpoints, Security & Admin
    VPCE <--> DDB
    VPCE <--> S3
    VPCE <--> IAM_KMS
    Adapter -.->|"Load mTLS/DB Secrets"| VPCE
    SecAudit -.->|"PrivateLink Audit (15m)"| VPCE
    SSM -.->|"Zero-SSH Admin"| BridgeRedis

    %% Observability & Burn-Rate Alarms
    L_Auth -.->|"OTel traceparent + PII Scrub"| ObsStack
    L_Router -.->|"OTel traceparent + PII Scrub"| ObsStack
    Adapter -.->|"OTel Sidecar + /metrics"| ObsStack
    Recon -.->|"recon_lag / discrepancies"| ObsStack
    CoreDB -.->|"postgres_exporter"| ObsStack
    L_Router -.->|"Lambda Metrics & Logs"| CW
    CW -.->|"Metric Streams"| ObsStack

    %% Warm Standby DR Replication
    DDB -.->|"Global Table (< 1s)"| DDB_DR
    CoreDB -.->|"Async Read Replica"| CoreDB_DR
    S3 -.->|"S3 CRR"| S3_DR

    %% CI/CD & IaC Delivery
    GitHub --> Gate
    GitHub --> IaC
    Gate --> Deploy
    IaC -.->|"Terraform / CFN Apply"| VPCE
    IaC -.->|"DR Standby Module"| StandbyDR
    Deploy -->|"Lambda Canary"| L_Auth
    Deploy -->|"Lambda Canary"| L_Router
    Deploy -->|"ECS Blue-Green"| Adapter
    CW -.->|"SLI Breach -> Rollback < 60s"| Deploy
```

## 2. Synchronous IVR Execution & Asynchronous Reconciliation Flow

```mermaid
sequenceDiagram
    autonumber
    actor Customer as Customer (IVR / App)
    participant Edge as Route 53 + WAF + API GW
    participant Auth as ivr-auth-lambda
    participant Redis as Redis (Rate Limit / Session)
    participant Router as connect-router-lambda
    participant DDB as DynamoDB (Global Table)
    participant Adapter as core-banking-adapter (ECS)
    participant CoreDB as PostgreSQL CoreLedger
    participant SQS as SQS + DLQ
    participant Recon as recon-guard (Go ECS)

    Customer->>Edge: Call IVR & request card freeze (ContactId, CorrelationId)
    Edge->>Auth: Authenticate caller (IAM SigV4 / Custom JWT)
    Auth->>Redis: Token Bucket check & session lookup (< 3ms)
    Redis-->>Auth: Allowed + Session OK
    Edge->>Router: Route card freeze request (X-Correlation-ID, traceparent)
    Router->>DDB: ConditionalWrite IdempotencyKey (Status: PENDING)
    Router->>Adapter: POST /v1/cards/freeze (mTLS, Idempotency-Key, <= 1.5s)
    Adapter->>CoreDB: BEGIN TXN -> Update card status -> COMMIT (mTLS)

    alt Timely Response (< 1.5s)
        CoreDB-->>Adapter: 200 OK (TxnId)
        Adapter-->>Router: 200 OK
        Router->>DDB: Update Status: COMPLETED
        Router-->>Customer: Confirm card freeze completed
    else Timeout (> 1.5s) or Circuit Breaker OPEN (HTTP 503)
        Adapter--xRouter: Timeout / 503 Service Unavailable
        Router->>DDB: Update Status: RECON_NEEDED
        Router->>SQS: Push direct fallback event (HMAC-SHA256 signed)
        Router-->>Customer: Graceful degradation receipt code
        SQS->>Recon: Consume reconciliation event
        Recon->>CoreDB: Idempotent query by IdempotencyKey
        CoreDB-->>Recon: Ledger state verified
        Recon->>DDB: Heal state to RECONCILED_COMPLETED (< 60s)
    end
```

## 3. Progressive CI/CD, Release Governance & Canary Rollback

```mermaid
flowchart LR
    Commit["Git Push / PR"] --> CI_Lint["1. Lint & Static Analysis\n(Ruff, GoVet, TFLint)"]
    CI_Lint --> CI_Sec["2. Security & IaC Scan\n(Checkov, Trivy, Gitleaks)"]
    CI_Sec --> CI_Test["3. Unit & Integration Tests\n(Pytest, Go Test -race, Terratest)"]
    CI_Test --> CI_Build["4. Build & Push\n(ECR Image + SBOM, SHA Tag)"]
    CI_Build --> Gate{"5. Release Governance\n(OIDC + ServiceNow CR?)"}
    Gate -->|"Approved"| Staging["6. Deploy Staging\n(Smoke + k6 Load Check)"]
    Staging --> Canary["7. Prod Progressive Rollout\n(Lambda Canary / ECS Blue-Green)"]
    Canary --> Verify{"8. Post-Deploy SLI Check\n(Burn-Rate & 5XX Alarms)"}
    Verify -->|"SLI Breach"| Rollback["Auto-Rollback (< 60s)\n& Trigger SEV2 Incident"]
    Verify -->|"Healthy"| Done["Release Complete\n& Drift Audit (6h)"]
```
