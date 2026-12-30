![Terraform & Checkov CI](https://github.com/bhopal-devops/aws-golden-path/actions/workflows/terraform-ci.yml/badge.svg)

# AWS Golden Path: Multi-Account Governance, Security & FinOps (Terraform + Control Tower AFT)

A reusable **Platform Engineering** blueprint that standardizes how AWS accounts are provisioned, secured, and cost-governed using **Terraform**, **AWS Control Tower Account Factory for Terraform (AFT)** patterns, **Service Control Policies (SCPs)**, and **Checkov** Policy-as-Code scanning.

---

## Problem Solved
In multi-account AWS environments, manual console setup leads to configuration drift, missing cost-allocation tags, static IAM keys, and accidental overspending. This repository establishes a self-service **Golden Path** so every newly vended AWS account ships with:
- **Preventive Guardrails (SCPs):** Blocks oversized EC2 instances and untagged launches before they happen.
- **Automated FinOps:** Applies mandatory cost-allocation tags via provider `default_tags` and provisions an AWS Budget alert automatically.
- **Secure-by-Default Storage & Identity:** Enforces S3 encryption, blocks public access, and replaces long-lived IAM keys with short-lived MFA-enforced roles.
- **Shift-Left Compliance:** Scans Terraform modules automatically with Checkov before deployment.

---

## Architecture Flow
1. **Account Request (`aft-account-request/`):** A developer or platform engineer submits a standardized account request via Git.
2. **Control Tower & AFT Provisioning:** AWS Control Tower vends the account into the target Organizational Unit (OU) and attaches preventive SCPs.
3. **Baseline Customization (`modules/account-baseline/`):** Terraform automatically applies the account baseline (AWS Budgets, encrypted S3 audit bucket, and short-lived IAM role).
4. **Policy-as-Code Gate (Checkov):** Every pull request or local build is scanned in Docker to catch misconfigurations before `terraform apply`.

---

## Repository Structure
```text
aws-golden-path/
├── aft-account-request/
│   └── sandbox-account.tf          # Control Tower AFT account vending request
├── envs/
│   └── sandbox/
│       └── main.tf                 # Provider default_tags & module invocation
├── modules/
│   └── account-baseline/
│       └── main.tf                 # Reusable FinOps + Security baseline module
└── policies/
    └── scp/
        └── finops-and-security-scp.json  # Preventive OU-level Service Control Policy
