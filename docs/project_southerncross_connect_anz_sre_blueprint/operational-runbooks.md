---
part_of: ./project_southerncross_connect_anz_sre_blueprint.md
title: Operational Runbooks
summary: Detailed SEV1/SEV2 runbooks RB-001 (IVR API latency & Lambda throttling) and RB-002 (Linux Adapter CPU & FD exhaustion), plus references to RB-003..RB-005.
group: 3. SRE, Security & Verification
related:
- ./sre-and-reliability.md
- ./linux-and-networking.md
- ./repo-structure-and-docs.md
---

## 19. DEVOPS / SRE OPERATIONAL RUNBOOKS

Below are the 2 primary reference Runbooks (a total of 5 Runbooks are stored in the repository's `runbooks/` directory):

### Runbook 01: `RB-001` — High IVR API Latency & Lambda Concurrency Throttling (`SEV1`)
* **Symptoms:**
  * The `IVRAuthSLOBurnRateCritical` alert fires.
  * p99 latency on `POST /v1/ivr/authenticate` exceeds 1,500ms (approaching Amazon Connect's 8,000ms cutoff threshold).
  * Metric `AWS/Lambda -> Throttles` > 0 and `ConcurrentExecutions` hits the `ReservedConcurrentExecutions` ceiling.
* **Impact:** Callers experience authentication delays or are routed to manual agent queues, increasing Average Handle Time (AHT).
* **Layered Investigation Mindset:**
  1. *Edge Layer (API Gateway):* Check whether latency lies in `IntegrationLatency` (backend Lambda) or overall `Latency` (network/WAF throttling).
  2. *Compute Layer (Lambda):* Distinguish between **Throttling** (concurrency exhausted → increase quota/concurrency) and **High Duration** (slow code execution → inspect traces to isolate bottlenecks in Redis, DynamoDB, or Core Banking).
  3. *Downstream Layer (Redis / DynamoDB / Core Banking):* Inspect DynamoDB `ThrottledRequests` or the Core Banking Adapter's socket queue.
* **Commands & Inspection:**
  ```bash
  # 1. Check current concurrency configuration and throttle counts over the past 15 minutes
  aws lambda get-function-concurrency --function-name sc-prod-ivr-auth
  aws cloudwatch get-metric-statistics --namespace AWS/Lambda --metric-name Throttles \
    --dimensions Name=FunctionName,Value=sc-prod-ivr-auth \
    --start-time $(date -u -d '15 minutes ago' +%Y-%m-%dT%H:%M:%SZ) \
    --end-time $(date -u +%Y-%m-%dT%H:%M:%SZ) --period 60 --statistics Sum

  # 2. Quickly query error logs and slowest execution durations in CloudWatch Logs
  aws logs filter-log-events --log-group-name /aws/lambda/sc-prod-ivr-auth \
    --filter-pattern '{ $.latency_ms > 1000 }' --limit 20
  ```
* **Mitigation (Immediate — < 3 minutes):**
  * If caused by `Throttles`: Urgently increase `ReservedConcurrentExecutions` from `500` to `1000` (or temporarily remove the limit to draw from the shared account concurrency pool).
  * If caused by a slow recent deployment: Trigger an immediate rollback (`aws deploy stop-deployment --deployment-id <ID> --auto-rollback-enabled`).
* **Recovery & Prevention:** Verify p99 latency drops below 180ms for 10 consecutive minutes; update the `reserved_concurrency` variable in Terraform to prevent drift; add the 5x Spike load test to the CI/CD pipeline.

### Runbook 02: `RB-002` — Core Banking Linux Adapter High CPU & Socket/FD Exhaustion (`SEV2`)
* **Symptoms:** `AdapterHighCPU` alert (> 85% for 5 minutes) or logs reporting `dial tcp: socket: too many open files` / `connection reset by peer`.
* **Impact:** Self-service transactions (card freeze, balance lookup) fail; `recon-guard` records a surge in transactions queued for pending reconciliation.
* **Layered Investigation Mindset:**
  1. *OS Resource Layer:* Check CPU load average, memory swap, and open file descriptor count for the process.
  2. *Network / Socket Layer:* Check TCP connection counts per state (`ESTABLISHED`, `SYN_RECV`, `TIME_WAIT`, `CLOSE_WAIT` — note that high `CLOSE_WAIT` proves our application is failing to close sockets after the remote peer has closed!).
  3. *Application Runtime Layer:* Capture a CPU profile (`pprof`) or syscall trace (`strace`) to identify which threads are consuming CPU.
* **Commands & Inspection:**
  ```bash
  # Connect to the Linux Bridge via AWS SSM (Zero-SSH)
  aws ssm start-session --target <INSTANCE_ID>

  # Check overall OS health and process limits
  uptime && vmstat 1 5
  PID=$(pgrep -f core-banking-adapter)
  cat /proc/$PID/limits | grep "Max open files"
  ls -1 /proc/$PID/fd | wc -l

  # Analyze TCP socket states
  ss -s
  ss -tanp | grep $PID | awk '{print $1}' | sort | uniq -c

  # Capture CPU profile for 15 seconds (if pprof is enabled) or inspect top syscalls
  sudo strace -c -f -p $PID -e trace=network,file sleep 10
  ```
* **Mitigation:** Scale out additional ECS Tasks / EC2 instances via the Auto Scaling Group; if connections are stuck in `CLOSE_WAIT` due to a memory/socket leak, perform a rolling restart of tasks one at a time (`aws ecs update-service --force-new-deployment`).
* **Prevention:** Hardcode `MaxIdleConns`, `MaxConnsPerHost`, and `IdleConnTimeout` limits in the HTTP/DB client pool; set `LimitNOFILE=65535` in systemd.

*(Runbooks `RB-003: DynamoDB Throttling & Reconciliation Lag`, `RB-004: Expired mTLS Certificate / Auth Failure`, and `RB-005: Canary Rollback Failure & Region Failover` are fully documented to the same standard in the repository).*

---
