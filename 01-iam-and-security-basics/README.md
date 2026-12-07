# 01 — IAM & Security Basics

**AWS Identity and Access Management (IAM)** is a **global** service that controls **who** (authentication) can do **what** (authorization) on **which** AWS resources.

---

## 1. What is IAM? (Simple Analogy)

Think of AWS as an office building:
- **IAM User**: An employee badge with their name on it (permanent login/password or CLI keys).
- **IAM Group**: Department badge rules (`Developers`, `Finance`, `Admins`) — put users in groups instead of attaching rules one-by-one.
- **IAM Role**: A **temporary visitor/contractor pass** that expires automatically after 1–12 hours. Used by EC2, Lambda, or cross-account users. **Always prefer Roles over permanent Access Keys!**
- **IAM Policy**: The JSON rulebook stating *"Can open Door A, Cannot enter Vault B"*.

---

## 2. IAM Policy JSON Anatomy

Every IAM policy has `Version` (`"2012-10-17"`) and `Statement` (`Effect`, `Action`, `Resource`, optional `Condition`):

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "ReadOnlyBucketObjects",
      "Effect": "Allow",
      "Action": ["s3:GetObject", "s3:ListBucket"],
      "Resource": [
        "arn:aws:s3:::my-learning-bucket",
        "arn:aws:s3:::my-learning-bucket/*"
      ]
    }
  ]
}
```

More ready-to-use examples in [examples/](examples/):
- [iam-s3-read-only-policy.json](examples/iam-s3-read-only-policy.json)
- [ec2-assume-role-trust-policy.json](examples/ec2-assume-role-trust-policy.json)
- [least-privilege-boundary-policy.json](examples/least-privilege-boundary-policy.json)

---

## 3. How AWS Evaluates Policies (Golden Rule)

```mermaid
flowchart TD
    Start["Incoming AWS API Request"] --> Deny{"Explicit DENY?"}
    Deny -- Yes --> FinalDeny["DENY (Stops immediately)"]
    Deny -- No --> Allow{"Explicit ALLOW?"}
    Allow -- Yes --> FinalAllow["ALLOW"]
    Allow -- No --> ImplicitDeny["Implicit DENY"]
```

1. Everything starts as **Implicit Deny**.
2. **Explicit Allow** grants access.
3. **Explicit Deny ALWAYS wins** over any Allow!

---

## 4. Multi-Factor Authentication (MFA)

Even if a hacker steals your password, **MFA** blocks them because they also need a physical/app second factor:
1. **Something you know**: Password.
2. **Something you have**: 6-digit rotating TOTP code (Google Authenticator / Authy) or Hardware FIDO2 key (YubiKey).

### Enforcing MFA in IAM Policies
You can deny all actions unless the user logged in with MFA using `aws:MultiFactorAuthPresent`:
```json
"Condition": {
  "BoolIfExists": {
    "aws:MultiFactorAuthPresent": "true"
  }
}
```

---

## 5. Hands-On Lab: IAM User, Group, Custom Policy & MFA

Follow these steps in a sandbox AWS account:

1. **Create a Group (`Developers`)**:
   - AWS Console -> **IAM** -> **User groups** -> **Create group** -> name it `Developers` -> attach `AmazonS3ReadOnlyAccess`.
2. **Create an IAM User (`dev-user`)**:
   - IAM -> **Users** -> **Create user** -> check **Provide user access to the AWS Management Console** -> choose **I want to create an IAM user** -> Add user to `Developers` group.
3. **Enable MFA on `dev-user`**:
   - Open `dev-user` -> **Security credentials** tab -> **Assign MFA device**.
   - Choose **Authenticator app**, scan the QR code with Google Authenticator/Authy, and enter two consecutive 6-digit codes.
4. **Create a Least-Privilege Role for EC2**:
   ```bash
   aws iam create-role \
     --role-name EC2S3ReadOnlyRole \
     --assume-role-policy-document file://examples/ec2-assume-role-trust-policy.json

   aws iam attach-role-policy \
     --role-name EC2S3ReadOnlyRole \
     --policy-arn arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess
   ```
5. **Cleanup**: Delete test role (`detach-role-policy` then `delete-role`) and test user if no longer needed.

---

## 6. Identity-Based vs Resource-Based Policies & STS

| Feature | Identity-Based Policy | Resource-Based Policy |
| :--- | :--- | :--- |
| Attached to | IAM Users, Groups, Roles | Resources (S3 Bucket, SQS, SNS, KMS Key) |
| `Principal` field | Not allowed | **Required** |
| Cross-account access | Requires `sts:AssumeRole` | Direct cross-account access possible |

- **STS (`Security Token Service`)**: Issues short-lived credentials (`AccessKeyId`, `SecretAccessKey`, `SessionToken`) for Roles, Cross-Account access, and SSO/Federation.
- **AWS Organizations & SCPs (Service Control Policies)**: Set organization-wide guardrails across Dev/Staging/Prod accounts (restrict even the member account Root User).

---

## 7. IAM Best Practices Checklist
1. Lock Root User with MFA and **never** use it daily.
2. Always grant **Least Privilege** (no `*` wildcards in prod).
3. Enforce **MFA** for every human user.
4. Use **IAM Roles / Identity Center / GitHub OIDC** instead of static Access Keys.
5. Regularly run **IAM Credential Report** and **IAM Access Analyzer**.
