---
part_of: ./project_southerncross_connect_anz_sre_blueprint.md
title: Performance, Chaos & Testing
summary: k6 load/spike (450 to 2,250 RPS in 30s)/soak scenarios, bottleneck analysis, 6 chaos experiments (AWS FIS/tc), and software/infra test pyramid.
group: 3. SRE, Security & Verification
related:
- ./business-requirements.md
- ./sre-and-reliability.md
- ./linux-and-networking.md
---

## 14. PERFORMANCE ENGINEERING & LOAD TESTING

### 14.1. Performance Testing Scenarios (Using `k6` + `connect-load-chaos`)
1. **Baseline Load Test (30 minutes):** Simulates steady-state load at **450 RPS** (120 concurrent calls) to establish a baseline for p50/p95/p99 latency, Lambda duration, and resource utilization.
2. **Spike Test — RBA Rate Announcement Simulation (15 minutes):** Abruptly surges traffic from **450 RPS to 2,250 RPS (5x) within 30 seconds**, sustains peak load for 10 minutes, then ramps back down to normal. Evaluates the responsiveness of Lambda Concurrency, DynamoDB On-Demand adaptive capacity, and ECS Auto Scaling.
3. **Stress Test — Breakpoint Analysis:** Incrementally increases load by 300 RPS every 2 minutes until the system begins generating HTTP 5xx errors or exceeds the 1.5s latency threshold. Objective: identify precisely which component breaks first (Lambda concurrency, NAT Gateway SNAT ports, or PostgreSQL `max_connections`).
4. **Soak Test — Resource Leak Detection (6–12 hours):** Runs sustained steady load at 70% of peak capacity for several consecutive hours, tracking RSS Memory trends, File Descriptor counts (`lsof`), and Go Goroutines to detect memory or connection leaks.

### 14.2. Deep Bottleneck Analysis
* If `Core Banking Adapter` exhibits CPU spikes under high load: use `perf top -p <PID>` or Go `pprof` (`go tool pprof http://localhost:6060/debug/pprof/profile`) to identify the most CPU-intensive functions (e.g., repeated JSON parsing or initiating fresh TLS handshakes instead of reusing the HTTP transport pool).

---

## 15. FAILURE INJECTION & CHAOS ENGINEERING

This section elevates the project from "tool familiarity" to **battle-tested Senior SRE** level. You will execute **10 real-world failure injection scenarios** (using **AWS Fault Injection Service (FIS)**, **`tc/netem`**, **`stress-ng`**, and **Toxiproxy**):

| # | Failure Scenario | Fault Injection Method | Expected System Behavior | Detection & Troubleshooting | Remediation & Prevention |
| :- | :--- | :--- | :--- | :--- | :--- |
| **1** | **Lambda Throttling & Cold Start Storm** | Lower `IVR-Auth` Reserved Concurrency to 5 while driving 300 RPS load. | API Gateway returns `429/503`; IVR transitions to a fallback wait announcement without dropping calls. | CloudWatch metric `Throttles > 0`; Alertmanager fires burn-rate alert. | Increase Reserved Concurrency + enable Provisioned Concurrency; add client-side backoff with jitter. |
| **2** | **DynamoDB Hot Partition & Throttling** | Drive 1,500 write/s against a single `PartitionKey` (e.g., a system-wide incident causing all calls to write to one shared record). | DynamoDB throws `ProvisionedThroughputExceededException`; `recon-guard` routes events to the SQS DLQ. | CloudWatch `WriteThrottleEvents`; Tempo trace shows the DynamoDB span taking > 1.2s. | Redesign the Partition Key using **Write Sharding** (`CUSTOMER#ID#0..9`) to distribute write load evenly. |
| **3** | **Core Banking High Latency (5s Delay)** | Use `Toxiproxy` or `tc netem delay 5000ms` in front of the PostgreSQL Core Ledger port. | Circuit Breaker in the Adapter opens after 5 consecutive failures; IVR switches to Graceful Degradation (< 1.5s). | Grafana displays `circuit_breaker_state == OPEN` and a spike in SQS `ApproximateNumberOfMessagesVisible`. | Enforce strict timeouts (1.2s) and ensure `recon-guard` drains the backlog automatically once Core recovers. |
| **4** | **Linux File Descriptor Exhaustion** | Cap `LimitNOFILE=128` on the Linux Adapter service and open 300 concurrent connections. | Adapter rejects new connections (`EMFILE`); ALB marks the node `Unhealthy` and routes traffic to nodes in another AZ. | ALB `UnHealthyHostCount` increases; connect via SSH/SSM to run `lsof -p <PID>` and `journalctl -u adapter`. | Increase `LimitNOFILE=65535` in the systemd unit and cap `MaxIdleConnsPerHost` in code. |
| **5** | **CPU Saturation on Linux Bridge** | Run `stress-ng --cpu 4 --timeout 300s` on the EC2 node hosting the Adapter. | API latency spikes without crashing; ECS/ASG automatically scales out new instances/tasks. | `top`, `vmstat 1` (`r` column > vCPU count, `us` ~100%), Prometheus `node_cpu_seconds_total`. | Isolate heavy workloads onto dedicated nodes; optimize serialization logic and trigger Auto Scaling earlier at 60% CPU. |
| **6** | **Network Packet Loss & Jitter (CTI/Voice)** | Run `tc qdisc add dev eth0 root netem loss 8% delay 120ms 40ms`. | TCP packets drop and retransmit; CTI screen latency increases, but active sessions do not disconnect. | `ss -ti` (elevated `retrans` count), `tcpdump` capturing TCP Dup ACK / Retransmission packets. | Tune TCP congestion control (`bbr`) and implement idempotent retries for CTI WebSocket events. |
| **7** | **DNS Resolution Failure (VPC PrivateLink)** | Block UDP/TCP port 53 in the ECS Task Security Group via a Terraform drift test. | Lambda/ECS fails to resolve `dynamodb.ap-southeast-2.amazonaws.com` and logs `Temporary failure in name resolution`. | Logs report DNS lookup errors; `dig` checks and VPC Flow Logs show port 53 packets marked `REJECT`. | Restore Security Group egress rules allowing port 53 to the VPC DNS Resolver (`10.0.0.2`); `sec-posture-auditor` blocks unauthorized SG changes. |
| **8** | **Expired mTLS Certificate** | Replace the mTLS certificate on Core Banking Adapter with a certificate valid for `1 minute`. | All downstream Core Banking transactions fail immediately with `x509: certificate has expired`. | SEV1 alert triggers; `openssl s_client` confirms certificate expiry; Grafana shows 100% TLS handshake errors. | Automate certificate rotation via AWS ACM Private CA / Secrets Manager and add expiry alerts 30 days prior to expiration. |
| **9** | **Bad Canary Deployment (Logic Bug)** | Deploy a new Lambda version intentionally returning HTTP `500` for 15% of PIN authentication requests. | CodeDeploy detects the `CanaryErrorRateHigh` CloudWatch Alarm within 2 minutes and automatically rolls back to the previous version. | CI/CD pipeline reports `RolledBack`; ServiceNow automatically creates an incident ticket. | Add unit/integration tests for the PIN auth branch and retain the 10% Canary traffic-shifting policy. |
| **10** | **Availability Zone Isolation (AZ Failure)** | Use AWS FIS to sever connectivity for all subnets in `ap-southeast-2a`. | API Gateway, Lambda, ALB, and DynamoDB automatically route all traffic to `2b` and `2c` within < 30 seconds. | CloudWatch records traffic dropping in `2a` with proportional increases in `2b/2c`; total Error Rate remains < 0.05%. | Maintain at least 2–3 AZs for all resources and provision 35% headroom capacity so 2 AZs can absorb a 3-AZ load. |

---

## 16. TESTING STRATEGY

### 16.1. Comprehensive Testing Strategy (Software + Infrastructure)
1. **Unit Testing (`pytest` & `go test`):**
   * Tests `recon-guard` logic (idempotency deduplication, transaction discrepancy calculation), `sec-posture-auditor` (mocking AWS APIs with `moto`), and Lambda handlers.
   * *Coverage Targets:* **≥ 85%** for core business/reconciliation logic and **≥ 80%** for SRE tools.
2. **Infrastructure Static & Policy Testing:**
   * `terraform validate`, `tflint`, `Checkov`, and `tfsec` inspect all IaC code before apply.
3. **Infrastructure Integration Testing (`Terratest` in Go):**
   * Go tests automatically run `terraform apply` on an isolated module (e.g., `serverless-contact-api`) in the `dev` environment, send HTTP requests to verify real API Gateway + Lambda + DynamoDB behavior, and automatically run `terraform destroy`.
4. **Server / AMI Configuration Testing (`Goss`):**
   * After Packer builds a Golden AMI, run `goss validate` to verify that port 22 is closed, `sshd_config` meets hardening standards, the `otel-collector` service is running, and `LimitNOFILE` is set to `65535`.
5. **End-to-End, Smoke, Resilience & DR Testing:**
   * Run automated Smoke Tests after every Canary deployment; run weekly Chaos GameDays and monthly DR Failover Drills.

### 16.2. Limitations of Test Coverage Metrics (Principal Engineer Perspective)
Achieving 90% Unit Test Coverage does **not** guarantee production stability. Unit tests only prove function logic works under assumed inputs, while remaining **completely blind** to distributed failure modes such as real AWS IAM permission limits, Linux ephemeral socket exhaustion, Amazon Connect's 8-second timeout, or deadlocks under high concurrency. Therefore, Unit Tests must always be paired with **Integration Tests (Terratest)**, **Load Tests (k6)**, and **Chaos Engineering**.

---
