# SouthernCross Connect — ANZ Banking Contact Centre & SRE Platform

A cloud-native, event-driven **Contact Centre & API Gateway Platform** on AWS (`ap-southeast-2` Sydney primary, `ap-southeast-4` Melbourne warm-standby DR), combining **Serverless**, a **Containerized Linux Bridge**, **Automated Ledger Reconciliation**, and **24x7 SRE Operations** aligned with Australian banking security controls (APRA CPS 234, PCI-DSS).

---

## Current Repository Structure

```text
southern-cross/
├── .tflint.hcl                                           # Shared TFLint configuration
├── docs/
│   ├── architecture/                                     # End-to-end architecture diagrams (.md, .mmd)
│   └── project_southerncross_connect_anz_sre_blueprint/  # Sharded SRE & architecture blueprint
├── _bmad-output/                                         # Initiative spec, PRD, Architecture Spine & E01–E06 tickets
├── infrastructure/
│   └── terraform/
│       ├── bootstrap/                                    # KMS-encrypted S3 remote state, DynamoDB lock & persistent CMKs
│       └── modules/
│           ├── iam-assurance/                            # IAM Permissions Boundary (INV-5) & zero-SSH SSM audit bucket
│           └── networking/                               # Multi-region VPCs, VPC Endpoints, 9 SGs & KMS Flow Logs
└── tests/
    └── terratest/                                        # Offline Go/Terratest plan & IAM boundary verification suite
```

---

## Prerequisites

All verification commands below run **100% offline** (no AWS credentials required, zero AWS spend). Required tools:

- **Terraform** `>= 1.8`
- **TFLint**
- **Checkov**
- **Go** `>= 1.24`

Check installed tool versions:

```bash
terraform version && tflint --version && checkov --version && go version
```

---

## Verification & Testing Commands

Run all commands from the repository root:

```bash
cd /home/minh-duy/Projects/southern-cross
```

### 1. Check Terraform Formatting

```bash
terraform fmt -check -recursive infrastructure/terraform
```

*(To auto-format files if needed, run `terraform fmt -recursive infrastructure/terraform`.)*

### 2. Offline Init & Syntax Validation (`terraform validate`)

Using `-backend=false` validates HCL syntax, variables, and resource references without connecting to a remote S3 backend:

```bash
for d in infrastructure/terraform/bootstrap infrastructure/terraform/modules/iam-assurance infrastructure/terraform/modules/networking; do
  echo "=== Validating $d ==="
  terraform -chdir="$d" init -backend=false && terraform -chdir="$d" validate
done
```

### 3. Static Analysis with TFLint

```bash
tflint --recursive --chdir=infrastructure/terraform --config="$(pwd)/.tflint.hcl"
```

*(If running for the first time and TFLint reports missing plugins, run `tflint --init --config="$(pwd)/.tflint.hcl"` first.)*

### 4. IaC Security Scan with Checkov

Run the CI security gate checking `HIGH` and `CRITICAL` severities (must report `0` failed checks):

```bash
checkov -d infrastructure/terraform --framework terraform --check HIGH,CRITICAL
```

Run the full scan (including `LOW`/`MEDIUM` checks and documented `#checkov:skip` annotations):

```bash
checkov -d infrastructure/terraform --framework terraform
```

### 5. Offline Go / Terratest Suite

Run the full Terratest suite (`-count=1` disables Go's test cache):

```bash
(cd tests/terratest && go test -count=1 -v ./...)
```

Run an individual test group for faster feedback:

```bash
# Bootstrap stack (3 rotating KMS CMKs, S3 state bucket, DynamoDB LockID, variable validation)
(cd tests/terratest && go test -count=1 -v -run TestBootstrap ./...)

# IAM Assurance module (permissions_boundary attachment & 7 explicit denies)
(cd tests/terratest && go test -count=1 -v -run TestIAMAssurance ./...)

# Multi-region networking (staging vs. prod toggles, Flow Logs, 9 least-privilege SGs)
(cd tests/terratest && go test -count=1 -v -run TestNetworking ./...)
```

> **Note on reading `go test` output:** Negative validation tests (such as `TestBootstrapVariableValidation`) intentionally pass invalid values to verify Terraform rejects them. Seeing `Error: Invalid value for variable...` in the test log is expected—confirm the final lines show `--- PASS:` and `PASS` / `ok`.

### 6. Run All 5 Checks in One Command

```bash
terraform fmt -check -recursive infrastructure/terraform \
  && for d in infrastructure/terraform/bootstrap infrastructure/terraform/modules/iam-assurance infrastructure/terraform/modules/networking; do \
       terraform -chdir="$d" init -backend=false && terraform -chdir="$d" validate || exit 1; \
     done \
  && tflint --recursive --chdir=infrastructure/terraform --config="$(pwd)/.tflint.hcl" \
  && checkov -d infrastructure/terraform --framework terraform --check HIGH,CRITICAL \
  && (cd tests/terratest && go test -count=1 -v ./...)
```
