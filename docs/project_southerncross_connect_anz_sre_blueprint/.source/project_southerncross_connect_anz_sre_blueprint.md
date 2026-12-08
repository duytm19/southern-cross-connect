# BẢN THIẾT KẾ MOCK PROJECT CHUẨN PRODUCTION: PROJECT "SOUTHERNCROSS CONNECT"

**Vị trí mục tiêu:** Site Reliability Engineering (SRE - 24x7 On-Call) — Đối tác chiến lược ANZ Bank (Big 4 Bank tại Úc)  
**Độ phức tạp thiết kế:** +40% so với yêu cầu JD (Enterprise Banking Production-Grade)  
**Mục đích tài liệu:** Kiến trúc tổng thể, đặc tả kỹ thuật, lộ trình thực thi 7 Milestones và bộ tiêu chí đánh giá chuẩn Hiring Manager.

---

## 1. BỐI CẢNH VÀ MỤC TIÊU

### 1.1. Nhận định thực tế từ góc nhìn Hiring Manager & Principal SRE
Job Description (JD) này không phải là một vị trí DevOps vận hành ứng dụng web thông thường. Khi phân tích toàn diện nội dung JD — kết hợp giữa tiêu đề **SRE 24x7 On-Call**, phần mô tả **Assurance Chapter / Cloud Security Controls**, và phần yêu cầu kỹ thuật **AWS Connect, Lambda, DynamoDB, Reconciliation, AuthN/AuthZ, Terraform/CloudFormation, GitHub Actions/Codefresh, ServiceNow/JIRA** — bức tranh thực tế tại ANZ Bank hiện ra rất rõ ràng:

ANZ Bank đang trong quá trình hiện đại hóa hạ tầng **Contact Centre & Omnichannel Banking Platform** — chuyển dịch từ hệ thống tổng đài viễn thông truyền thống (Legacy IVR/ACD/CTI) sang kiến trúc **Cloud-Native Event-Driven trên AWS (Amazon Connect + Serverless + API Microservices)** phục vụ hàng triệu khách hàng giao dịch tài chính mỗi ngày, dưới sự giám sát bảo mật nghiêm ngặt của cơ quan quản lý ngân hàng Úc (APRA CPS 234, PCI-DSS).

### 1.2. Mục tiêu của Mock Project
Thay vì xây dựng một cụm Kubernetes rời rạc không liên quan đến JD, chúng ta sẽ xây dựng **Project SouthernCross Connect** — một nền tảng **Cloud-Native Banking Contact Centre, API Gateway & Automated Financial/Call-State Reconciliation Platform** trên AWS, được nâng cấp độ khó thêm **+40%** so với JD thông qua:

1. **Kiến trúc lai thực tế (Hybrid Serverless + Containerized Linux Bridge):** Kết hợp AWS Serverless (`Amazon Connect` simulation, `API Gateway`, `Lambda`, `DynamoDB`, `EventBridge`, `SQS`) với cụm `ECS Fargate` & `EC2 Linux` đóng vai trò **Core Banking Adapter & SIP/CTI Telemetry Bridge** — giúp bạn làm chủ cả kiến trúc Serverless của JD lẫn tầng Linux OS Internals, TCP/IP/TLS Networking, và Container orchestration.
2. **Tự phát triển SRE & Security Tooling bằng Go và Python:** Xây dựng công cụ đối soát dữ liệu tự động (*Reconciliation Engine*) và công cụ kiểm soát tuân thủ bảo mật (*Assurance Posture Auditor*) giải quyết đúng bài toán *"reconciliation, integrations, abstractions, authorizations, authentication"* và *"security controls posture"* trong JD.
3. **Vận hành SRE 24x7 thực thụ:** Áp dụng Multi-window Burn-rate SLO Alerts, Canary Deployment tự động rollback, Chaos Engineering (tiêm lỗi mạng, lỗi database, hết file descriptors, quá tải CPU), và bộ Runbook xử lý sự cố chuẩn Enterprise tích hợp quy trình ServiceNow/JIRA.

---

## 2. PHÂN TÍCH JOB DESCRIPTION (JD ANALYSIS)

### 2.1. Phân loại yêu cầu theo 10 nhóm năng lực

| Nhóm năng lực | Chi tiết trích xuất từ JD & Ý nghĩa ngầm định |
| :--- | :--- |
| **1. Core Technical Skills** | Kinh nghiệm $\ge 5$ năm SRE; tư duy thiết kế API-based applications, event-driven architecture, distributed systems, và xử lý đồng bộ/đối soát dữ liệu (reconciliation). |
| **2. Infrastructure & Cloud Skills** | **AWS** làm nền tảng cốt lõi: **Amazon Connect**, **Lambda**, **DynamoDB**, **S3**, **CloudWatch**, **IAM**. Hiểu sâu kiến trúc Serverless, giới hạn concurrency, và Multi-AZ. |
| **3. DevOps & Automation** | **Terraform** và **CloudFormation** (IaC); **GitHub Actions** và **Codefresh** (CI/CD); tự động hóa quy trình triển khai, giảm thiểu thao tác thủ công (toil reduction). |
| **4. SRE & Reliability Engineering** | Trực **24x7 On-Call**, Incident Management, xác định & vận hành **SLIs, SLOs, SLAs**, Error Budgets, tư duy Ownership và chủ động phòng ngừa sự cố. |
| **5. Networking & Linux** | Nền tảng mạng cho hệ thống Contact Centre & API: HTTP/HTTPS, TLS/mTLS, DNS, WebRTC/SIP signaling, TCP connection pooling, VPC routing/PrivateLink, và Linux troubleshooting cho các service adapter. |
| **6. Monitoring & Observability** | **CloudWatch** (Metrics, Logs, Alarms) kết hợp hệ sinh thái Observability hiện đại (Distributed Tracing, Correlation ID xuyên suốt cuộc gọi $\rightarrow$ IVR $\rightarrow$ API $\rightarrow$ Core Banking). |
| **7. Security & Compliance** | *(Rất quan trọng — nằm ở đoạn Assurance Chapter)*: Quản lý và cải thiện **Security Controls Posture**, IAM Least Privilege, AuthN/AuthZ (OAuth2/JWT/mTLS), Secure Coding Practices, bảo vệ dữ liệu tài chính/PII. |
| **8. Software Engineering & Scripting** | Đam mê **Software Engineering**, xây dựng các lớp *abstractions, integrations, reconciliation* bằng Python/Go/TypeScript; viết code sạch, có unit test và xử lý lỗi chặt chẽ. |
| **9. Production Operations** | Quy trình vận hành doanh nghiệp lớn: **JIRA**, **ServiceNow** (Change Request, Incident Ticket, CMDB), **QlikSense** (báo cáo KPI/SLA cho quản lý), giải quyết sự cố theo quy trình chuẩn. |
| **10. Communication & Collaboration** | Làm việc trong môi trường Agile/Lean, phối hợp với Security Partner (Assurance Chapter), Product Squads và đội ngũ tại Úc (ANZ Bank). |

### 2.2. Đánh giá mức độ quan trọng

* **Must-have (Bắt buộc phải mạnh để qua vòng kỹ thuật):**
  * AWS Core & Serverless (`IAM`, `Lambda`, `DynamoDB`, `S3`, `CloudWatch`, `API Gateway`, kiến trúc/luồng hoạt động của `Amazon Connect`).
  * Infrastructure as Code (`Terraform` — viết module chuẩn production, state management; đọc hiểu `CloudFormation`).
  * SRE Core & On-Call (`SLI/SLO/SLA`, Incident Triage, Root Cause Analysis, Troubleshooting hệ thống phân tán).
  * Security Posture (`IAM Least Privilege`, `AuthN/AuthZ`, mã hóa KMS, bảo mật API).
* **Important (Tạo lợi thế cạnh tranh lớn):**
  * CI/CD (`GitHub Actions`, hiểu quy trình deployment an toàn như Canary/Blue-Green tương tự `Codefresh`).
  * Software Engineering cho SRE (viết tool/service xử lý `Reconciliation`, `Integration`, `Abstraction` bằng Python hoặc Go).
  * Contact Centre Domain (`IVR` - Interactive Voice Response, `ACD` - Automatic Call Distribution, `CTI` - Computer Telephony Integration, Contact Trace Records - CTR).
* **Nice-to-have (Biết quy trình để hòa nhập nhanh):**
  * Quy trình ITSM với `ServiceNow`, quản lý task với `JIRA`, và xuất dữ liệu metric cho `QlikSense`.
* **Advanced / Bonus (Điểm cộng giúp đạt mức Senior/Principal):**
  * OpenTelemetry Distributed Tracing xuyên suốt Serverless + Container, Chaos Engineering có kiểm soát, và khả năng phân tích bottleneck xuống tận tầng Linux Kernel / TCP stack.

### 2.3. Phân tích năng lực thực sự cần có (Góc nhìn Interviewer)

1. **AWS Connect & Contact Centre Domain (IVR, ACD, CTI, WFM):**
   * *Nhà tuyển dụng muốn kiểm tra gì?* Bạn có hiểu cách một cuộc gọi/phiên chat của khách hàng biến thành các sự kiện kỹ thuật (events) trên Cloud không? Khi khách hàng bấm phím trên IVR hoặc xác thực giọng nói/PIN, Lambda được gọi đồng bộ với timeout cực ngắn (giới hạn $8$ giây của Amazon Connect!) — nếu API chậm, cuộc gọi bị rớt ngay lập tức.
   * *Tình huống thực tế:* Giờ cao điểm (ví dụ hệ thống Internet Banking của ANZ gặp sự cố), lượng cuộc gọi đổ vào tổng đài tăng gấp $10$ lần. Lambda bị `ConcurrentExecutionLimitExceeded`, DynamoDB bị throttling, và các bản ghi cuộc gọi (CTR - Contact Trace Records) đẩy qua Kinesis bị trễ.
   * *Câu hỏi phỏng vấn:* *"Amazon Connect giới hạn thời gian thực thi của một Lambda invocation trong Contact Flow là 8 giây. Nếu Core Banking API mất 6–10 giây để phản hồi trong giờ cao điểm, bạn thiết kế kiến trúc và cơ chế fallback như thế nào để khách hàng không bị rớt cuộc gọi?"*
2. **Reconciliation, Integrations & Abstractions:**
   * *Nhà tuyển dụng muốn kiểm tra gì?* Trong ngân hàng, dữ liệu giữa hệ thống kênh tương tác (Contact Centre / API Gateway) và hệ thống lõi (Core Banking Ledger) không bao giờ được phép lệch nhau. Bạn có biết thiết kế cơ chế **Idempotency** (chống xử lý trùng lặp khi retry) và **Async Reconciliation** (đối soát bất đồng bộ để phát hiện và tự sửa sai lệch dữ liệu) không?
   * *Câu hỏi phỏng vấn:* *"Một giao dịch khóa thẻ khẩn cấp qua IVR đã trừ trạng thái trên kênh Contact Centre nhưng timeout khi gọi xuống Core Banking. Làm sao hệ thống phát hiện và tự động đối soát (reconcile) mà không khóa nhầm hoặc bỏ sót yêu cầu?"*
3. **Security Controls Posture & AuthN/AuthZ (Assurance Chapter):**
   * *Nhà tuyển dụng muốn kiểm tra gì?* Bạn không chỉ "làm cho chạy được" mà phải "làm cho an toàn và chứng minh được sự tuân thủ". Biết phân biệt Authentication (mTLS, Cognito/OIDC, STS) và Authorization (IAM Policies, API Gateway Custom Authorizer, Fine-grained access control), cũng như tự động phát hiện cấu hình sai (drift/misconfiguration).
   * *Câu hỏi phỏng vấn:* *"Làm thế nào bạn thiết kế cơ chế ngăn chặn một Lambda function trong squad này truy cập trái phép vào bảng DynamoDB của squad khác ngay cả khi developer vô tình gắn quyền rộng?"* (Đáp án kỳ vọng: IAM Permission Boundaries, Resource-based Policies, KMS Key Policies, và SCPs).
4. **24x7 On-Call SRE & Troubleshooting:**
   * *Nhà tuyển dụng muốn kiểm tra gì?* Sự bình tĩnh, tư duy loại trừ có hệ thống (hypothesis-driven debugging), biết ưu tiên **Mitigate (khôi phục dịch vụ trước) $\rightarrow$ Investigate (tìm nguyên nhân sau)**, và viết Blameless Postmortem chất lượng.

### 2.4. Skill Gap Analysis & Project Mapping

| JD Requirement | Technical Competency | Project Implementation (SouthernCross Connect) | Expected Outcome |
| :--- | :--- | :--- | :--- |
| **AWS Connect + IVR/ACD/CTI** | Event-driven voice/chat flow, $8\text{s}$ timeout budget, CTR streaming | Xây dựng **Connect Flow Simulator & IVR Orchestrator** mô phỏng đầy đủ luồng IVR $\rightarrow$ Lambda $\rightarrow$ Core Banking $\rightarrow$ Kinesis/SQS CTR stream. | Hiểu sâu vòng đời một Contact session, xử lý timeout budget & graceful degradation. |
| **Lambda, DynamoDB, S3, IAM** | Serverless performance, single-table design, KMS encryption, Permission Boundaries | Triển khai cụm API Serverless xử lý xác thực & tra cứu số dư trên DynamoDB Global Tables, lưu audit/recording trên S3 với IAM least privilege. | Tối ưu cold start, tránh hot partition trên DynamoDB, thiết kế IAM zero-trust. |
| **Reconciliation & Abstractions** | Idempotency keys, Eventual consistency, Automated state healing | Tự code **`recon-guard` (Go)** đối soát real-time & batch giữa Contact Events (DynamoDB/S3) và Core Banking Ledger (PostgreSQL). | Thành thạo thiết kế hệ thống tài chính không mất dữ liệu (zero data loss). |
| **Assurance & Security Posture** | Continuous compliance, mTLS, Secrets rotation, Static & Runtime scanning | Tự code **`sec-posture-auditor` (Python)** + tích hợp Checkov, Trivy, KMS CMK, AWS Secrets Manager và API Custom Authorizer. | Có khả năng audit bảo mật hạ tầng và tự động remediate cấu hình sai. |
| **Terraform & CloudFormation** | Modular IaC, Remote state locking, Drift detection, Multi-env | 100% hạ tầng viết bằng Modular Terraform + CloudFormation Stack cho Connect/SAM + GitHub Actions drift detection pipeline. | Quản lý vòng đời hạ tầng chuẩn Enterprise, không thao tác tay trên Console. |
| **CI/CD (GitHub Actions / Codefresh)** | Automated testing, Canary release, Auto-rollback, Change gating | Pipeline GitHub Actions đa tầng + AWS CodeDeploy Canary traffic shifting ($10\% \rightarrow 50\% \rightarrow 100\%$) kèm ServiceNow CR mock gate. | Triển khai không downtime và tự động rollback trong $< 60$ giây khi lỗi. |
| **Observability & SRE (SLI/SLO)** | Golden signals, OpenTelemetry tracing, Multi-window burn-rate alerts | CloudWatch + Prometheus/Grafana/Loki/Tempo; gắn `ContactId` & `trace_id` xuyên suốt mọi tầng; cấu hình SLO Burn-Rate Alerting. | Giảm MTTR xuống dưới $10$ phút, loại bỏ alert fatigue. |
| **Linux & Networking (+40% Depth)** | Kernel tuning, TCP/TLS debugging, FD/CPU/Memory profiling | Vận hành **Core Banking & CTI Adapter** trên EC2 Linux / ECS Fargate; thực hành debug bằng `ss`, `tcpdump`, `strace`, `perf`, `lsof`. | Xử lý được các lỗi khó ở tầng OS và mạng mà kỹ sư chỉ biết Serverless thường bó tay. |

---

## 3. BUSINESS REQUIREMENTS

### 3.1. Business Context (Bối cảnh nghiệp vụ)
Ngân hàng **ANZ (Australia & New Zealand Banking Group)** đang vận hành hệ thống **SouthernCross Connect** — nền tảng tổng đài đám mây và cổng tích hợp API phục vụ **$4.5$ triệu khách hàng cá nhân và doanh nghiệp**. Khi khách hàng gọi điện đến tổng đài (hoặc nhắn tin qua ứng dụng Mobile Banking), hệ thống phải:

1. Định danh khách hàng qua **IVR (Interactive Voice Response)** bằng mã khách hàng (CRN) và mã PIN/OTP hoặc Voice Biometrics token trong vòng **dưới $2$ giây**.
2. Phân tuyến cuộc gọi thông minh (**ACD - Automatic Call Distribution**) dựa trên mức độ khẩn cấp (ví dụ: báo mất thẻ/gian lận tài chính được ưu tiên tuyến VIP) và trạng thái nhân viên trực (**WFM - Workforce Management**).
3. Cung cấp dữ liệu ngữ cảnh tức thời lên màn hình tổng đài viên (**CTI Screen-Pop**) và thực hiện các giao dịch tự phục vụ (khóa thẻ, kiểm tra giao dịch gần nhất, tra cứu lãi suất).
4. Đảm bảo **$100\%$ giao dịch và nhật ký cuộc gọi (CTR)** được đối soát chính xác với hệ thống Core Banking và lưu trữ tuân thủ quy định kiểm toán ngân hàng $7$ năm.

### 3.2. Stakeholders (Các bên liên quan)
* **Retail & Commercial Banking Customers:** Cần kết nối tổng đài nhanh, không rớt cuộc gọi, xác thực bảo mật, tự phục vụ mượt mà.
* **Contact Centre Agents ($2,500+$ tổng đài viên tại Melbourne, Sydney, Manila):** Cần màn hình CTI tải thông tin khách hàng $< 500\text{ms}$ ngay khi chuông reo.
* **Assurance Chapter & CISO Office:** Yêu cầu tuân thủ nghiêm ngặt APRA CPS 234, PCI-DSS (không bao giờ lưu số thẻ/PIN dạng plaintext trong log), mọi quyền IAM phải theo nguyên tắc Least Privilege.
* **Core Banking Platform Team:** Sở hữu hệ thống Ledger nội bộ, yêu cầu các API từ Contact Centre phải có Rate Limiting, Circuit Breaker và Idempotency để không làm sập Core Banking.
* **SRE & Operations Squad (24x7 On-Call — Vị trí của bạn):** Chịu trách nhiệm về Availability, Latency SLOs, Incident Response, Automation và Cost Efficiency.

### 3.3. System & Infrastructure Requirements
* **Hỗ trợ đa giao thức:** REST/HTTPS (TLS 1.3) cho API Gateway & IVR webhooks; mTLS cho kết nối xuống Core Banking Adapter; WebSocket/SSE cho CTI Screen-Pop; Event Streaming (SQS/Kinesis) cho CTR & Reconciliation.
* **Kiến trúc Multi-AZ bắt buộc:** Toàn bộ thành phần stateful và compute phải phân tán trên tối thiểu $3$ Availability Zones tại AWS Region `ap-southeast-2` (Sydney), kèm cơ chế Disaster Recovery sang `ap-southeast-4` (Melbourne).
* **Zero-Trust & Auditability:** Mọi API call đều phải được xác thực (JWT/OAuth2 + IAM), mọi thay đổi hạ tầng phải đi qua IaC và được ghi log bởi AWS CloudTrail.

### 3.4. Expected Traffic & Growth Assumptions
* **Lưu lượng bình thường (Baseline):**
  * $120$ cuộc gọi đồng thời (Concurrent Calls), trung bình $15$ cuộc gọi mới/giây.
  * $450\text{ Requests/sec (RPS)}$ vào cụm Banking & IVR APIs (trung bình $30$ API calls/cuộc gọi cho IVR, Auth, CTI, Ledger lookup).
  * $1,200\text{ events/phút}$ đẩy vào luồng đối soát (Reconciliation Stream).
* **Lưu lượng giờ cao điểm / Sự cố ngân hàng (Peak / Surge):**
  * **Gấp $5$ lần Baseline ($2,250\text{ RPS}$, $600$ cuộc gọi đồng thời)** trong vòng $3$ phút khi có thông báo lãi suất của Ngân hàng Dự trữ Úc (RBA) hoặc khi ứng dụng Mobile Banking bảo trì/gặp sự cố.
* **Giả định tăng trưởng ($12$ tháng):** Tăng $35\%$ lưu lượng cuộc gọi tự phục vụ qua IVR AI và tăng $50\%$ lượng API tích hợp từ các squad mới.

### 3.5. Production Constraints (Ràng buộc thực tế)
1. **Ràng buộc $8$-giây của Amazon Connect:** Mọi Lambda được gọi đồng bộ trong Contact Flow bắt buộc phải trả về kết quả dưới $8$ giây (mục tiêu nội bộ $< 1.5\text{s}$), nếu không cuộc gọi sẽ chuyển sang nhánh lỗi (Error Branch).
2. **Bảo mật dữ liệu nhạy cảm (PCI-DSS & PII):** Mã PIN, CVV, số thẻ đầy đủ không được phép xuất hiện trong CloudWatch Logs, Loki, X-Ray/Tempo traces hay DynamoDB.
3. **Ngân sách vận hành tối ưu:** Phải chạy được trên môi trường AWS cá nhân với chi phí kiểm soát (chế độ Lab dưới $\$45/\text{tháng}$ nhờ tắt/bật theo lịch, Graviton2, và LocalStack cho dev loop).

### 3.6. Failure Scenarios & Operational Challenges
* **Thách thức vận hành 1 (Split-Brain State):** Khách hàng bấm khóa thẻ qua IVR $\rightarrow$ Core Banking đã khóa thẻ thành công nhưng phản hồi trả về bị timeout ở API Gateway $\rightarrow$ IVR báo lỗi cho khách hàng và không ghi nhận trạng thái trên Contact Centre $\rightarrow$ Lệch dữ liệu giữa $2$ hệ thống.
* **Thách thức vận hành 2 (Thundering Herd / Retry Storm):** Core Banking chậm phản hồi (latency tăng từ $100\text{ms}$ lên $4\text{s}$), các Lambda đồng loạt retry không có jitter/circuit breaker, làm cạn kiệt connection pool của Linux Core Banking Adapter và gây sập dây chuyền.
* **Thách thức vận hành 3 (Security & Configuration Drift):** Một kỹ sư mở rộng quyền IAM hoặc mở port Security Group khi debug sự cố lúc $2$ giờ sáng và quên thu hồi, tạo lỗ hổng tuân thủ cho Assurance Chapter.

---

## 4. FUNCTIONAL REQUIREMENTS

### 4.1. Infrastructure Provisioning
* **Automated Provisioning:** Toàn bộ VPC, Subnets, NAT Gateways, IAM Roles/Boundaries, DynamoDB Tables, Lambda Functions, ECS Cluster, EC2 Linux Bridge và Observability Stack được khởi tạo hoàn toàn bằng **Modular Terraform** (kèm **CloudFormation** stack cho tài nguyên đặc thù AWS Connect / SAM integration).
* **Environment Management:** Tách biệt rạch ròi $3$ môi trường (`dev`, `staging`, `prod`) thông qua Terraform workspaces/tfvars và cấu trúc thư mục độc lập, đảm bảo không có hardcoded IDs.
* **Configuration Management:** Sử dụng **Packer** + **Ansible** để đóng gói Golden AMI (CIS Hardened Amazon Linux 2023) cho EC2 Linux Core-Banking Bridge / Observability node.

### 4.2. Deployment & Release Management
* **Automated CI/CD:** Sử dụng **GitHub Actions** (CI + Security/IaC Gate) kết hợp **AWS CodeDeploy / Codefresh workflow** (CD).
* **Progressive Delivery:** Triển khai **Canary Deployment** cho Lambda APIs ($10\%$ traffic trong $5$ phút $\rightarrow$ kiểm tra CloudWatch Alarms $\rightarrow$ chuyển $100\%$) và **Blue-Green Deployment** cho ECS Core Banking Adapter.
* **Automated Rollback & Release Validation:** Tự động chạy Smoke Tests sau deploy; nếu tỷ lệ lỗi HTTP 5xx vượt $1\%$ hoặc p99 latency vượt $500\text{ms}$, hệ thống tự động rollback về phiên bản trước trong vòng $< 60$ giây mà không cần can thiệp thủ công.

### 4.3. Reliability Engineering
* **Health Checks:** Shallow health check (`/healthz` kiểm tra process sống) và Deep health check (`/readyz` kiểm tra kết nối tới DynamoDB, Redis và Core Banking socket).
* **Self-Healing:** ECS Service tự khởi động lại task lỗi; Auto Scaling Group tự thay thế EC2 unhealthy; DLQ (Dead Letter Queue) kết hợp công cụ `recon-guard` tự động xử lý lại các sự kiện giao dịch bị treo.
* **Graceful Degradation:** Khi Core Banking không khả dụng, IVR tự động chuyển sang chế độ *Degraded Mode* (cho phép khách hàng ghi nhận yêu cầu khẩn cấp vào SQS queue và cấp mã tham chiếu thay vì báo lỗi cúp máy).

### 4.4. Infrastructure Automation
* **Configuration & Security Drift Detection:** Pipeline tự động chạy `terraform plan -detailed-exitcode` mỗi $6$ giờ và tool `sec-posture-auditor` chạy mỗi $15$ phút để phát hiện thay đổi trái phép trên IAM, Security Groups, S3 Bucket Policies.
* **Automated Remediation:** Tự động thu hồi các rule Security Group mở `0.0.0.0/0` trên các port nhạy cảm và gửi cảnh báo ngay lập tức qua Slack/Alertmanager.
* **Scheduled Jobs:** Tự động xoay vòng secrets (Secrets Manager), dọn dẹp log cũ theo vòng đời S3, và bật/tắt môi trường `staging` ngoài giờ làm việc để tiết kiệm chi phí.

### 4.5. Incident Management
* **Detection & Alerting:** Phát hiện sự cố dựa trên triệu chứng (SLO Burn-Rate Alerts) thông qua CloudWatch Alarms & Prometheus Alertmanager.
* **ITSM Integration (ServiceNow & JIRA):** Tự động tạo Incident Ticket trên ServiceNow (mô phỏng qua Webhook/Mock API) khi có cảnh báo SEV1/SEV2, gắn kèm link Grafana Dashboard, Trace ID mẫu và Runbook tương ứng.
* **RCA & Postmortem:** Quy trình chuẩn hóa lưu trữ Incident Report và Blameless Postmortem kèm danh sách Action Items đồng bộ sang JIRA.

---

## 5. NON-FUNCTIONAL REQUIREMENTS (MEASURABLE TARGETS)

### 5.1. Reliability (Độ tin cậy)
* **Availability Target:**
  * **Tier-0 (Voice IVR Routing & Customer Auth API):** **$99.99\%$** (tối đa **$4.38\text{ phút}$** downtime/tháng).
  * **Tier-1 (Self-Service Transactions & CTI Screen-Pop):** **$99.95\%$** (tối đa **$21.9\text{ phút}$** downtime/tháng).
  * **Tier-2 (Async Reconciliation & Reporting):** **$99.9\%$** (tối đa **$43.8\text{ phút}$** downtime/tháng).
* **SLI / SLO / SLA:**
  * *SLI Availability:* Tỷ lệ request hợp lệ trả về mã HTTP `2xx/3xx/4xx` (không tính `429` do hệ thống quá tải) trên tổng số request.
  * *SLI Latency:* Tỷ lệ request hoàn thành dưới ngưỡng thời gian cam kết.
  * *Error Budget Policy:* Nếu tiêu thụ $> 50\%$ Error Budget tháng trong vòng $7$ ngày, đóng băng toàn bộ tính năng mới (Feature Freeze), chỉ được phép deploy các bản vá ổn định và bảo mật.
* **MTTR & Recovery:**
  * **MTTD (Mean Time to Detect):** $< 2\text{ phút}$.
  * **MTTR (Mean Time to Recover):** $< 15\text{ phút}$ cho sự cố SEV1 (nhờ automated rollback & failover).
  * **RPO (Recovery Point Objective):** $< 1\text{ phút}$ (nhờ DynamoDB Global Tables & Point-in-Time Recovery).
  * **RTO (Recovery Time Objective):** $< 10\text{ phút}$ cho chuyển đổi vùng DR (`ap-southeast-2` $\rightarrow$ `ap-southeast-4`).

### 5.2. Performance (Hiệu năng)
* **API Response Time:**
  * IVR Auth & Routing API: **$\text{p50} < 60\text{ms}$**, **$\text{p95} < 120\text{ms}$**, **$\text{p99} < 180\text{ms}$** (tổng ngân sách toàn luồng IVR $< 1,500\text{ms}$ để an toàn trước ngưỡng $8,000\text{ms}$ của AWS Connect).
  * Lambda Cold Start: **$\text{p99} < 250\text{ms}$** (sử dụng ARM64 Graviton2, Go/Python runtime gọn nhẹ, không bundle SDK thừa).
* **Database & Cache Performance:**
  * DynamoDB Single-Item Read/Write: **$\text{p99} < 15\text{ms}$**, **$0\%$ ThrottledRequests** ở mức tải $2,250\text{ RPS}$.
  * ElastiCache Redis Session Lookup: **$\text{p99} < 3\text{ms}$**.
* **Linux Core Banking Adapter:**
  * CPU Utilization duy trì ở mức **$40\% - 65\%$** ở tải đỉnh; Memory RSS ổn định (không tăng tuyến tính sau $12\text{h}$ soak test); TCP socket `TIME_WAIT` $< 2,000$ sockets.

### 5.3. Scalability (Khả năng mở rộng)
* **Horizontal & Auto Scaling:**
  * Lambda: Cấu hình Reserved Concurrency cho các hàm Tier-0 để tránh bị hàm Tier-2 chiếm hết tài nguyên tài khoản, kết hợp Provisioned Concurrency cho hàm Auth nóng nhất.
  * ECS Fargate (Core Banking Adapter): Target Tracking Auto Scaling dựa trên CPU (ngưỡng $60\%$) và ALB RequestCountPerTarget (ngưỡng $300\text{ req/task}$), scale từ **$2$ lên $12$ tasks trong vòng $< 90\text{ giây}$**.
  * DynamoDB: Chế độ On-Demand cho lưu lượng đột biến thất thường của tổng đài ngân hàng (xử lý tức thì mức tăng $2\times$ trong $< 1\text{ giây}$).

### 5.4. Security (Bảo mật — Assurance Chapter Standards)
* **IAM & Least Privilege:** Mỗi Lambda function và ECS Task có một IAM Role riêng biệt; bắt buộc gắn **IAM Permission Boundary** cấm leo thang đặc quyền (`iam:*`, `organizations:*`).
* **Network Segmentation:** $100\%$ Compute (Lambda, ECS, EC2) và Data tier (DynamoDB, RDS/PostgreSQL, Redis) nằm trong **Private / Isolated Subnets**; giao tiếp với dịch vụ AWS qua **VPC Interface/Gateway Endpoints (PrivateLink)**, không đi ra Internet công cộng.
* **Encryption:**
  * *At Rest:* Mã hóa toàn bộ DynamoDB, S3, EBS, SQS, Secrets Manager bằng **AWS KMS Customer Managed Keys (CMK)** có bật tự động xoay khóa hàng năm.
  * *In Transit:* Bắt buộc **TLS 1.3** từ Client đến API Gateway/ALB, và **mTLS (Mutual TLS)** giữa Core Banking Adapter và Mock Core Banking Ledger.
* **Vulnerability & Supply Chain:** $0$ lỗ hổng mức `CRITICAL` hoặc `HIGH` (từ Trivy/Checkov) được phép đi qua CI pipeline.

### 5.5. Observability (Khả năng quan sát)
* **$100\%$ Trace Propagation:** Mọi request đều mang `X-Correlation-ID` và Amazon Connect `ContactId` xuyên suốt từ Edge $\rightarrow$ Lambda $\rightarrow$ SQS $\rightarrow$ ECS Adapter $\rightarrow$ Database.
* **Structured JSON Logging:** Tất cả log xuất ra định dạng JSON chuẩn (`timestamp`, `level`, `service`, `contact_id`, `trace_id`, `latency_ms`, `status_code`) và đi qua bộ lọc **PII Redaction** trước khi lưu trữ.

### 5.6. Cost Optimization (Tối ưu chi phí)
* **Ngân sách kiểm soát:** Cảnh báo AWS Budgets tại các mốc $50\%$, $80\%$, $100\%$.
* **Tối ưu phần cứng & lưu trữ:** Sử dụng kiến trúc **ARM64 (Graviton2)** cho toàn bộ Lambda và ECS Fargate (giảm $\sim 20\%$ chi phí, tăng $\sim 15\%$ hiệu năng); S3 Lifecycle chuyển file ghi âm/CTR sang `S3 Intelligent-Tiering` sau $30$ ngày và `Glacier Deep Archive` sau $365$ ngày; DynamoDB bật **TTL (Time-to-Live)** tự xóa session tạm sau $24$ giờ.

---

## 6. SYSTEM & INFRASTRUCTURE ARCHITECTURE

### 6.1. Architecture Design & Trade-offs (Phân tích lựa chọn kiến trúc)

Là một Principal SRE & Cloud Architect, chúng ta không chọn công nghệ theo phong trào mà dựa trên bài toán thực tế của ANZ Bank và mục tiêu rèn luyện kỹ năng chuyên sâu:

1. **Serverless (Lambda/Connect/DynamoDB) + ECS Fargate vs. Kubernetes (EKS):**
   * *Lựa chọn:* Dùng **AWS Serverless** cho tầng Contact Centre & API Edge (đúng $100\%$ stack trong JD của ANZ) kết hợp **ECS Fargate + EC2 Linux** cho tầng *Core Banking Adapter & Observability Gateway* thay vì dựng cụm EKS.
   * *Lý do & Trade-off:* Dựng EKS tốn tối thiểu $\sim \$150 - \$200/\text{tháng}$ chỉ riêng Control Plane + Worker nodes và không hề xuất hiện trong JD. Ngược lại, **Lambda + DynamoDB** phản ánh chính xác kiến trúc Contact Centre của ANZ, còn **ECS Fargate + EC2 Linux** giúp thực hành Containerization, Docker multi-stage, Systemd, TCP/mTLS connection pooling và Linux kernel troubleshooting với chi phí chỉ bằng $1/5$.
2. **Microservices (Event-Driven) vs. Monolithic:**
   * *Lựa chọn:* Tách thành $4$ domain services gọn nhẹ (`Auth & IVR Service`, `CTI & Routing Service`, `Core Banking Adapter`, `Reconciliation Engine`) giao tiếp qua EventBridge/SQS.
   * *Lý do & Trade-off:* Cho phép cô lập lỗi (Bulkhead pattern) — nếu dịch vụ đối soát chậm, cuộc gọi khách hàng vẫn thông suốt. Trade-off là tăng độ phức tạp khi debug phân tán, được giải quyết bằng OpenTelemetry Distributed Tracing.
3. **Single Region (Multi-AZ) + Warm Standby DR vs. Active-Active Multi-Region:**
   * *Lựa chọn:* Chạy Active-Active trên **$3\text{ AZs}$** tại `ap-southeast-2` (Sydney) và triển khai cấu hình **Pilot Light / Warm Standby DR** (DynamoDB Global Tables + Terraform DR module) tại `ap-southeast-4` (Melbourne).
   * *Lý do & Trade-off:* Active-Active Multi-Region nhân đôi chi phí và gây phức tạp cực lớn cho bài toán locking giao dịch ngân hàng. Multi-AZ chịu được lỗi cả một Data Center, kết hợp DR failover tự động sang Melbourne đáp ứng chuẩn tuân thủ APRA của ngân hàng Úc.
4. **Public vs. Private & Isolated Subnets:**
   * *Lựa chọn:* Chỉ ALB và NAT Gateway nằm ở Public Subnets; toàn bộ Lambda, ECS Tasks, EC2 Linux nằm ở Private Subnets; Database (PostgreSQL Core Ledger & Redis) nằm ở Isolated Subnets (không có route ra Internet).
5. **Managed Services vs. Self-Hosted:**
   * *Lựa chọn:* Dùng Managed Services cho phần dữ liệu cốt lõi (`DynamoDB`, `SQS`, `KMS`, `CloudWatch`) để giảm toil vận hành, nhưng tự host **Prometheus + Grafana + Loki + Tempo** trên EC2/ECS để làm chủ sâu kỹ năng Observability và tiết kiệm chi phí hơn so với CloudWatch Logs Insights/X-Ray ở lưu lượng lớn.
6. **Push vs. Pull Monitoring:**
   * *Lựa chọn:* Kết hợp cả hai — **Push** metrics từ Lambda (vì Lambda có vòng đời ngắn, không thể scrape) qua OpenTelemetry Collector / CloudWatch Metric Streams, và **Pull** metrics từ ECS Fargate & EC2 Linux qua Prometheus.
7. **Synchronous vs. Asynchronous Communication:**
   * *Lựa chọn:* **Synchronous (HTTPS/mTLS)** cho luồng xác thực IVR và tra cứu số dư tức thời; **Asynchronous (EventBridge + SQS + DLQ)** cho luồng ghi nhận Contact Trace Records (CTR), đối soát tài chính (Reconciliation) và gửi thông báo.

### 6.2. Sơ đồ kiến trúc tổng thể (Mermaid Architecture Diagrams)

#### Sơ đồ 1: System, Network & Security Architecture (AWS `ap-southeast-2`)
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

#### Sơ đồ 2: Luồng dữ liệu & Đối soát giao dịch (Data & Reconciliation Flow)
```mermaid
sequenceDiagram
    autonumber
    actor Customer as Khách hàng (IVR/App)
    participant Connect as Connect Flow / API GW
    participant AuthLambda as Lambda: IVR Auth & Flow
    participant Redis as ElastiCache Redis
    participant DDB as DynamoDB (Contact State)
    participant Adapter as Core Banking Adapter (Linux/ECS)
    participant CoreDB as Core Banking Ledger (Postgres)
    participant SQS as EventBridge / SQS
    participant Recon as Go: recon-guard

    Customer->>Connect: Gọi tổng đài & yêu cầu Khóa thẻ khẩn cấp
    Connect->>AuthLambda: Invoke (ContactId, CorrelationId, Token)
    AuthLambda->>Redis: Kiểm tra Rate Limit & Session State (< 3ms)
    Redis-->>AuthLambda: OK (Authenticated)
    AuthLambda->>DDB: Ghi nhận Intent + IdempotencyKey (Status: PENDING)
    AuthLambda->>Adapter: POST /v1/cards/freeze (mTLS, IdempotencyKey)
    Adapter->>CoreDB: BEGIN TXN -> Update Card Status -> COMMIT
    
    alt Phản hồi kịp thời (< 1.5s)
        CoreDB-->>Adapter: 200 OK (TxnId: CB-9981)
        Adapter-->>AuthLambda: 200 OK
        AuthLambda->>DDB: Cập nhật Status: COMPLETED (TxnId: CB-9981)
        AuthLambda-->>Connect: Phát âm thanh xác nhận khóa thẻ thành công
    else Core Banking chậm / Timeout (> 1.5s)
        Adapter--xAuthLambda: Timeout / 504 Gateway Timeout
        AuthLambda->>DDB: Cập nhật Status: RECON_NEEDED
        AuthLambda->>SQS: Đẩy sự kiện cần đối soát (ContactId, IdempotencyKey)
        AuthLambda-->>Connect: Graceful Degradation: Cấp mã biên nhận & báo xử lý ngầm
        SQS->>Recon: Tiêu thụ sự kiện đối soát
        Recon->>CoreDB: Truy vấn theo IdempotencyKey
        CoreDB-->>Recon: Xác nhận giao dịch đã COMMIT (CB-9981)
        Recon->>DDB: Tự động hàn gắn trạng thái: RECONCILED_COMPLETED
    end
```

### 6.3. Software Architecture for Infrastructure (Tự xây dựng công cụ SRE bằng Go & Python)

Để đáp ứng yêu cầu *"Software Engineering, reconciliation, integrations, abstractions"* và *"security controls posture"* trong JD, bạn sẽ viết $3$ công cụ chuyên biệt:

1. **`recon-guard` (Viết bằng Go):**
   * *Chức năng:* Worker chạy liên tục trên ECS Fargate, đọc sự kiện từ SQS và chạy job quét đối chiếu định kỳ mỗi $5$ phút giữa bảng `ContactTransactions` (DynamoDB) và `CoreLedger` (PostgreSQL). Tự động sửa sai lệch trạng thái (idempotent state healing) và xuất Prometheus metrics (`recon_discrepancies_total`, `recon_lag_seconds`).
   * *Kỹ thuật áp dụng:* Goroutines worker pool có giới hạn concurrency (semaphore), Context cancellation & Graceful Shutdown khi nhận tín hiệu `SIGTERM` từ ECS, Exponential Backoff với Jitter.
2. **`sec-posture-auditor` (Viết bằng Python + Boto3):**
   * *Chức năng:* Mô phỏng công cụ của **Assurance Chapter** tại ANZ Bank. Quét tự động AWS Account mỗi $15$ phút để kiểm tra: (a) IAM Roles không có Permission Boundary, (b) Security Groups mở inbound `0.0.0.0/0`, (c) S3 Buckets hoặc DynamoDB Tables không bật mã hóa KMS CMK, (d) CloudWatch Log Groups chứa chuỗi khớp regex số thẻ tín dụng (PCI-DSS leak check). Có chế độ `--auto-remediate` để tự thu hồi rule vi phạm và gửi báo cáo tuân thủ.
   * *Kỹ thuật áp dụng:* SOLID principles (tách biệt `ScannerInterface`, `RemediationEngine`, `Reporter`), Structured JSON logging, Unit testing với `pytest` và `moto` (mock AWS services).
3. **`connect-load-chaos` (Viết bằng Go):**
   * *Chức năng:* Công cụ giả lập lưu lượng cuộc gọi Amazon Connect (tạo đồng thời hàng trăm phiên IVR $\rightarrow$ Auth $\rightarrow$ API $\rightarrow$ CTR event) kết hợp khả năng tiêm lỗi (inject latency, drop packets, gửi duplicate idempotency keys).

*Nguyên tắc quyết định Build vs. Buy:* Chúng ta **không** tự viết hệ thống lưu trữ log, metrics hay secret manager (dùng Prometheus, Loki, AWS Secrets Manager), nhưng **tự viết** `recon-guard` và `sec-posture-auditor` vì logic đối soát nghiệp vụ ngân hàng và quy tắc kiểm soát bảo mật nội bộ của từng tổ chức là đặc thù mà công cụ có sẵn không giải quyết trọn vẹn.

---

## 7. LINUX & NETWORKING (HANDS-ON LABS & TROUBLESHOOTING)

Mặc dù nhiều thành phần của ANZ chạy Serverless, tầng **Core Banking Adapter**, **Observability Stack** và các **NAT/Proxy Gateways** đều chạy trên **Linux**. Khi xảy ra sự cố kết nối giữa Cloud và Core Banking nội bộ (Hybrid connectivity), kỹ sư SRE bắt buộc phải biết truy vết từ tầng Application xuống tận Linux Kernel và gói tin mạng.

### 7.1. Bài thực hành Linux Internals & Performance Tuning (Trên EC2 Linux Bridge)
1. **File Descriptors & Socket Exhaustion:**
   * Giảm giới hạn `ulimit -n` của service `core-banking-adapter` xuống $256$ trong file cấu hình `systemd` (`LimitNOFILE=256`), sau đó bắn tải $500\text{ RPS}$.
   * *Thực hành:* Quan sát lỗi `accept4: too many open files`, dùng `lsof -p <PID> | wc -l`, `cat /proc/<PID>/limits`, và `ss -s` để chẩn đoán, sau đó tối ưu `fs.file-max` và `LimitNOFILE=65535`.
2. **TCP Connection Pooling & Ephemeral Port Exhaustion (`TIME_WAIT`):**
   * Cấu hình HTTP client trong Adapter tắt `Keep-Alive` khi gọi xuống PostgreSQL/Mock Core Banking.
   * *Thực hành:* Dùng `ss -tan state time-wait | wc -l` để thấy hàng chục nghìn socket kẹt ở trạng thái `TIME_WAIT`, làm cạn kiệt dải cổng `net.ipv4.ip_local_port_range`. Khắc phục bằng Connection Pooling + tinh chỉnh `net.ipv4.tcp_tw_reuse=1`.
3. **Memory Management & OOM Killer Investigation:**
   * Kích hoạt chế độ rò rỉ bộ nhớ (memory leak flag) trên Adapter, theo dõi bằng `vmstat 1`, `free -m`, và `sar -r`. Khi tiến trình bị Linux OOM Killer tiêu diệt, truy vết qua `dmesg -T | grep -i oom` và `journalctl -u core-banking-adapter`.
4. **System Call & Disk I/O Bottleneck:**
   * Bật chế độ ghi audit log đồng bộ (`fsync` mỗi request) trên ổ đĩa EBS nhỏ, dùng `iostat -xz 1` để phát hiện `%util = 100%` và `await > 80ms`, dùng `strace -c -p <PID>` để chứng minh tiến trình dành $85\%$ thời gian chờ syscall `fsync()` và `write()`.

### 7.2. Bài thực hành Networking & Troubleshooting Đa Tầng
1. **TLS 1.3 & mTLS Handshake Debugging:**
   * Cố tình cấu hình sai CA certificate hoặc hết hạn client certificate trên Core Banking Adapter. Dùng `openssl s_client -connect core-ledger.internal:8443 -cert client.crt -key client.key -tls1_3` và `tcpdump -i eth0 port 8443 -w tls_fail.pcap` để đọc mã lỗi TLS Alert (`bad_certificate` / `certificate_expired`).
2. **DNS Resolution & VPC PrivateLink Routing:**
   * Mô phỏng lỗi DNS cache poisoning hoặc sai Route 53 Private Hosted Zone khiến Lambda gọi ra Public Endpoint của DynamoDB thay vì VPC Gateway Endpoint (gây timeout vì Private Subnet không có route trực tiếp hoặc tăng chi phí NAT Gateway). Dùng `dig`, `resolvectl status`, và kiểm tra VPC Flow Logs (`REJECT` vs `ACCEPT`).
3. **Network Jitter & Packet Loss trên kênh CTI/Voice Signaling:**
   * Sử dụng `tc qdisc add dev eth0 root netem delay 180ms 50ms loss 3%` để mô phỏng đường truyền mạng suy hao giữa tổng đài và Core Banking, quan sát hiện tượng TCP Retransmission qua `ss -ti` và `netstat -s`.

---

## 8. INFRASTRUCTURE AS CODE & CONFIGURATION MANAGEMENT

### 8.1. Kiến trúc IaC (Terraform + CloudFormation + Packer/Ansible)
Để đáp ứng chính xác JD (`Terraform, CloudFormation`), chúng ta phân vai rõ ràng:
* **Terraform (Quản lý $90\%$ hạ tầng cốt lõi):** VPC, Subnets, VPC Endpoints, IAM Roles & Permission Boundaries, DynamoDB Global Tables, S3 Buckets, KMS Keys, Lambda Functions, ECS Cluster, EC2 Linux Nodes, CloudWatch Alarms.
* **CloudFormation (Quản lý $10\%$ tích hợp đặc thù AWS):** Triển khai các tài nguyên gắn chặt với hệ sinh thái AWS Serverless/Connect (ví dụ: AWS SAM / CloudFormation template cho API Gateway Stage Canary & Connect Event Subscriptions) để chứng minh khả năng làm việc song song cả $2$ công cụ IaC tại ANZ Bank.
* **Packer + Ansible:** Build Golden AMI cho Linux Bridge node được hardening theo chuẩn CIS Benchmark Level 1 (tắt root SSH, cấu hình `auditd`, cài sẵn OpenTelemetry Collector và Node Exporter).

### 8.2. Chuẩn mực Enterprise IaC
* **Modular Design:** Chia thành các module tái sử dụng trong `infrastructure/terraform/modules/`: `networking`, `iam-assurance`, `serverless-contact-api`, `core-bridge-ecs`, `data-persistence`, `observability`.
* **Remote State & Locking:** Lưu `terraform.tfstate` trên S3 bucket có bật Versioning + KMS encryption, khóa đồng thời (State Locking) bằng DynamoDB table `terraform-state-lock`.
* **Policy-as-Code & Validation:** Mọi Pull Request đều phải vượt qua `terraform fmt -check`, `terraform validate`, `tflint`, và **Checkov / tfsec** (chặn merge nếu tạo S3 public hoặc IAM wildcard `*`).
* **Drift Detection:** GitHub Actions chạy lịch trình mỗi $6$ giờ thực thi `terraform plan -detailed-exitcode`; nếu exit code $= 2$ (có thay đổi thủ công ngoài Terraform), tự động bắn cảnh báo vào kênh `#sre-drift-alerts`.

### 8.3. Quản lý vòng đời hạ tầng (Provision $\rightarrow$ Update $\rightarrow$ Drift $\rightarrow$ Destroy)
1. **Bootstrap:** Chạy script tạo S3 State Bucket, DynamoDB Lock Table và KMS Master Key.
2. **Provision:** `terraform apply -var-file=envs/prod.tfvars` tạo hạ tầng theo thứ tự phụ thuộc (`VPC -> IAM/KMS -> Data Tier -> Compute Tier -> Observability & Alarms`).
3. **Rolling/Canary Update:** Cập nhật phiên bản Lambda/ECS image qua biến `app_version`, Terraform chỉ cập nhật tài nguyên thay đổi (Idempotency).
4. **Teardown (Destroy):** Chạy script dọn dẹp theo thứ tự ngược lại (làm rỗng S3 versioned buckets trước khi gọi `terraform destroy`) để đảm bảo không còn tài nguyên mồ côi gây tốn tiền.

---

## 9. CONTAINERIZATION & ORCHESTRATION

### 9.1. Docker Best Practices
Cho dịch vụ `core-banking-adapter` (Python/FastAPI) và `recon-guard` (Go):
* **Multi-stage Build:** Build binary Go hoặc wheel Python ở stage `builder`, sau đó copy sang base image `gcr.io/distroless/static-debian12` (cho Go) hoặc `python:3.12-slim` (cho Python) — giảm kích thước image từ $\sim 900\text{MB}$ xuống **$18\text{MB}$ (Go)** và **$115\text{MB}$ (Python)**, loại bỏ hoàn toàn shell/curl/package manager để giảm bề mặt tấn công.
* **Non-root Execution:** Chạy container dưới user `appuser` (UID `10001`), gắn filesystem ở chế độ `ReadOnlyRootFilesystem: true` (chỉ mount `/tmp` dưới dạng `emptyDir`).
* **Native Healthcheck:** Khai báo `HEALTHCHECK` kiểm tra endpoint `/readyz`.

### 9.2. Orchestration với Amazon ECS Fargate (và đối chiếu chuẩn Kubernetes)
* **Task Definitions & Resource Limits:** Định nghĩa cứng CPU ($512\text{ units}$) và Memory ($1024\text{ MiB}$) cho từng container, kèm sidecar container **OpenTelemetry Collector** thu thập trace/metrics nội bộ qua `localhost:4317`.
* **Service & Load Balancing:** Gắn với Application Load Balancer (Target Group IP mode) với `deregistration_delay = 15s` để đảm bảo Graceful Shutdown khi scale-in.
* **IAM Task Roles (Tương đương Kubernetes IRSA/RBAC):** Mỗi ECS Task nhận một IAM Role riêng biệt để truy cập Secrets Manager và DynamoDB, tuyệt đối không dùng EC2 Instance Profile dùng chung.
* **Security Groups per Task (Tương đương Kubernetes Network Policies):** Security Group của `recon-guard` chỉ cho phép egress tới DynamoDB VPC Endpoint và PostgreSQL port `5432`.
* **Auto Scaling & Deployment Circuit Breaker:** Target Tracking Scaling theo CPU ($60\%$) và ALB Request Count; bật **ECS Deployment Circuit Breaker** với tự động rollback nếu container mới không đạt trạng thái `HEALTHY`.

### 9.3. Bài tập Troubleshooting Container & Orchestration
1. **Tình huống `EssentialContainerExited` / CrashLoop:** Cấu hình sai đường dẫn Secret ARN trong ECS Task Definition khiến container thoát ngay khi khởi động với exit code `1`. Thực hành truy vết qua `aws ecs describe-tasks` (`stoppedReason`) và CloudWatch Logs.
2. **Tình huống CPU Throttling & OOMKilled (Exit Code 137):** Đặt giới hạn memory quá thấp ($128\text{MiB}$) cho Python Adapter khi nhận payload JSON lớn từ Core Banking. Thực hành đọc Container Insights / Prometheus `container_memory_working_set_bytes` để hiệu chỉnh resource limits.
3. **Tình huống Rolling Update Stuck (Drain Timeout):** Ứng dụng không bắt tín hiệu `SIGTERM` từ orchestrator, khiến mỗi lần deploy phải chờ hết `stopTimeout` ($120\text{s}$) mới tắt được task cũ. Khắc phục bằng xử lý `signal.Notify` trong Go / `lifespan` shutdown hook trong Python.

---

## 10. CI/CD & RELEASE ENGINEERING

### 10.1. Kiến trúc Pipeline Production-Grade (GitHub Actions + CodeDeploy / Codefresh)
```mermaid
flowchart LR
    Commit["Git Push / PR"] --> CI_Lint["1. Lint & Static Analysis<br/>(Ruff, GoVet, TFLint)"]
    CI_Lint --> CI_Sec["2. Security & IaC Scan<br/>(Checkov, Trivy, Gitleaks)"]
    CI_Sec --> CI_Test["3. Unit & Integration Tests<br/>(Pytest, Go Test, LocalStack)"]
    CI_Test --> CI_Build["4. Multi-stage Build & Push<br/>(ECR + SBOM + Image Scan)"]
    CI_Build --> Gate{"5. Release Governance Gate<br/>(ServiceNow CR Approved?)"}
    Gate -->|Approved| CD_Stage["6. Deploy Staging &<br/>Smoke + k6 Mini Load Test"]
    CD_Stage --> CD_Canary["7. Prod Canary Deploy<br/>(10% -> 50% -> 100%)"]
    CD_Canary --> Verify{"8. Post-Deploy SLI Check<br/>(5 mins Observation)"}
    Verify -->|SLI Breach| Rollback["Auto-Rollback (< 60s) +<br/>Create SEV2 Incident"]
    Verify -->|Healthy| Done["Release Complete &<br/>Update JIRA / QlikSense"]
```

### 10.2. Các nguyên tắc & cơ chế trọng tâm
* **CI vs. CD & GitOps:** CI chịu trách nhiệm kiểm chứng chất lượng code, bảo mật và đóng gói artifact bất biến (tagged bằng Git SHA, tuyệt đối không dùng tag `:latest`). CD đồng bộ trạng thái khai báo từ Git lên môi trường AWS thông qua **AWS OIDC Federation** (không lưu AWS Access Key dài hạn trong GitHub Secrets!).
* **Deployment Strategies:**
  * *Lambda APIs:* Sử dụng **AWS CodeDeploy Canary (`Canary10Percent5Minutes`)** — chuyển $10\%$ lưu lượng sang Lambda Alias mới trong $5$ phút; nếu CloudWatch Alarm báo lỗi 5xx hoặc latency tăng, CodeDeploy lập tức trỏ $100\%$ lưu lượng về Alias cũ.
  * *ECS Core Banking Adapter:* Sử dụng **Blue-Green Deployment** qua ALB 2 Target Groups (Blue & Green), chạy Smoke Test trên cổng test trước khi tráo traffic thật.
* **Release Governance (Enterprise Banking):** Mô phỏng tích hợp **ServiceNow Change Request (CR)** — pipeline kiểm tra trạng thái CR qua API; chỉ cho phép deploy lên Production trong khung giờ Change Window hợp lệ (trừ trường hợp khẩn cấp gắn nhãn `emergency-hotfix` có mã sự cố SEV1).

---

## 11. SRE & RELIABILITY ENGINEERING

### 11.1. Service Level Objectives (SLIs, SLOs, SLAs & Error Budgets)

| Hành trình người dùng (User Journey) | SLI (Chỉ số đo lường) | SLO (Mục tiêu nội bộ) | SLA (Cam kết ngân hàng) | Error Budget ($30$ ngày) |
| :--- | :--- | :--- | :--- | :--- |
| **1. IVR Call Entry & Auth** | Tỷ lệ yêu cầu xác thực IVR trả về HTTP 200/401 hợp lệ với tổng thời gian **$< 500\text{ms}$** | **$99.99\%$** | $99.95\%$ | **$4.38\text{ phút}$** (hoặc $0.01\%$ requests) |
| **2. Core Banking Card Freeze / Lookup** | Tỷ lệ giao dịch thực hiện thành công qua Adapter với latency **$\text{p99} < 800\text{ms}$** | **$99.95\%$** | $99.90\%$ | **$21.9\text{ phút}$** ($0.05\%$ requests) |
| **3. Contact State & Ledger Reconciliation** | Tỷ lệ sự kiện CTR được đối soát khớp với Core Ledger trong vòng **$< 60\text{ giây}$** | **$99.90\%$** | $99.50\%$ | **$43.8\text{ phút}$** ($0.10\%$ events) |

### 11.2. High Availability & Graceful Degradation
* **Multi-AZ Active-Active:** API Gateway, Lambda, ECS Tasks và DynamoDB tự động phân tán trên $3\text{ AZs}$ (`ap-southeast-2a`, `2b`, `2c`).
* **Circuit Breaker Pattern:** Trong `Core Banking Adapter`, triển khai thư viện Circuit Breaker (`sony/gobreaker` hoặc custom state machine): nếu $50\%$ request tới Core Banking lỗi trong $10$ giây, mạch tự ngắt (Open State) trong $30$ giây, trả về phản hồi nhanh để IVR chuyển sang chế độ **Graceful Degradation** (lưu yêu cầu vào SQS để xử lý bất đồng bộ thay vì làm nghẽn toàn bộ hệ thống tổng đài).

### 11.3. Disaster Recovery (DR Strategy)
* **Mô hình:** Warm Standby tại Region phụ `ap-southeast-4` (Melbourne).
* **Cơ chế đồng bộ dữ liệu:** DynamoDB Global Tables tự động nhân bản dữ liệu đa vùng (độ trễ $< 1\text{ giây}$); S3 Cross-Region Replication (CRR) đồng bộ file ghi âm và audit logs; PostgreSQL Read Replica ở Melbourne sẵn sàng được promote thành Primary.
* **Failover Testing:** Sử dụng Route 53 Health Checks + DNS Failover Routing Policy. Thực hiện bài diễn tập DR định kỳ (ngắt health check tại Sydney, xác minh lưu lượng tự chuyển sang Melbourne và dữ liệu đối soát không bị mất mát trong vòng $< 10\text{ phút}$).

### 11.4. Capacity Planning
* **Công thức tính Concurrency cho Lambda:**
  $$\text{Concurrency} = \text{RPS} \times \text{Average Duration (seconds)}$$
  *Ví dụ:* Ở tải đỉnh $2,250\text{ RPS}$ với thời gian xử lý trung bình $0.12\text{s}$, hệ thống cần:
  $$2,250 \times 0.12 = 270\text{ concurrent executions}$$
  Chúng ta cấu hình **Reserved Concurrency $= 500$** cho nhóm hàm Tier-0 (dư tải $\sim 85\%$) và **Provisioned Concurrency $= 100$** cho hàm IVR Auth để triệt tiêu cold start.

### 11.5. Incident Management & 24x7 On-Call Workflow
* **Phân loại mức độ nghiêm trọng (Severity Levels):**
  * **SEV1 (Critical):** Tổng đài rớt cuộc gọi diện rộng hoặc toàn bộ khách hàng không thể xác thực IVR (Tốc độ đốt Error Budget $> 14.4\times$). *SLA phản hồi On-Call: $< 5\text{ phút}$.*
  * **SEV2 (Major):** Một tính năng quan trọng lỗi (ví dụ khóa thẻ tự động lỗi, phải chuyển tổng đài viên) hoặc độ trễ vượt SLO (Tốc độ đốt Error Budget $> 6\times$). *SLA phản hồi: $< 15\text{ phút}$.*
  * **SEV3 (Minor):** Trễ đối soát bất đồng bộ $> 5\text{ phút}$, hoặc $1$ node non-critical gặp sự cố nhưng tự phục hồi. *Xử lý trong giờ hành chính.*
* **Quy trình On-Call 5 bước:** `Acknowledge Alert (5m)` $\rightarrow$ `Triage & Assess Customer Impact` $\rightarrow$ `Mitigate First (Rollback / Failover / Feature Flag)` $\rightarrow$ `Deep RCA` $\rightarrow$ `Blameless Postmortem (trong 48h) & JIRA Action Items`.

---

## 12. MONITORING & OBSERVABILITY

### 12.1. Kiến trúc Hợp nhất (CloudWatch + OpenTelemetry + Grafana Stack)
Để vừa khớp $100\%$ với **CloudWatch** trong JD của ANZ, vừa đạt chiều sâu Observability chuẩn Big Tech (+40% độ khó), hệ thống thu thập dữ liệu theo 3 trụ cột (Three Pillars):

1. **Metrics (Số liệu):**
   * *CloudWatch:* Thu thập native metrics của Lambda (`Errors`, `Throttles`, `Duration`, `ConcurrentExecutions`), DynamoDB (`ConsumedReadCapacityUnits`, `ThrottledRequests`, `SuccessfulRequestLatency`), API Gateway (`5XXError`, `Latency`).
   * *Prometheus:* Scrape metrics từ Linux `node_exporter`, `cadvisor`, `postgres_exporter`, và custom metrics từ `recon-guard` (`/metrics`).
2. **Logging (Nhật ký tập trung & Bảo mật):**
   * Toàn bộ Lambda và ECS xuất log JSON có cấu trúc, bắt buộc chứa `contact_id`, `correlation_id`, `trace_id`, `service`, `env`.
   * *PII Sanitizer Middleware:* Tự động che giấu (mask) các chuỗi $16$ chữ số thẻ hoặc mã PIN (`"pin": "****"`) ngay trước khi ghi log.
   * Tập trung về **CloudWatch Logs** và chuyển tiếp sang **Grafana Loki** qua Grafana Alloy để truy vấn nhanh bằng LogQL.
3. **Distributed Tracing (Truy vết phân tán):**
   * Sử dụng **OpenTelemetry SDK** gắn chuẩn W3C `traceparent` header từ lúc cuộc gọi vào IVR $\rightarrow$ API Gateway $\rightarrow$ Lambda $\rightarrow$ SQS message attributes $\rightarrow$ ECS Adapter $\rightarrow$ PostgreSQL query. Hiển thị trực quan trên **Grafana Tempo** để nhìn thấy chính xác từng mili-giây bị nghẽn ở bước nào.

### 12.2. Chiến lược Alerting chống Alert Fatigue
* **Không cảnh báo theo ngưỡng tĩnh đơn thuần (ví dụ CPU $> 80\%$ lúc 3h sáng khi chạy batch).**
* Áp dụng **Multi-Window, Multi-Burn-Rate Alerts** theo sách SRE của Google:
  * *Page Alert (Gọi điện On-Call 24x7):* Tiêu thụ **$2\%$ Error Budget trong $1$ giờ** VÀ **tốc độ đốt duy trì trong $5$ phút gần nhất** (chứng minh sự cố đang diễn ra thật, không phải nhiễu tức thời).
  * *Ticket Alert (Tạo JIRA/ServiceNow):* Tiêu thụ **$5\%$ Error Budget trong $6$ giờ** (cảnh báo suy giảm hiệu năng âm ỉ).

### 12.3. Thiết kế 3 bộ Dashboard chiến lược
1. **Dashboard 1 — SRE Golden Signals & SLO Command Center:** Hiển thị tỷ lệ Availability theo thời gian thực, Error Budget còn lại ($\%$), biểu đồ burn-rate, $\text{p50}/\text{p95}/\text{p99}$ latency và tỷ lệ lỗi 4xx/5xx theo từng endpoint.
2. **Dashboard 2 — Contact Centre & Reconciliation Business Health (QlikSense KPI Mirror):** Hiển thị số cuộc gọi đồng thời theo từng nhánh IVR, tỷ lệ xác thực thành công, độ trễ đối soát (`recon_lag_seconds`), và số giao dịch được tự động hàn gắn.
3. **Dashboard 3 — Deep Infrastructure, Linux & Database:** Lambda concurrent executions & cold starts, DynamoDB RCU/WCU & throttling, ECS CPU/Memory, Linux TCP socket states (`ESTABLISHED`, `TIME_WAIT`), và PostgreSQL connection pool usage.

---

## 13. SECURITY & COMPLIANCE (ASSURANCE CHAPTER ALIGNMENT)

Phần này giải quyết trực diện đoạn mô tả **Assurance Chapter / Cloud Security Engineer** trong JD của ANZ Bank:

### 13.1. Threat Model (Mô hình hóa mối đe dọa — STRIDE)
* **Spoofing (Giả mạo danh tính):** Kẻ tấn công giả mạo request từ Amazon Connect gọi vào Backend API. $\rightarrow$ *Giảm thiểu:* API Gateway yêu cầu xác thực kết hợp **IAM SigV4 / Custom JWT Authorizer** và giới hạn chỉ nhận traffic từ VPC Endpoint / Connect ARN hợp lệ.
* **Tampering (Sửa đổi dữ liệu):** Thay đổi nội dung giao dịch hoặc số tiền trong quá trình đối soát. $\rightarrow$ *Giảm thiểu:* Bắt buộc **mTLS** giữa các service nội bộ, kiểm tra chữ ký HMAC-SHA256 của payload sự kiện CTR.
* **Information Disclosure (Rò rỉ dữ liệu nhạy cảm PCI-DSS/PII):** Lộ số thẻ, mã PIN của khách hàng trong log hoặc trên ổ đĩa. $\rightarrow$ *Giảm thiểu:* PII Redaction filter ở tầng ứng dụng, mã hóa **KMS CMK** toàn bộ dữ liệu nghỉ (At Rest), chặn S3 Public Access ở cấp độ toàn tài khoản.
* **Denial of Service (Từ chối dịch vụ):** Bắn hàng nghìn request giả mạo làm cạn kiệt Lambda concurrency. $\rightarrow$ *Giảm thiểu:* **AWS WAF** với Rate-based Rules (chặn IP vượt $100\text{ req/5 phút}$), Redis Token Bucket Rate Limiter theo từng `CustomerID`, và tách biệt Reserved Concurrency.

### 13.2. Các lớp kiểm soát bảo mật thực thi trong Project
1. **IAM Zero-Trust & Permission Boundaries:** Mọi IAM Role do Terraform tạo ra đều phải gắn `permissions_boundary = aws_iam_policy.assurance_boundary.arn` (cấm tạo user mới, cấm tắt CloudTrail, cấm sửa KMS key policy).
2. **Secrets Management:** Không bao giờ lưu password database hay mTLS private key trong biến môi trường Lambda/ECS dạng plaintext; nạp động lúc khởi động từ **AWS Secrets Manager** có bật xoay vòng tự động mỗi $30$ ngày.
3. **OS & Container Hardening:** Golden AMI tắt hoàn toàn SSH port 22 (truy cập quản trị chỉ qua **AWS SSM Session Manager** có ghi lại toàn bộ session command vào S3 Audit Bucket); container chạy non-root và read-only filesystem.
4. **Continuous Security Posture (`sec-posture-auditor`):** Công cụ Python tự động quét $15\text{ phút/lần}$ và xuất báo cáo tuân thủ định dạng JSON/Markdown cho Assurance Chapter.

---

## 14. PERFORMANCE ENGINEERING & LOAD TESTING

### 14.1. Kịch bản kiểm thử hiệu năng (Sử dụng `k6` + `connect-load-chaos`)
1. **Baseline Load Test ($30\text{ phút}$):** Giả lập tải chuẩn **$450\text{ RPS}$** ($120$ cuộc gọi đồng thời) để thiết lập đường cơ sở (baseline) cho latency $\text{p50}/\text{p95}/\text{p99}$, Lambda duration và mức sử dụng tài nguyên.
2. **Spike Test — RBA Rate Announcement Simulation ($15\text{ phút}$):** Tăng đột ngột lưu lượng từ **$450\text{ RPS}$ lên $2,250\text{ RPS}$ (gấp $5$ lần) trong vòng $30$ giây**, duy trì $10$ phút rồi giảm về bình thường. Đánh giá tốc độ phản ứng của Lambda Concurrency, DynamoDB On-Demand adaptive capacity và ECS Auto Scaling.
3. **Stress Test — Tìm điểm gãy (Breakpoint Analysis):** Tăng dần tải thêm $300\text{ RPS}$ mỗi $2$ phút cho đến khi hệ thống bắt đầu phát sinh HTTP 5xx hoặc vượt ngưỡng $1.5\text{s}$ latency. Mục tiêu: xác định chính xác thành phần nào vỡ trước (Lambda concurrency, NAT Gateway SNAT ports, hay PostgreSQL `max_connections`).
4. **Soak Test — Kiểm tra rò rỉ tài nguyên ($6 - 12\text{ giờ}$):** Chạy tải ổn định ở mức $70\%$ công suất đỉnh trong nhiều giờ liên tục, theo dõi biểu đồ RSS Memory, số lượng File Descriptors (`lsof`) và Go Goroutines để phát hiện memory/connection leak.

### 14.2. Phân tích Bottleneck chuyên sâu
* Nếu `Core Banking Adapter` tăng CPU đột biến dưới tải cao: dùng `perf top -p <PID>` hoặc Go `pprof` (`go tool pprof http://localhost:6060/debug/pprof/profile`) để tìm hàm tốn CPU nhất (ví dụ: parse JSON lặp lại hoặc khởi tạo TLS handshake mới thay vì tái sử dụng HTTP transport pool).

---

## 15. FAILURE INJECTION & CHAOS ENGINEERING

Đây là phần biến project từ mức "biết dùng công cụ" lên mức **Senior SRE thực chiến**. Bạn sẽ triển khai **$10$ kịch bản tiêm lỗi thực tế** (dùng **AWS Fault Injection Service (FIS)**, **`tc/netem`**, **`stress-ng`**, và **Toxiproxy**):

| # | Kịch bản lỗi (Failure Scenario) | Cách tiêm lỗi (Injection) | Hành vi kỳ vọng của hệ thống | Cơ chế phát hiện & Troubleshooting | Cách khắc phục & Phòng ngừa |
| :- | :--- | :--- | :--- | :--- | :--- |
| **1** | **Lambda Throttling & Cold Start Storm** | Hạ Reserved Concurrency của `IVR-Auth` xuống $5$ trong khi bắn tải $300\text{ RPS}$. | API Gateway trả về `429/503`; IVR chuyển sang nhánh fallback thông báo chờ mà không rớt cuộc gọi. | CloudWatch metric `Throttles > 0`; Alertmanager bắn cảnh báo burn-rate. | Tăng Reserved Concurrency + bật Provisioned Concurrency; thêm client-side backoff với jitter. |
| **2** | **DynamoDB Hot Partition & Throttling** | Bắn $1,500\text{ write/s}$ vào cùng một `PartitionKey` (ví dụ sự cố toàn hệ thống khiến mọi cuộc gọi ghi vào 1 bản ghi chung). | DynamoDB báo `ProvisionedThroughputExceededException`; `recon-guard` đẩy event sang SQS DLQ. | CloudWatch `WriteThrottleEvents`; trace trên Tempo cho thấy span DynamoDB mất $> 1.2\text{s}$. | Thiết kế lại Partition Key dùng **Write Sharding** (`CUSTOMER#ID#0..9`) để phân tán tải đều. |
| **3** | **Core Banking High Latency ($5\text{s}$ Delay)** | Dùng `Toxiproxy` hoặc `tc netem delay 5000ms` chặn trước cổng PostgreSQL Core Ledger. | Circuit Breaker trong Adapter mở (Open) sau $5$ lỗi liên tiếp; IVR chuyển sang Graceful Degradation ($< 1.5\text{s}$). | Grafana hiển thị `circuit_breaker_state == OPEN` và spike ở SQS `ApproximateNumberOfMessagesVisible`. | Tinh chỉnh timeout chặt chẽ ($1.2\text{s}$), đảm bảo `recon-guard` tự động xử lý hết backlog khi Core hồi phục. |
| **4** | **Linux File Descriptor Exhaustion** | Giới hạn `LimitNOFILE=128` trên dịch vụ Linux Adapter và mở $300$ kết nối đồng thời. | Adapter từ chối kết nối mới (`EMFILE`), ALB đánh dấu node `Unhealthy` và chuyển traffic sang node AZ khác. | ALB `UnHealthyHostCount` tăng; SSH/SSM vào node chạy `lsof -p <PID>` và `journalctl -u adapter`. | Tăng `LimitNOFILE=65535` trong systemd unit và giới hạn `MaxIdleConnsPerHost` trong code. |
| **5** | **CPU Saturation trên Linux Bridge** | Chạy `stress-ng --cpu 4 --timeout 300s` trên EC2 node chạy Adapter. | Latency API tăng vọt nhưng không sập; ECS/ASG tự động scale thêm instance/task mới. | `top`, `vmstat 1` (cột `r` $>$ số vCPU, `us` $\sim 100\%$), Prometheus `node_cpu_seconds_total`. | Tách biệt workload nặng sang node riêng; tối ưu thuật toán serialize và bật Auto Scaling sớm ở ngưỡng CPU $60\%$. |
| **6** | **Network Packet Loss & Jitter (CTI/Voice)** | Chạy `tc qdisc add dev eth0 root netem loss 8% delay 120ms 40ms`. | Gói tin TCP bị mất và truyền lại; độ trễ màn hình CTI tăng nhưng phiên làm việc không đứt. | `ss -ti` (thấy `retrans` tăng cao), `tcpdump` bắt gói tin TCP Dup ACK / Retransmission. | Tinh chỉnh TCP congestion control (`bbr`), thiết lập retry idempotent cho CTI WebSocket events. |
| **7** | **DNS Resolution Failure (VPC PrivateLink)** | Chặn UDP/TCP port 53 trong Security Group của ECS Task bằng Terraform drift test. | Lambda/ECS không phân giải được tên miền `dynamodb.ap-southeast-2.amazonaws.com` và báo `Temporary failure in name resolution`. | Logs báo lỗi DNS lookup; kiểm tra bằng `dig` và VPC Flow Logs thấy gói tin port 53 bị `REJECT`. | Sửa Security Group egress cho phép port 53 tới VPC DNS Resolver (`10.0.0.2`); `sec-posture-auditor` chặn thay đổi SG trái phép. |
| **8** | **Expired mTLS Certificate** | Thay thế chứng chỉ mTLS trên Core Banking Adapter bằng một certificate có thời hạn `1 minute`. | Mọi giao dịch xuống Core Banking thất bại tức thì với lỗi `x509: certificate has expired`. | Alert SEV1 kích hoạt; `openssl s_client` xác nhận thời hạn cert; Grafana hiển thị $100\%$ lỗi TLS handshake. | Tự động hóa xoay vòng cert bằng AWS ACM Private CA / Secrets Manager và thêm alert cảnh báo trước khi cert hết hạn $30$ ngày. |
| **9** | **Bad Canary Deployment (Logic Bug)** | Deploy phiên bản Lambda mới cố tình trả về HTTP `500` cho $15\%$ request xác thực PIN. | CodeDeploy phát hiện CloudWatch Alarm `CanaryErrorRateHigh` kích hoạt trong $2$ phút và tự rollback về version cũ. | Pipeline CI/CD báo trạng thái `RolledBack`; ServiceNow tự tạo ticket sự cố tự động. | Bổ sung unit/integration test cho nhánh xác thực PIN và giữ nguyên cơ chế Canary $10\%$ traffic shift. |
| **10** | **Availability Zone Isolation (AZ Failure)** | Dùng AWS FIS ngắt kết nối toàn bộ subnet thuộc `ap-southeast-2a`. | API Gateway, Lambda, ALB và DynamoDB tự động định tuyến toàn bộ lưu lượng sang `2b` và `2c` trong $< 30\text{ giây}$. | CloudWatch ghi nhận sụt giảm traffic ở `2a` và tăng tương ứng ở `2b/2c`; tổng Error Rate $< 0.05\%$. | Duy trì tối thiểu $2 - 3\text{ AZs}$ cho mọi tài nguyên và đảm bảo năng lực dự phòng (over-provisioning $35\%$) để $2\text{ AZ}$ gánh được tải của $3\text{ AZ}$. |

---

## 16. TESTING STRATEGY

### 16.1. Chiến lược kiểm thử toàn diện (Software + Infrastructure)
1. **Unit Testing (`pytest` & `go test`):**
   * Kiểm thử logic của `recon-guard` (xử lý trùng lặp idempotency, tính toán sai lệch giao dịch), `sec-posture-auditor` (mock AWS API bằng `moto`), và các Lambda handlers.
   * *Mục tiêu Coverage:* **$\ge 85\%$** cho core business/reconciliation logic và **$\ge 80\%$** cho các tool SRE.
2. **Infrastructure Static & Policy Testing:**
   * `terraform validate`, `tflint`, `Checkov` và `tfsec` kiểm tra toàn bộ mã IaC trước khi apply.
3. **Infrastructure Integration Testing (`Terratest` bằng Go):**
   * Viết test bằng Go tự động `terraform apply` một module cô lập (ví dụ `serverless-contact-api`) lên môi trường `dev`, gọi HTTP request kiểm tra API Gateway + Lambda + DynamoDB hoạt động thật, sau đó tự động `terraform destroy`.
4. **Server / AMI Configuration Testing (`Goss`):**
   * Sau khi Packer build xong Golden AMI, chạy `goss validate` để xác minh port 22 đã đóng, `sshd_config` đạt chuẩn, `otel-collector` service đang chạy và `LimitNOFILE` đã đặt đúng `65535`.
5. **End-to-End, Smoke, Resilience & DR Testing:**
   * Chạy bộ Smoke Test tự động sau mỗi lần Canary deployment; chạy Chaos GameDay hàng tuần và DR Failover Drill hàng tháng.

### 16.2. Giới hạn của Test Coverage Metrics (Góc nhìn Principal Engineer)
Đạt $90\%$ Unit Test Coverage **không** đảm bảo hệ thống không sập trên Production. Unit test chỉ chứng minh logic hàm đúng với giả định đầu vào, nhưng **mù hoàn toàn** trước các lỗi phân tán như: giới hạn IAM permission trên AWS thật, hết socket ephemeral trên Linux, timeout $8$ giây của Amazon Connect, hay deadlock dưới tải đồng thời cao. Do đó, Unit Test phải luôn đi kèm **Integration Test (Terratest)**, **Load Test (k6)** và **Chaos Engineering**.

---

## 17. CLOUD ARCHITECTURE (AWS) & COST ESTIMATION

### 17.1. Lựa chọn Cloud Provider & Dịch vụ tương ứng
* **Cloud Provider chính:** **AWS** (khớp $100\%$ với JD của ANZ Bank: *AWS Connect, Lambda, DynamoDB, S3, CloudWatch, IAM, CloudFormation*).
* **Regions:** `ap-southeast-2` (Sydney — Production Primary) và `ap-southeast-4` (Melbourne — DR Warm Standby).

| Thành phần kiến trúc | Dịch vụ AWS sử dụng | Lý do lựa chọn & Tối ưu |
| :--- | :--- | :--- |
| **Networking** | VPC, Subnets ($3\text{ AZs}$), VPC Endpoints (PrivateLink), Route 53, AWS WAF | Cô lập hoàn toàn traffic nội bộ khỏi Internet công cộng; tiết kiệm phí NAT Gateway bằng Gateway Endpoints cho S3/DynamoDB. |
| **Contact Centre & Compute** | Amazon Connect (Flow/CTR architecture), API Gateway, AWS Lambda (ARM64), ECS Fargate (ARM64), EC2 (`t4g.small` Linux Bridge) | Kết hợp kiến trúc Serverless đúng chuẩn JD với Linux/Container compute để thực hành OS & Networking sâu. |
| **Data & Messaging** | DynamoDB Global Tables, ElastiCache Redis, RDS PostgreSQL (Mock Core Ledger), EventBridge, SQS + DLQ, S3 | DynamoDB đạt độ trễ $< 15\text{ms}$ cho session tổng đài; SQS + DLQ đảm bảo không bao giờ mất sự kiện đối soát. |
| **Security & Governance** | IAM (Permission Boundaries), KMS CMK, Secrets Manager, AWS CloudTrail, AWS Config, SSM Session Manager | Đáp ứng tiêu chuẩn Assurance Chapter & ngân hàng Úc (APRA CPS 234). |
| **Observability & Release** | CloudWatch (Alarms, Metric Streams, Logs), CodeDeploy (Canary), AWS FIS (Chaos) | Native integration sâu với Lambda/Connect, xuất metric sang Grafana stack. |

### 17.2. Chiến lược Môi trường (Production vs. Dev/Staging)
* **Dev / Local Loop:** Sử dụng **LocalStack** chạy bằng Docker Compose trên máy cá nhân để phát triển Lambda, DynamoDB, SQS, S3 hoàn toàn miễn phí ($\$0$).
* **Staging & Production Simulation trên AWS:** Quản lý qua Terraform workspaces (`staging` và `prod`), tách biệt hoàn toàn bằng prefix tài nguyên, KMS key riêng và IAM Permission Boundary riêng.

### 17.3. Dự toán chi phí (Cost Estimation — Tối ưu cho ngân sách cá nhân)
* **Chế độ Lab Tích cực (Chạy thử nghiệm $3 - 4\text{ giờ/ngày}$, tự động `terraform destroy` hoặc scale về $0$ ngoài giờ học):**
  * API Gateway + Lambda + DynamoDB + SQS + S3 + KMS: **$\sim \$3 - \$5 / \text{tháng}$** (nằm phần lớn trong AWS Free Tier / Pay-per-use).
  * EC2 `t4g.small` (Linux Bridge + Grafana/Prometheus) & ECS Fargate (chạy $4\text{h/ngày}$): **$\sim \$8 - \$12 / \text{tháng}$**.
  * NAT Gateway ($1\text{ AZ}$ khi lab, dùng VPC Endpoints thay thế tối đa): **$\sim \$12 - \$15 / \text{tháng}$**.
  * **Tổng chi phí thực tế khi thực hành thông minh:** **$\sim \$25 - \$35 / \text{tháng}$**. *(Lưu ý: Nếu chạy full 24/7 không tắt NAT Gateway và RDS thì chi phí khoảng $\sim \$110/\text{tháng}$ — do đó chúng ta sẽ viết sẵn script `make lab-up` và `make lab-down` bằng Terraform/AWS CLI).*

---

## 18. COST OPTIMIZATION (TỐI ƯU CHI PHÍ VẬN HÀNH)

1. **Chuyển đổi toàn bộ Compute sang ARM64 (AWS Graviton2):** Áp dụng `architectures = ["arm64"]` cho toàn bộ Lambda functions và ECS Fargate tasks $\rightarrow$ giảm ngay $20\%$ chi phí compute và cải thiện thời gian thực thi.
2. **Tối ưu chi phí mạng (NAT Gateway Elimination):** Traffic giữa Lambda/ECS và S3/DynamoDB chiếm $> 70\%$ lưu lượng nội bộ. Việc tạo **VPC Gateway Endpoints (miễn phí)** cho S3 và DynamoDB giúp tránh mất phí xử lý dữ liệu $\$0.045/\text{GB}$ qua NAT Gateway.
3. **Storage Lifecycle & Log Retention:**
   * CloudWatch Logs đặt retention `14 days` trên AWS (để tiết kiệm phí CloudWatch đắt đỏ) và stream sang S3 Glacier / Loki để lưu trữ dài hạn với chi phí rẻ hơn $85\%$.
   * Bật DynamoDB **TTL** tự động xóa các bản ghi session IVR tạm thời sau $24$ giờ.
4. **Trade-off giữa Cost, Performance và Reliability:**
   * *Ví dụ thực tế:* Trong Production thật tại ANZ Bank, ta triển khai **$3\text{ NAT Gateways}$ ở $3\text{ AZs}$** để đảm bảo AZ-independent HA (chi phí $\sim \$100/\text{tháng}$). Nhưng ở môi trường `staging` hoặc Lab cá nhân, ta đánh đổi một chút HA bằng cách dùng **$1\text{ NAT Gateway}$ duy nhất** (tiết kiệm $66\%$ chi phí mạng) và chỉ bật $3\text{ NAT Gateways}$ khi chạy bài test Chaos AZ Isolation. Giải thích được trade-off này trong buổi phỏng vấn sẽ ghi điểm tuyệt đối với Hiring Manager!

---

## 19. DEVOPS / SRE OPERATIONAL RUNBOOKS

Dưới đây là $2$ Runbook trọng yếu nhất làm chuẩn mẫu (tổng cộng $5$ Runbook được lưu trong thư mục `runbooks/` của repository):

### Runbook 01: `RB-001` — High IVR API Latency & Lambda Concurrency Throttling (`SEV1`)
* **Symptoms (Triệu chứng):**
  * Cảnh báo `IVRAuthSLOBurnRateCritical` kích hoạt.
  * Độ trễ $\text{p99}$ của endpoint `POST /v1/ivr/authenticate` vượt $1,500\text{ms}$ (tiến sát ngưỡng cắt $8,000\text{ms}$ của Amazon Connect).
  * Metric `AWS/Lambda -> Throttles` $> 0$ và `ConcurrentExecutions` chạm trần `ReservedConcurrentExecutions`.
* **Impact (Mức độ ảnh hưởng):** Khách hàng gọi tổng đài bị trễ xác thực hoặc bị chuyển sang hàng đợi tổng đài viên thủ công, tăng thời gian chờ cuộc gọi (AHT).
* **Tư duy Troubleshooting theo từng tầng (Layered Investigation Mindset):**
  1. *Tầng Edge (API Gateway):* Kiểm tra xem độ trễ nằm ở `IntegrationLatency` (do backend Lambda) hay `Latency` tổng (do mạng/WAF throttling).
  2. *Tầng Compute (Lambda):* Phân biệt giữa **Throttling** (hết concurrency $\rightarrow$ cần tăng quota/concurrency) và **High Duration** (code chạy chậm $\rightarrow$ nhìn vào Trace để biết chậm ở Redis, DynamoDB hay Core Banking).
  3. *Tầng Downstream (Redis / DynamoDB / Core Banking):* Kiểm tra `ThrottledRequests` của DynamoDB hoặc socket queue của Core Banking Adapter.
* **Commands & Inspection:**
  ```bash
  # 1. Kiểm tra cấu hình concurrency hiện tại và tình trạng throttle trong 15 phút qua
  aws lambda get-function-concurrency --function-name sc-prod-ivr-auth
  aws cloudwatch get-metric-statistics --namespace AWS/Lambda --metric-name Throttles \
    --dimensions Name=FunctionName,Value=sc-prod-ivr-auth \
    --start-time $(date -u -d '15 minutes ago' +%Y-%m-%dT%H:%M:%SZ) \
    --end-time $(date -u +%Y-%m-%dT%H:%M:%SZ) --period 60 --statistics Sum

  # 2. Truy vấn nhanh log lỗi và thời gian thực thi chậm nhất trên CloudWatch Logs
  aws logs filter-log-events --log-group-name /aws/lambda/sc-prod-ivr-auth \
    --filter-pattern '{ $.latency_ms > 1000 }' --limit 20
  ```
* **Mitigation (Giảm thiểu ngay lập tức — $< 3\text{ phút}$):**
  * Nếu do `Throttles`: Tăng khẩn cấp `ReservedConcurrentExecutions` từ `500` lên `1000` (hoặc tạm thời gỡ giới hạn để dùng chung pool của tài khoản).
  * Nếu do một deployment mới gây chậm: Kích hoạt rollback ngay lập tức (`aws deploy stop-deployment --deployment-id <ID> --auto-rollback-enabled`).
* **Recovery & Prevention:** Xác nhận $\text{p99}$ latency giảm về $< 180\text{ms}$ trong $10$ phút liên tục; cập nhật lại biến `reserved_concurrency` trong Terraform để tránh drift; bổ sung test tải Spike $5\times$ vào pipeline.

### Runbook 02: `RB-002` — Core Banking Linux Adapter High CPU & Socket/FD Exhaustion (`SEV2`)
* **Symptoms:** Cảnh báo `AdapterHighCPU` ($> 85\%$ trong $5$ phút) hoặc log xuất hiện `dial tcp: socket: too many open files` / `connection reset by peer`.
* **Impact:** Các giao dịch tự phục vụ (khóa thẻ, tra cứu số dư) thất bại; `recon-guard` ghi nhận lượng lớn giao dịch chuyển sang trạng thái chờ đối soát.
* **Tư duy Troubleshooting theo từng tầng:**
  1. *OS Resource Layer:* Kiểm tra CPU load average, memory swap, và số lượng file descriptors đang mở của tiến trình.
  2. *Network / Socket Layer:* Kiểm tra số lượng kết nối TCP ở từng trạng thái (`ESTABLISHED`, `SYN_RECV`, `TIME_WAIT`, `CLOSE_WAIT` — lưu ý `CLOSE_WAIT` cao chứng tỏ ứng dụng của chúng ta quên đóng socket sau khi bên kia đã đóng!).
  3. *Application Runtime Layer:* Lấy CPU profile (`pprof`) hoặc syscall trace (`strace`) để xem thread nào đang chiếm CPU.
* **Commands & Inspection:**
  ```bash
  # Kết nối vào Linux Bridge qua AWS SSM (Zero-SSH)
  aws ssm start-session --target <INSTANCE_ID>

  # Kiểm tra tổng quan OS & tiến trình
  uptime && vmstat 1 5
  PID=$(pgrep -f core-banking-adapter)
  cat /proc/$PID/limits | grep "Max open files"
  ls -1 /proc/$PID/fd | wc -l

  # Phân tích trạng thái TCP sockets
  ss -s
  ss -tanp | grep $PID | awk '{print $1}' | sort | uniq -c

  # Bắt mẫu CPU profile trong 15 giây (nếu bật pprof) hoặc xem top syscalls
  sudo strace -c -f -p $PID -e trace=network,file sleep 10
  ```
* **Mitigation:** Scale out thêm ECS Tasks / EC2 instances qua Auto Scaling Group; nếu có kết nối treo ở `CLOSE_WAIT` do memory/socket leak, thực hiện rolling restart từng task một (`aws ecs update-service --force-new-deployment`).
* **Prevention:** Cấu hình cứng `MaxIdleConns`, `MaxConnsPerHost` và `IdleConnTimeout` trong HTTP/DB client pool; đặt `LimitNOFILE=65535` trong systemd.

*(Các Runbook `RB-003: DynamoDB Throttling & Reconciliation Lag`, `RB-004: Expired mTLS Certificate / Auth Failure`, và `RB-005: Canary Rollback Failure & Region Failover` được tài liệu hóa đầy đủ theo cùng chuẩn này trong repository).*

---

## 20. PROJECT STRUCTURE & DOCUMENTATION

Cấu trúc GitHub Repository chuyên nghiệp (`southerncross-connect-sre`):

```text
southerncross-connect-sre/
├── README.md                          # Tổng quan kiến trúc, hướng dẫn chạy nhanh, badge CI/CD & SLO
├── Makefile                           # Lệnh chuẩn hóa: make lab-up, lab-down, test, chaos-run
├── docs/
│   ├── architecture/
│   │   ├── system-architecture.md     # Giải thích chi tiết 10 góc nhìn kiến trúc
│   │   ├── network-security.md        # Thiết kế VPC, PrivateLink, mTLS, IAM Boundaries
│   │   └── cost-estimation.md         # Bảng tính chi phí AWS & hướng dẫn tối ưu
│   ├── adr/                           # Architecture Decision Records
│   │   ├── ADR-001-serverless-plus-ecs-vs-eks.md
│   │   ├── ADR-002-dynamodb-single-table-and-idempotency.md
│   │   ├── ADR-003-multi-window-burn-rate-alerting.md
│   │   └── ADR-004-warm-standby-dr-melbourne.md
│   ├── incidents/
│   │   ├── INC-2026-001-core-banking-timeout-storm.md
│   │   └── POSTMORTEM-TEMPLATE.md     # Mẫu Blameless Postmortem chuẩn SRE
│   └── guides/
│       ├── deployment-guide.md
│       └── disaster-recovery-drill.md
├── runbooks/
│   ├── RB-001-ivr-api-latency-throttling.md
│   ├── RB-002-linux-adapter-socket-exhaustion.md
│   ├── RB-003-dynamodb-reconciliation-lag.md
│   ├── RB-004-mtls-certificate-expiry.md
│   └── RB-005-dr-regional-failover.md
├── infrastructure/
│   ├── terraform/
│   │   ├── bootstrap/                 # S3 State & DynamoDB Lock
│   │   ├── envs/
│   │   │   ├── staging/
│   │   │   └── prod/
│   │   └── modules/
│   │       ├── networking/            # VPC, Subnets, VPC Endpoints, Flow Logs
│   │       ├── iam-assurance/         # Least Privilege Roles & Permission Boundaries
│   │       ├── serverless-contact/    # API Gateway, Lambda, EventBridge, SQS
│   │       ├── core-bridge-ecs/       # ECS Fargate, ALB, EC2 Linux Bridge
│   │       ├── data-persistence/      # DynamoDB Global Tables, Redis, S3, KMS
│   │       └── observability/         # CloudWatch Alarms, Metric Streams
│   ├── cloudformation/
│   │   └── connect-flow-integration.yaml # Stack tích hợp Amazon Connect & SAM Canary
│   └── packer-ansible/
│       ├── golden-ami.pkr.hcl         # Build CIS Hardened Amazon Linux 2023 AMI
│       └── playbook-hardening.yml     # Cài đặt OTel, sysctl tuning, tắt SSH
├── applications/
│   ├── ivr-auth-lambda/               # Python 3.12 (ARM64) - Xác thực IVR & Rate Limiting
│   ├── connect-router-lambda/         # Python 3.12 - Định tuyến ACD & xử lý timeout 8s
│   └── core-banking-adapter/          # Python FastAPI - Circuit Breaker, mTLS, Conn Pool
├── tools/                             # Custom SRE & Security Engineering Tools
│   ├── recon-guard/                   # Go - Automated Financial & CTR Reconciliation Engine
│   ├── sec-posture-auditor/           # Python - Assurance Chapter Compliance & Drift Auditor
│   └── connect-load-chaos/            # Go - Connect CTR Event Generator & Chaos CLI
├── observability/
│   ├── otel-collector/config.yaml     # Thu thập & lọc PII trước khi đẩy sang Tempo/Loki
│   ├── prometheus/
│   │   ├── prometheus.yml
│   │   └── alert-rules-slo.yml        # Multi-window Burn-Rate Alerts
│   └── grafana/dashboards/            # JSON provisioning cho 3 Dashboard chiến lược
├── ci-cd/
│   └── .github/workflows/
│       ├── ci-validate-scan.yml       # Lint, Pytest, Go Test, Checkov, Trivy
│       ├── cd-canary-deploy.yml       # OIDC Auth, ServiceNow CR Gate, Canary Rollout
│       └── scheduled-drift-audit.yml  # Phát hiện Terraform & Security Drift mỗi 6h
├── load-testing/
│   └── k6/
│       ├── baseline-load.js
│       ├── rba-spike-test.js
│       └── soak-test.js
├── chaos-engineering/
│   ├── fis-experiments/               # JSON templates cho AWS Fault Injection Service
│   └── linux-netem-scripts/           # Scripts tiêm lỗi CPU, FD, Packet Loss, Latency
└── tests/
    ├── terratest/                     # Go integration tests cho Terraform modules
    └── smoke/                         # Post-deployment verification scripts
```

---

## 21. PROJECT DELIVERABLES & ACCEPTANCE CRITERIA

| Component | Technology | Purpose | Implementation | Acceptance Criteria (Tiêu chí nghiệm thu đo lường được) |
| :--- | :--- | :--- | :--- | :--- |
| **1. Secure Network & IAM Foundation** | Terraform, AWS VPC, PrivateLink, IAM Boundaries, KMS | Tạo vùng mạng cách ly và kiểm soát quyền Zero-Trust chuẩn Assurance Chapter | VPC $3\text{ AZs}$, Private/Isolated Subnets, VPC Endpoints cho S3/DDB/KMS, IAM Permission Boundary | `Checkov` đạt **$0$ lỗi High/Critical**; kiểm tra bằng AWS CLI chứng minh Lambda/ECS không có quyền tạo IAM User và truy cập DDB không đi qua NAT Gateway. |
| **2. Contact Centre & IVR Serverless API** | API Gateway, Lambda (ARM64), DynamoDB, Redis | Xử lý xác thực IVR, phân tuyến cuộc gọi và lưu trạng thái idempotent | $3$ Lambda services + Custom Authorizer + DynamoDB Global Table + Redis | Đạt tải **$450\text{ RPS}$** liên tục với **$\text{p99} < 180\text{ms}$**, **$0\%$ lỗi 5xx**; từ chối chính xác các request trùng `IdempotencyKey` mà không thực thi lại giao dịch. |
| **3. Core Banking Linux Adapter** | Docker (Distroless), ECS Fargate / EC2 Linux, FastAPI, mTLS | Cầu nối giao tiếp an toàn xuống Core Banking Ledger với Circuit Breaker | Multi-stage Docker image ($< 120\text{MB}$), chạy non-root, kết nối mTLS + Circuit Breaker | Khi chặn kết nối xuống Core DB, Circuit Breaker chuyển sang `OPEN` sau **$\le 5$ lỗi** và trả về fallback response trong **$< 50\text{ms}$** (không chờ timeout). |
| **4. Reconciliation Engine (`recon-guard`)** | Go, SQS, DynamoDB, PostgreSQL | Tự động phát hiện và tự sửa sai lệch dữ liệu giữa Contact Centre và Core Ledger | Worker pool Go tiêu thụ SQS + batch reconciler chạy mỗi $5\text{ phút}$ + Graceful Shutdown | Cố tình làm rớt $50$ bản ghi phản hồi từ Core DB; trong vòng **$< 60\text{ giây}$**, `recon-guard` tự động đối soát khớp **$100\%$ ($50/50$)** bản ghi và không tạo bản ghi trùng. |
| **5. Security Auditor (`sec-posture-auditor`)** | Python, Boto3, Pytest, Moto | Giám sát tuân thủ bảo mật liên tục & tự động thu hồi cấu hình sai | CLI/Daemon kiểm tra SG, IAM, KMS, PII logs; hỗ trợ cờ `--auto-remediate` | Khi mở thủ công port 22 `0.0.0.0/0` trên Security Group, tool phát hiện trong **$< 15\text{ phút}$**, tự động xóa rule vi phạm và xuất báo cáo JSON. |
| **6. Observability & SLO Alerting** | CloudWatch, OpenTelemetry, Prometheus, Grafana, Loki, Tempo | Giám sát toàn diện $3$ trụ cột và cảnh báo theo Error Budget Burn-Rate | OTel Collector lọc PII, truyền `ContactId` + `trace_id` xuyên suốt $5$ dịch vụ; $3$ Grafana Dashboards | Click vào $1$ `ContactId` trên Grafana Loki có thể mở ngay **$1$ chuỗi Distributed Trace hoàn chỉnh** trên Tempo từ API Gateway đến PostgreSQL; PII thẻ tín dụng bị mask `****`. |
| **7. Progressive CI/CD Pipeline** | GitHub Actions, CodeDeploy, Trivy, Checkov | Tự động hóa kiểm thử, quét bảo mật và triển khai Canary tự rollback | Workflow dùng AWS OIDC, chạy Canary $10\% \rightarrow 50\% \rightarrow 100\%$ kèm Smoke Test | Deploy phiên bản chứa lỗi 500 giả lập $\rightarrow$ hệ thống tự động phát hiện qua CloudWatch Alarm và **rollback về bản ổn định trong $< 60\text{ giây}$**. |
| **8. Chaos & Runbook Validation** | AWS FIS, `tc/netem`, `stress-ng`, k6 | Kiểm chứng khả năng chịu lỗi thực tế và quy trình trực 24x7 On-Call | Thực thi thành công $10$ kịch bản tiêm lỗi và hoàn thiện $5$ Runbooks + $2$ Postmortems | Hoàn thành trọn vẹn bài diễn tập mất $1\text{ AZ}$ (`ap-southeast-2a`) và bài test tiêm độ trễ $5\text{s}$ mà hệ thống vẫn giữ được **$\text{Availability} \ge 99.95\%$**. |

---

## 22. DIFFICULTY CALIBRATION & INTERVIEW PREPARATION

### 22.1. Tại sao Project này khó hơn JD $30 - 50\%$?
* **JD yêu cầu:** Vận hành AWS Connect/Lambda/DynamoDB, viết Terraform/CloudFormation, biết CloudWatch và xử lý sự cố.
* **Project nâng tầm (+40%):** Thay vì chỉ dùng dịch vụ có sẵn, bạn **tự lập trình hệ thống đối soát tài chính bằng Go (`recon-guard`)** và **công cụ kiểm toán bảo mật bằng Python (`sec-posture-auditor`)**; bạn **tự xử lý các bài toán Linux Kernel / TCP Socket / mTLS** ở tầng Adapter; và bạn áp dụng **Multi-Window Burn-Rate SLOs + OpenTelemetry + Chaos Engineering** — đây là những kỹ năng của một Senior SRE / Platform Engineer thực thụ tại Big Tech và ngân hàng lớn.

### 22.2. Bài kiểm tra kỹ thuật thực hành (Technical Break-Fix Challenges)
Sau khi hoàn thành project, bạn hãy tự kiểm tra năng lực qua $6$ thử thách giới hạn thời gian (mỗi bài $30\text{ phút}$):

1. **Challenge 1 (Mystery Latency):** Cấu hình ẩn `tcp_tw_reuse=0` và giảm ephemeral port range trên Linux Adapter, sau đó chạy k6 $800\text{ RPS}$. Tìm nguyên nhân gây nghẽn mạng chỉ bằng công cụ Linux CLI trong $< 15\text{ phút}$.
2. **Challenge 2 (Silent Data Divergence):** Tắt `recon-guard`, tiêm $10\%$ packet loss vào kết nối DB trong $2\text{ phút}$, sau đó bật lại `recon-guard` và viết truy vấn SQL/DynamoDB chứng minh $0$ giao dịch bị thất lạc.
3. **Challenge 3 (IAM Permission Boundary Trap):** Tạo một Lambda function mới cần đọc Secrets Manager nhưng bị `AccessDenied` dù Identity Policy đã cấp quyền `secretsmanager:GetSecretValue`. Tìm ra nguyên nhân nằm ở `PermissionsBoundary` và sửa đúng chuẩn Least Privilege.
4. **Challenge 4 (Poison Pill Message in SQS):** Đẩy một message JSON bị hỏng cấu trúc vào SQS queue khiến worker bị crash liên tục. Cấu hình `maxReceiveCount` và DLQ Redrive Policy để cô lập poison pill mà không làm tắc nghẽn các giao dịch hợp lệ phía sau.
5. **Challenge 5 (Canary Stuck):** Tạo một CloudWatch Alarm bị kẹt ở trạng thái `INSUFFICIENT_DATA` khiến CodeDeploy Canary không thể hoàn tất. Chẩn đoán cấu hình `TreatMissingData` của alarm.
6. **Challenge 6 (Cost Spike Investigation):** Mô phỏng hóa đơn NAT Gateway tăng vọt do lưu lượng S3/DynamoDB đi vòng ra Internet; chẩn đoán qua VPC Flow Logs và tối ưu bằng VPC Gateway Endpoints.

### 22.3. Bộ câu hỏi phỏng vấn phân cấp (Junior $\rightarrow$ Mid $\rightarrow$ Senior/Principal)

* **Cấp độ Junior / Mid-Level:**
  1. *Sự khác biệt giữa SLI, SLO và SLA là gì? Hãy lấy ví dụ cụ thể cho một API xác thực tổng đài IVR.*
  2. *Tại sao chúng ta cần DynamoDB Lock Table khi dùng S3 làm Terraform Remote State? Điều gì xảy ra nếu $2$ pipeline chạy `terraform apply` cùng lúc mà không có lock?*
  3. *Giải thích sự khác nhau giữa Security Group và Network ACL (NACL) trong AWS VPC. Khi nào bạn dùng cả hai?*
  4. *Một Pod/Container báo trạng thái `OOMKilled` (Exit Code 137). Quy trình bạn điều tra nguyên nhân là gì?*
* **Cấp độ Senior SRE / ANZ Bank Focus:**
  5. *(Tình huống thực tế)* *"Hệ thống Contact Centre báo lỗi tăng vọt HTTP 504 từ API Gateway lúc 10h sáng thứ Hai. CloudWatch cho thấy Lambda duration tăng từ $120\text{ms}$ lên $7.9\text{s}$, nhưng CPU của DynamoDB và Core Banking DB đều rất thấp ($< 20\%$). Bạn sẽ kiểm tra những gì tiếp theo?"*
     * *Gợi ý trả lời chuẩn Senior:* Kiểm tra **Connection Pool exhaustion** trên Core Banking Adapter, **SNAT port exhaustion** trên NAT Gateway, hoặc **Lock Contention** ở tầng ứng dụng/database (nhiều thread chờ cùng 1 row lock nên CPU DB thấp nhưng thời gian chờ khóa cực cao). Dùng Distributed Trace (Tempo) để nhìn ngay span nào chiếm $7.8\text{s}$!
  6. *"Làm thế nào bạn thiết kế cơ chế Idempotency cho một giao dịch chuyển tiền hoặc khóa thẻ qua API để đảm bảo nếu client retry $3$ lần do mạng chập chờn thì hệ thống chỉ thực thi đúng $1$ lần?"*
     * *Gợi ý:* Sử dụng `Idempotency-Key` (UUIDv4) kết hợp cơ chế **Conditional Write (`attribute_not_exists(pk)`)** của DynamoDB với trạng thái `IN_PROGRESS` (kèm TTL ngắn) $\rightarrow$ thực thi Core Banking $\rightarrow$ cập nhật `COMPLETED` và lưu cache response để trả lại cho các lần retry sau.
  7. *"Đội Security (Assurance Chapter) yêu cầu đảm bảo không một developer nào có thể vô tình deploy một tài nguyên AWS vi phạm chuẩn bảo mật (ví dụ S3 public hoặc không mã hóa KMS), nhưng vẫn không được làm chậm tốc độ release của đội Product. Bạn thiết kế hệ thống kiểm soát đa tầng (Defense-in-Depth) như thế nào?"*
     * *Gợi ý:* Kết hợp $3$ tầng: (1) **Preventive** tại CI bằng `Checkov/OPA` + trên AWS bằng **IAM Permission Boundaries & SCPs** (chặn ngay từ lúc tạo); (2) **Detective** bằng `sec-posture-auditor` & AWS Config; (3) **Corrective** bằng auto-remediation tự thu hồi rule vi phạm.
  8. *"So sánh ưu và nhược điểm giữa việc đặt cảnh báo On-Call dựa trên ngưỡng tĩnh (ví dụ: Error Rate $> 1\%$ trong $5\text{ phút}$) và Multi-Window Burn-Rate Alerting. Tại sao các đội SRE lớn chuyển sang Burn-Rate?"*

---

## 23. PROJECT EXECUTION PLAN (LỘ TRÌNH TRIỂN KHAI 7 MILESTONES)

Mỗi milestone được thiết kế để hoàn thành trọn vẹn một lớp năng lực trong khoảng $3 - 5$ ngày thực hành tập trung (tổng thời gian $\sim 4$ tuần).

### Milestone 1: Secure Cloud Foundation & IaC Backbone
* **Objective:** Xây dựng hạ tầng mạng VPC Multi-AZ, IAM Permission Boundaries, KMS Encryption và quy trình Terraform Remote State chuẩn Enterprise.
* **Prerequisites:** Tài khoản AWS, cài đặt Terraform $\ge 1.8$, AWS CLI v2, Checkov, TFLint.
* **Technical Concepts:** CIDR subnetting (Public/Private/Isolated), VPC Endpoints (PrivateLink), IAM Policy Evaluation Logic, Permission Boundaries, KMS Key Policies.
* **Tasks:**
  1. Viết script `bootstrap` tạo S3 State Bucket, DynamoDB Lock Table và KMS Master Key.
  2. Xây dựng $2$ Terraform modules: `networking` (VPC $3\text{ AZs}$, Subnets, VPC Endpoints, VPC Flow Logs) và `iam-assurance` (Permission Boundaries, Base Execution Roles).
  3. Tích hợp `Checkov` và `tflint` vào pre-commit hook.
* **Expected Output:** Hạ tầng mạng và bảo mật được tạo hoàn toàn bằng Terraform; $0$ lỗi Checkov High/Critical.
* **Testing:** Chạy `Terratest` kiểm tra Subnet routing table và xác minh VPC Endpoint hoạt động.
* **Acceptance Criteria:** Tạo thử một IAM Role mới gắn `assurance_boundary` và chứng minh Role này bị từ chối khi gọi `iam:CreateUser` hoặc `cloudtrail:StopLogging`.
* **Common Mistakes:** Quên bật `private_dns_enabled = true` trên VPC Interface Endpoints khiến SDK vẫn phân giải ra IP public; tạo $3\text{ NAT Gateways}$ ngay từ đầu gây tốn phí khi chưa chạy bài test HA.
* **Troubleshooting Exercise:** Cố tình xóa route tới VPC Gateway Endpoint của S3 trong Private Route Table và quan sát lỗi timeout khi gọi `aws s3 ls` từ bên trong VPC.

### Milestone 2: Serverless Contact Centre & Idempotent API Tier
* **Objective:** Triển khai tầng xử lý sự kiện tổng đài (`IVR Auth`, `Connect Flow Router`, `CTI Events`) bằng API Gateway, Lambda (ARM64), DynamoDB và Redis.
* **Prerequisites:** Hoàn thành Milestone 1; Python 3.12, LocalStack.
* **Technical Concepts:** Amazon Connect $8$-second execution budget, DynamoDB Single-Table Design, Conditional Writes cho Idempotency, API Gateway Custom Authorizer.
* **Tasks:**
  1. Viết code $2$ Lambda functions (`ivr-auth-lambda` và `connect-router-lambda`) với structured JSON logging và PII masking.
  2. Xây dựng Terraform module `serverless-contact` và CloudFormation stack tích hợp Connect event subscription.
  3. Triển khai ElastiCache Redis (hoặc Redis container trên Bridge node để tiết kiệm chi phí) cho Rate Limiting.
* **Expected Output:** Bộ API hoạt động hoàn chỉnh, hỗ trợ xác thực token, kiểm tra rate limit và xử lý idempotency.
* **Testing:** Chạy `pytest` với `moto` đạt $\ge 85\%$ coverage; gửi đồng thời $20$ request có cùng `Idempotency-Key` và xác minh chỉ có $1$ giao dịch được ghi nhận.
* **Acceptance Criteria:** Thời gian phản hồi $\text{p99}$ của API Auth $< 150\text{ms}$; giả lập Core Banking chậm $3\text{ giây}$ thì `connect-router-lambda` tự ngắt ở $1.5\text{s}$ và trả về payload Graceful Degradation.
* **Common Mistakes:** Khởi tạo boto3 client hoặc kết nối Redis bên trong `lambda_handler` thay vì global scope (làm mất khả năng tái sử dụng kết nối giữa các lần invoke ấm).
* **Troubleshooting Exercise:** Giảm memory của Lambda xuống `128MB` và quan sát sự gia tăng đột biến của thời gian thực thi (do CPU của Lambda tỷ lệ thuận với Memory được cấp phát!).

### Milestone 3: Linux Core Banking Adapter & Custom Go/Python Tooling
* **Objective:** Đóng gói golden AMI bằng Packer/Ansible, triển khai `Core Banking Adapter` trên ECS Fargate/EC2 Linux, và hoàn thiện $2$ công cụ **`recon-guard` (Go)** & **`sec-posture-auditor` (Python)**.
* **Prerequisites:** Hoàn thành Milestone 2; Docker, Go 1.22+, Packer, Ansible.
* **Technical Concepts:** Multi-stage Distroless Docker builds, mTLS handshake, Circuit Breaker pattern, Go Goroutines & Graceful Shutdown, Linux `systemd` & `sysctl` tuning.
* **Tasks:**
  1. Dùng Packer + Ansible build Golden AMI hardened (tắt SSH, bật SSM, tinh chỉnh `fs.file-max` và `net.ipv4.tcp_tw_reuse`).
  2. Viết `Core Banking Adapter` (FastAPI) kết nối mTLS tới PostgreSQL Mock Core Ledger.
  3. Lập trình `recon-guard` bằng Go đọc từ SQS và đối soát định kỳ với PostgreSQL; lập trình `sec-posture-auditor` bằng Python.
* **Expected Output:** Hệ thống xử lý trọn vẹn luồng giao dịch từ IVR $\rightarrow$ Adapter $\rightarrow$ PostgreSQL và tự động đối soát bất đồng bộ qua Go worker.
* **Testing:** Chạy `go test -race ./...` cho `recon-guard` (kiểm tra race condition) và `goss` validate trên Golden AMI.
* **Acceptance Criteria:** Ngắt kết nối PostgreSQL trong $1\text{ phút}$ khi đang bắn tải; khi bật lại DB, `recon-guard` tự động hàn gắn $100\%$ giao dịch bị treo mà không trùng lặp; `sec-posture-auditor` phát hiện và thu hồi thành công Security Group mở `0.0.0.0/0`.
* **Common Mistakes:** Không truyền context timeout vào các truy vấn SQL/HTTP trong Go khiến goroutine bị treo vĩnh viễn (goroutine leak) khi downstream không phản hồi.
* **Troubleshooting Exercise:** Thực hành bài lab giảm `LimitNOFILE=128` trên Linux Adapter và dùng `lsof`, `ss`, `strace` để chẩn đoán lỗi.

### Milestone 4: Full-Stack Observability & Burn-Rate SLOs
* **Objective:** Triển khai hệ thống giám sát hợp nhất (CloudWatch + OpenTelemetry + Prometheus + Grafana + Loki + Tempo) và thiết lập cảnh báo theo Error Budget Burn-Rate.
* **Prerequisites:** Hoàn thành Milestone 3.
* **Technical Concepts:** Three Pillars of Observability, W3C Trace Context propagation, Multi-window Burn-rate math, PII log scrubbing.
* **Tasks:**
  1. Cấu hình OpenTelemetry Collector thu thập traces/metrics từ Lambda (qua AWS OTel Layer) và ECS Adapter.
  2. Xây dựng $3$ Grafana Dashboards (SRE Golden Signals, Business/QlikSense KPI, Linux/DB Deep-Dive) dưới dạng JSON code.
  3. Cấu hình Prometheus Alertmanager & CloudWatch Alarms với công thức Burn-Rate ($1\text{h}/5\text{m}$ và $6\text{h}/30\text{m}$).
* **Expected Output:** Toàn bộ request có thể truy vết xuyên suốt từ đầu vào đến database; cảnh báo chỉ kêu khi Error Budget bị đốt thực sự.
* **Testing:** Gửi request có chứa chuỗi thẻ tín dụng giả lập `4532015112830366` và xác minh chuỗi này bị che thành `4532********0366` trên cả CloudWatch Logs và Grafana Loki.
* **Acceptance Criteria:** Từ một log lỗi trên Loki, click thẳng sang Trace tương ứng trên Tempo trong $< 3\text{ giây}$ và xác định được span gây chậm.
* **Common Mistakes:** Gắn các giá trị có tính phân mảnh cao (High Cardinality như `ContactId` hoặc `UserId`) làm Prometheus Metric Label gây tràn RAM Prometheus (những ID này chỉ được phép đặt trong Logs và Traces!).
* **Troubleshooting Exercise:** Cố tình cấu hình sai OTel Collector endpoint trên Lambda và truy vết lý do tại sao traces bị mất trong khi logs vẫn về bình thường.

### Milestone 5: Production CI/CD, Progressive Canary & Governance
* **Objective:** Xây dựng pipeline GitHub Actions + CodeDeploy thực hiện kiểm thử, quét bảo mật, giả lập cổng phê duyệt ServiceNow CR và triển khai Canary tự động rollback.
* **Prerequisites:** Hoàn thành Milestone 4.
* **Technical Concepts:** OIDC Keyless Authentication, Canary Traffic Shifting, Automated Rollback, SBOM & Container Vulnerability Scanning.
* **Tasks:**
  1. Thiết lập AWS OIDC Identity Provider để GitHub Actions deploy không cần lưu AWS Access Keys.
  2. Viết workflow CI (`lint -> checkov/trivy -> unit test -> build & push ECR`) và workflow CD (`ServiceNow CR check -> Staging -> Prod Canary 10% -> Smoke Test -> 100%`).
  3. Cấu hình CloudWatch Alarm liên kết với CodeDeploy để tự động rollback khi tỷ lệ lỗi $> 1\%$.
* **Expected Output:** Quy trình release khép kín từ lúc tạo Pull Request đến khi ra Production an toàn.
* **Testing:** Push một commit cố tình gây lỗi HTTP 500 trên $20\%$ request ở nhánh Auth và quan sát pipeline tự động hủy rollout.
* **Acceptance Criteria:** Thời gian từ lúc lỗi xuất hiện ở nhánh Canary $10\%$ đến lúc CodeDeploy hoàn tất rollback về phiên bản cũ **$< 60\text{ giây}$**.
* **Common Mistakes:** Cấu hình thời gian đánh giá của CloudWatch Alarm quá dài (ví dụ $5\text{ phút/datapoint}$) khiến giai đoạn Canary $5\text{ phút}$ kết thúc và chuyển $100\%$ traffic trước khi Alarm kịp chuyển sang trạng thái `ALARM`! (Phải dùng period `10s` hoặc `30s` cho Canary alarms).
* **Troubleshooting Exercise:** Sửa một lỗi khiến GitHub Actions OIDC bị từ chối với lỗi `Not authorized to perform sts:AssumeRoleWithWebIdentity` (do sai điều kiện `sub` claim trong Trust Policy).

### Milestone 6: Performance Engineering, Chaos Injection & DR Drill
* **Objective:** Kiểm chứng giới hạn chịu tải của hệ thống bằng k6, thực thi $10$ kịch bản Chaos Engineering và diễn tập chuyển đổi vùng thảm họa (DR Failover).
* **Prerequisites:** Hoàn thành Milestone 5.
* **Technical Concepts:** Spike/Soak testing, Linux `tc/netem`, AWS FIS, DynamoDB Global Tables failover, RTO/RPO measurement.
* **Tasks:**
  1. Viết kịch bản k6 (`baseline`, `rba-spike-test` $2,250\text{ RPS}$, `soak-test`).
  2. Thực hiện lần lượt $10$ kịch bản tiêm lỗi ở Mục 15 và ghi chép kết quả đo lường thực tế.
  3. Kích hoạt vùng DR `ap-southeast-4` (Melbourne) và thực hiện bài test ngắt vùng chính `ap-southeast-2`.
* **Expected Output:** Báo cáo kết quả Load Test (biểu đồ latency, throughput) và biên bản diễn tập Chaos/DR đạt thông số $\text{RTO} < 10\text{ phút}$, $\text{RPO} < 1\text{ phút}$.
* **Testing:** So sánh số lượng bản ghi giao dịch trước và sau khi thực hiện DR Failover.
* **Acceptance Criteria:** Hệ thống chịu được cú sốc tăng tải $5\times$ đột ngột (Spike Test) với tỷ lệ lỗi $< 0.1\%$; vượt qua cả $10$ bài test tiêm lỗi mà không bị mất dữ liệu giao dịch.
* **Common Mistakes:** Chạy Load Test từ một máy EC2 quá nhỏ khiến chính máy phát tải (k6 generator) bị nghẽn CPU/Network trước khi hệ thống đích đạt tới giới hạn.
* **Troubleshooting Exercise:** Phân tích biểu đồ Soak Test phát hiện bộ nhớ của `Core Banking Adapter` tăng chậm $15\text{MB/giờ}$ và dùng `tracemalloc` (Python) để tìm biến global cache không giải phóng.

### Milestone 7: Enterprise Documentation, Runbooks & Interview Defense
* **Objective:** Hoàn thiện toàn bộ tài liệu kiến trúc, ADR, $5$ Runbooks, $2$ Blameless Postmortems và luyện tập bảo vệ thiết kế trước Hiring Manager.
* **Prerequisites:** Hoàn thành Milestone 6.
* **Technical Concepts:** Architecture Decision Records (ADR), Blameless Postmortem culture, Executive communication.
* **Tasks:**
  1. Viết đầy đủ $4$ file ADR giải thích các quyết định kiến trúc và trade-offs lớn nhất của project.
  2. Viết $2$ bản Postmortem hoàn chỉnh dựa trên các sự cố thật bạn gặp phải ở Milestone 5 & 6.
  3. Dọn dẹp toàn bộ mã nguồn, chụp ảnh Grafana Dashboards, Trace Waterfall và đưa vào `README.md` trình bày mạch lạc.
* **Expected Output:** Một GitHub Portfolio Repository đạt chuẩn chất lượng của một Senior SRE tại ngân hàng quốc tế.
* **Acceptance Criteria:** Một Principal Engineer lạ chỉ cần đọc `README.md` và thư mục `docs/` trong $10\text{ phút}$ là nắm được toàn bộ bài toán nghiệp vụ, kiến trúc, cách vận hành và năng lực kỹ thuật của bạn.

---

## 24. FINAL EVALUATION RUBRIC (BẢNG ĐÁNH GIÁ CỦA HIRING MANAGER)

Sau khi hoàn thành project, bộ tiêu chí chấm điểm chuẩn Hiring Manager & Principal SRE trên thang điểm **$100$** được áp dụng như sau:

| Category (Hạng mục đánh giá) | Trọng số | Tiêu chí đạt điểm tối đa (Evaluation Criteria) |
| :--- | :---: | :--- |
| **1. Cloud Infrastructure (AWS)** | **$12\%$** | Thiết kế chuẩn Multi-AZ, tách biệt Public/Private/Isolated Subnets, sử dụng VPC Endpoints hợp lý, nắm vững đặc thù Amazon Connect / Lambda / DynamoDB. |
| **2. Reliability Engineering (SRE)** | **$14\%$** | Định nghĩa SLIs/SLOs sắc bén, áp dụng Multi-window Burn-rate alerting, Circuit Breaker, Graceful Degradation và diễn tập DR đo được RTO/RPO thực tế. |
| **3. Security & Assurance Posture** | **$12\%$** | Áp dụng IAM Permission Boundaries, KMS CMK, mTLS, PII log scrubbing và tự động hóa kiểm soát tuân thủ qua `sec-posture-auditor`. |
| **4. Automation & Software Engineering** | **$12\%$** | Mã nguồn `recon-guard` (Go) và `sec-posture-auditor` (Python) sạch, áp dụng SOLID, xử lý concurrency/graceful shutdown tốt, có unit test $\ge 80\%$. |
| **5. Observability** | **$10\%$** | Kết hợp nhuần nhuyễn CloudWatch + OTel/Grafana stack; truyền `ContactId` & `trace_id` xuyên suốt mọi tầng; Dashboard trực quan, dễ hành động. |
| **6. Infrastructure as Code (IaC)** | **$10\%$** | Terraform modular hoàn chỉnh + CloudFormation tích hợp + Packer/Ansible; Remote state locking, drift detection, $0$ lỗi Checkov High/Critical. |
| **7. CI/CD & Release Engineering** | **$8\%$** | Pipeline OIDC không lưu static credentials, tích hợp quét bảo mật, Canary deployment tự động rollback $< 60\text{s}$ dựa trên CloudWatch Alarms. |
| **8. Linux & Networking** | **$8\%$** | Chứng minh được khả năng tuning OS (`ulimit`, `sysctl`), cấu hình mTLS/connection pooling và sử dụng thành thạo `ss`, `tcpdump`, `lsof`, `strace`. |
| **9. Troubleshooting & Chaos** | **$8\%$** | Thực hiện thành công đủ $10$ kịch bản tiêm lỗi; có tư duy chẩn đoán theo từng tầng (Edge $\rightarrow$ Compute $\rightarrow$ OS $\rightarrow$ Network $\rightarrow$ Data) thay vì đoán mò. |
| **10. Documentation & Communication** | **$6\%$** | README sắc sảo, sơ đồ Mermaid rõ ràng, có ADRs, Runbooks chi tiết và Blameless Postmortems viết chuẩn văn hóa kỹ thuật quốc tế. |
| **TỔNG ĐIỂM** | **$100\%$** | |

### Thang chuẩn đối chiếu cấp độ năng lực (Calibration Benchmark)
* **$< 60\text{ điểm}$ — Junior DevOps Engineer:** Biết triển khai hạ tầng cơ bản bằng Terraform và chạy được ứng dụng trên AWS, nhưng thiếu cơ chế tự phục hồi, bảo mật còn lỏng lẻo và chưa có tư duy đo lường SLO.
* **$60 - 74\text{ điểm}$ — Middle DevOps Engineer:** Hoàn thiện được pipeline CI/CD, monitoring và chạy ổn định các dịch vụ, nhưng phần đối soát dữ liệu (`recon-guard`), xử lý lỗi tầng Linux/Network và Chaos Engineering mới dừng ở mức cơ bản.
* **$75 - 89\text{ điểm}$ — Senior DevOps / Site Reliability Engineer (Đạt chuẩn trúng tuyển vị trí ANZ Bank):** Làm chủ toàn bộ kiến trúc Serverless + Container + Linux Bridge; chứng minh được khả năng tự động hóa đối soát, kiểm soát bảo mật chuẩn Assurance Chapter, thiết kế SLO Burn-rate và xử lý sự cố 24x7 có hệ thống.
* **$90 - 100\text{ điểm}$ — Staff / Infrastructure Software Engineer:** Không chỉ vận hành xuất sắc mà còn tự thiết kế được các công cụ hạ tầng (Go/Python) có chất lượng sản phẩm cao, phân tích trade-off chi phí/hiệu năng/độ tin cậy ở tầm kiến trúc sư.

### Thực tế khách quan: Project này chứng minh được gì và điều gì vẫn cần môi trường Production thật?
* **Những năng lực bạn chứng minh được $100\%$ qua Project:** Tư duy kiến trúc hệ thống phân tán trên AWS; kỹ năng viết code Go/Python giải quyết bài toán đối soát & bảo mật; làm chủ Terraform, CI/CD Canary, OpenTelemetry và kỹ năng debug sâu Linux/Network/Chaos. Đây là những bằng chứng thép giúp bạn vượt qua vòng phỏng vấn kỹ thuật và System Design.
* **Những trải nghiệm chỉ có ở môi trường Production thật tại ANZ Bank:** Áp lực tâm lý khi xử lý sự cố SEV1 có hàng chục quản lý và đội ngũ nhiều múi giờ cùng tham gia cuộc gọi Bridge Call lúc $2$ giờ sáng; quy trình phê duyệt Change Management đa phòng ban thực tế trên ServiceNow; và các tình huống lỗi đặc thù từ hạ tầng Mainframe/Core Banking di sản hàng chục năm tuổi của ngân hàng. Việc hoàn thành project này sẽ giúp bạn có sẵn "bộ khung phản xạ" để hòa nhập vào môi trường đó nhanh hơn gấp nhiều lần so với ứng viên thông thường.