---
part_of: ./project_southerncross_connect_anz_sre_blueprint.md
title: Monitoring & Observability
summary: Unified CloudWatch + OpenTelemetry + Grafana/Loki/Tempo stack, multi-window burn-rate alerting, and 3 operational dashboards.
group: 3. SRE, Security & Verification
related:
- ./sre-and-reliability.md
- ./operational-runbooks.md
---

## 12. MONITORING & OBSERVABILITY

### 12.1. Unified Architecture (CloudWatch + OpenTelemetry + Grafana Stack)
To align 100% with **CloudWatch** in the ANZ job description while achieving Big Tech-grade observability depth (+40% complexity), the system collects telemetry across the Three Pillars:

1. **Metrics:**
   * *CloudWatch:* Collects native metrics from Lambda (`Errors`, `Throttles`, `Duration`, `ConcurrentExecutions`), DynamoDB (`ConsumedReadCapacityUnits`, `ThrottledRequests`, `SuccessfulRequestLatency`), and API Gateway (`5XXError`, `Latency`).
   * *Prometheus:* Scrapes metrics from Linux `node_exporter`, `cadvisor`, `postgres_exporter`, and custom metrics from `recon-guard` (`/metrics`).
2. **Logging (Centralized & Secure):**
   * All Lambda functions and ECS services emit structured JSON logs, mandating `contact_id`, `correlation_id`, `trace_id`, `service`, and `env`.
   * *PII Sanitizer Middleware:* Automatically masks 16-digit card numbers and PINs (`"pin": "****"`) immediately before writing logs.
   * Centralized into **CloudWatch Logs** and forwarded to **Grafana Loki** via Grafana Alloy for fast querying with LogQL.
3. **Distributed Tracing:**
   * Uses the **OpenTelemetry SDK** to propagate the W3C `traceparent` header from call arrival at IVR → API Gateway → Lambda → SQS message attributes → ECS Adapter → PostgreSQL query. Visualized in **Grafana Tempo** to pinpoint exact millisecond-level bottlenecks at every step.

### 12.2. Alerting Strategy to Prevent Alert Fatigue
* **Avoid alerting on naive static thresholds alone (e.g., CPU > 80% during a 3:00 AM batch run).**
* Apply **Multi-Window, Multi-Burn-Rate Alerts** per the Google SRE Workbook:
  * *Page Alert (24x7 On-Call Paging):* Consumes **2% of the Error Budget in 1 hour** AND **maintains that burn rate over the most recent 5 minutes** (proving an active, real incident rather than transient noise).
  * *Ticket Alert (Creates JIRA/ServiceNow Ticket):* Consumes **5% of the Error Budget in 6 hours** (flagging gradual, creeping performance degradation).

### 12.3. Design of 3 Strategic Dashboards
1. **Dashboard 1 — SRE Golden Signals & SLO Command Center:** Displays real-time Availability rate, remaining Error Budget (%), burn-rate charts, p50/p95/p99 latency, and 4xx/5xx error rates per endpoint.
2. **Dashboard 2 — Contact Centre & Reconciliation Business Health (QlikSense KPI Mirror):** Displays concurrent calls per IVR branch, authentication success rate, reconciliation lag (`recon_lag_seconds`), and the number of automatically reconciled transactions.
3. **Dashboard 3 — Deep Infrastructure, Linux & Database:** Lambda concurrent executions & cold starts, DynamoDB RCU/WCU & throttling, ECS CPU/Memory, Linux TCP socket states (`ESTABLISHED`, `TIME_WAIT`), and PostgreSQL connection pool usage.

---
