---
part_of: ./project_southerncross_connect_anz_sre_blueprint.md
title: Security & Compliance
summary: STRIDE threat model and Assurance Chapter controls (IAM Permission Boundaries, PrivateLink, KMS CMK, mTLS, PII redaction, Trivy/Checkov).
group: 3. SRE, Security & Verification
related:
- ./non-functional-requirements.md
- ./iac-containers-cicd.md
---

## 13. SECURITY & COMPLIANCE (ASSURANCE CHAPTER ALIGNMENT)

This section directly addresses the **Assurance Chapter / Cloud Security Engineer** responsibilities in the ANZ Bank job description:

### 13.1. Threat Model (STRIDE)
* **Spoofing:** Attackers spoof requests pretending to originate from Amazon Connect to call Backend APIs. → *Mitigation:* API Gateway enforces combined **IAM SigV4 / Custom JWT Authorizer** authentication and restricts ingress exclusively to valid VPC Endpoints / Connect ARNs.
* **Tampering:** Altering transaction payloads or amounts during reconciliation. → *Mitigation:* Enforce **mTLS** between internal services and verify HMAC-SHA256 signatures on CTR event payloads.
* **Information Disclosure (PCI-DSS/PII Exposure):** Exposing customer card numbers or PINs in logs or on disk. → *Mitigation:* Application-layer PII Redaction filter, **KMS CMK** encryption for all data at rest, and account-level S3 Block Public Access.
* **Denial of Service:** Flooding thousands of spoofed requests to exhaust Lambda concurrency. → *Mitigation:* **AWS WAF** with Rate-based Rules (blocking IPs exceeding 100 req/5 min), a Redis Token Bucket Rate Limiter per `CustomerID`, and isolated Reserved Concurrency.

### 13.2. Implemented Security Control Layers
1. **IAM Zero-Trust & Permission Boundaries:** Every IAM Role created by Terraform must attach `permissions_boundary = aws_iam_policy.assurance_boundary.arn` (prohibiting creating new users, disabling CloudTrail, or modifying KMS key policies).
2. **Secrets Management:** Never store database passwords or mTLS private keys in Lambda/ECS environment variables as plaintext; dynamically load them at startup from **AWS Secrets Manager** with automatic 30-day rotation enabled.
3. **OS & Container Hardening:** Golden AMIs completely disable SSH port 22 (administrative access is allowed solely via **AWS SSM Session Manager** with every session command logged to an S3 Audit Bucket); containers run as non-root with a read-only filesystem.
4. **Continuous Security Posture (`sec-posture-auditor`):** Automated Python tool scanning every 15 minutes and exporting JSON/Markdown compliance reports for the Assurance Chapter.

---
