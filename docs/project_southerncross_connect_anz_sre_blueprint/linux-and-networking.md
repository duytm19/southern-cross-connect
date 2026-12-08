---
part_of: ./project_southerncross_connect_anz_sre_blueprint.md
title: Linux & Networking Labs
summary: Hands-on EC2 Linux bridge troubleshooting labs covering file descriptors, TIME_WAIT/ephemeral ports, OOM, DNS, TLS/mTLS, and MTU.
group: 2. Architecture & Platform Engineering
related:
- ./operational-runbooks.md
- ./interview-preparation.md
---

## 7. LINUX & NETWORKING (HANDS-ON LABS & TROUBLESHOOTING)

Although many ANZ components run Serverless, the **Core Banking Adapter**, **Observability Stack**, and **NAT/Proxy Gateways** all run on **Linux**. When connectivity incidents occur between Cloud workloads and on-premises Core Banking (Hybrid connectivity), an SRE must be able to trace faults from the Application layer all the way down to the Linux Kernel and network packets.

### 7.1. Linux Internals & Performance Tuning Labs (On EC2 Linux Bridge)
1. **File Descriptors & Socket Exhaustion:**
   * Lower the `ulimit -n` limit of the `core-banking-adapter` service to $256$ in its `systemd` unit configuration (`LimitNOFILE=256`), then drive a $500\text{ RPS}$ load test.
   * *Lab Execution:* Observe the `accept4: too many open files` error, use `lsof -p <PID> | wc -l`, `cat /proc/<PID>/limits`, and `ss -s` to diagnose, then tune `fs.file-max` and `LimitNOFILE=65535`.
2. **TCP Connection Pooling & Ephemeral Port Exhaustion (`TIME_WAIT`):**
   * Configure the HTTP client in the Adapter to disable `Keep-Alive` when calling downstream PostgreSQL/Mock Core Banking.
   * *Lab Execution:* Run `ss -tan state time-wait | wc -l` to observe tens of thousands of sockets stuck in the `TIME_WAIT` state, exhausting the `net.ipv4.ip_local_port_range` ephemeral port pool. Resolve via Connection Pooling + tuning `net.ipv4.tcp_tw_reuse=1`.
3. **Memory Management & OOM Killer Investigation:**
   * Enable the memory leak flag on the Adapter and monitor using `vmstat 1`, `free -m`, and `sar -r`. Once the process is terminated by the Linux OOM Killer, trace the event via `dmesg -T | grep -i oom` and `journalctl -u core-banking-adapter`.
4. **System Call & Disk I/O Bottleneck:**
   * Enable synchronous audit log flushing (`fsync` on every request) on a small EBS volume, use `iostat -xz 1` to detect `%util = 100%` and `await > 80ms`, and run `strace -c -p <PID>` to prove the process spends $85\%$ of its time blocked on `fsync()` and `write()` syscalls.

### 7.2. Multi-Layer Networking & Troubleshooting Labs
1. **TLS 1.3 & mTLS Handshake Debugging:**
   * Intentionally misconfigure the CA certificate or use an expired client certificate on the Core Banking Adapter. Use `openssl s_client -connect core-ledger.internal:8443 -cert client.crt -key client.key -tls1_3` and `tcpdump -i eth0 port 8443 -w tls_fail.pcap` to inspect the TLS Alert codes (`bad_certificate` / `certificate_expired`).
2. **DNS Resolution & VPC PrivateLink Routing:**
   * Simulate DNS cache poisoning or a misconfigured Route 53 Private Hosted Zone causing Lambda to resolve DynamoDB's Public Endpoint instead of the VPC Gateway Endpoint (causing timeouts because the Private Subnet lacks a direct Internet route, or inflating NAT Gateway charges). Use `dig`, `resolvectl status`, and inspect VPC Flow Logs (`REJECT` vs `ACCEPT`).
3. **Network Jitter & Packet Loss on CTI/Voice Signaling Channels:**
   * Run `tc qdisc add dev eth0 root netem delay 180ms 50ms loss 3%` to simulate degraded network links between the contact centre and Core Banking, and observe TCP Retransmissions via `ss -ti` and `netstat -s`.

---
