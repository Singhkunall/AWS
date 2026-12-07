# 01 — IAM & Security Basics

**AWS Identity and Access Management (IAM)** is a **global** service (not tied to a region) that controls **who** (authentication) can do **what** (authorization) on **which** AWS resources.

---

## 1. Core IAM Building Blocks

1. **Root User**: Account owner with unrestricted access. Lock away with MFA; never use for daily work or automation.
2. **IAM User**: Long-term identity for a person or legacy application (username/password for console, Access Key ID + Secret Access Key for CLI/SDK).
3. **IAM Group**: Collection of IAM Users (e.g., `Developers`, `Admins`, `ReadOnly`). Groups cannot contain other groups.
4. **IAM Role**: Temporary identity assumed by users, AWS services (EC2, Lambda), or external accounts/CI pipelines (GitHub OIDC). **Best practice: always prefer Roles over long-term Access Keys.**
5. **IAM Policy**: JSON document defining permissions.

---

## 2. IAM Policy JSON Anatomy

Every IAM policy has:
- `Version`: Always `"2012-10-17"` (the latest policy language version).
- `Statement`: List of permission rules containing:
  - `Sid`: Optional Statement ID.
  - `Effect`: `"Allow"` or `"Deny"`.
  - `Action`: API operations (e.g., `"s3:GetObject"`, `"ec2:Describe*"`).
  - `Resource`: ARNs of target resources (e.g., `"arn:aws:s3:::my-bucket/*"`).
  - `Condition` *(optional)*: Extra restrictions (IP address, MFA required, tags, TLS only).

### Amazon Resource Name (ARN) Format
```text
arn:partition:service:region:account-id:resource-type/resource-id
arn:aws:s3:::my-app-bucket/*
arn:aws:ec2:us-east-1:123456789012:instance/i-0abcdef1234567890
```

See real examples in [examples/](examples/):
- [S3 Read-Only Policy](examples/iam-s3-read-only-policy.json)
- [EC2 AssumeRole Trust Policy](examples/ec2-assume-role-trust-policy.json)
- [Least-Privilege Permission Boundary](examples/least-privilege-boundary-policy.json)

---

## 3. IAM Policy Evaluation Logic (Exam Favorite)

When a principal makes an API request in a single AWS account:

```mermaid
flowchart TD
    Start["Incoming AWS API Request"] --> Deny{"Is there an Explicit DENY?"}
    Deny -- Yes --> FinalDeny["DENY (Stops immediately)"]
    Deny -- No --> Allow{"Is there an Explicit ALLOW?"}
    Allow -- Yes --> FinalAllow["ALLOW"]
    Allow -- No --> ImplicitDeny["Implicit DENY"]
```

**Key Rule**:
1. **Default is Implicit Deny**.
2. **Explicit Allow** overrides Implicit Deny.
3. **Explicit Deny ALWAYS wins** over any Allow!

When **AWS Organizations SCPs** or **Permission Boundaries** are present, the effective permission is the **intersection** of:
`Identity Policy` ∩ `Permission Boundary` ∩ `SCP` (plus Resource Policy if cross-account).

---

## 4. Identity-Based vs Resource-Based Policies

| Feature | Identity-Based Policy | Resource-Based Policy |
| :--- | :--- | :--- |
| Attached to | IAM Users, Groups, Roles | Resources (S3 Bucket, SQS, SNS, KMS Key, Lambda) |
| `Principal` field | Not allowed (implied by who it's attached to) | **Required** (who is allowed to access) |
| Cross-account access | Requires `sts:AssumeRole` | Can grant direct access without assuming a role |

---

## 5. STS (Security Token Service) & `AssumeRole`

STS issues **short-lived temporary credentials** (`AccessKeyId`, `SecretAccessKey`, `SessionToken`) valid from 15 minutes to 12 hours.

Common use cases:
- **EC2 Instance Profile**: EC2 assumes an IAM Role to read from S3 without storing keys on disk.
- **Cross-Account Access**: Dev account user assumes a role in Prod account.
- **Federation / SSO**: Users log in via corporate Okta/Azure AD/Google Workspace using **IAM Identity Center** (formerly AWS SSO).

```bash
# Inspect current IAM caller
aws sts get-caller-identity

# Assume a role manually via CLI
aws sts assume-role \
  --role-arn arn:aws:iam::123456789012:role/ReadOnlyProdRole \
  --role-session-name debug-session
```

---

## 6. AWS Organizations & SCPs (Multi-Account Governance)

Real companies do **not** put Dev, Staging, and Prod in one AWS account. They use **AWS Organizations**:
- **Management (Payer) Account** -> Consolidated billing & Organization control.
- **Organizational Units (OUs)** -> e.g., `Security`, `Workloads/Prod`, `Workloads/Dev`, `Sandbox`.
- **Service Control Policies (SCPs)**: Guardrails applied to OUs or accounts.
  - SCPs **never grant permissions**; they only set the **maximum allowed** permissions (e.g., *"Deny launching resources outside `ap-south-1` and `us-east-1`"* or *"Deny disabling CloudTrail"*).
  - Even the **Root User** of a member account is restricted by an SCP!

---

## 7. IAM Best Practices

1. Grant **Least Privilege** (use IAM Access Analyzer to narrow wildcard `*` policies).
2. Enforce **MFA** for all human users; require `aws:MultiFactorAuthPresent` in sensitive policies.
3. Use **IAM Roles** for EC2, Lambda, ECS, and CI/CD (never store static keys in code).
4. Use **IAM Identity Center** for human access instead of creating dozens of IAM Users.
5. Rotate credentials automatically and monitor with **IAM Credential Report**.
