# 08 — Advanced Security, Encryption & Edge Protection

## 1. AWS KMS (Key Management Service)

Centralized service to create, manage, and audit cryptographic keys.
- **AWS Owned Keys** (free, shared, invisible) vs **AWS Managed Keys** (`aws/s3`, free, auto-rotated every year) vs **Customer Managed Keys / CMKs** ($1/mo + API usage, full control over Key Policy, rotation, cross-account sharing, deletion).
- **Envelope Encryption** (how KMS encrypts big files):
  1. KMS generates a **Data Key** (plaintext + encrypted copy).
  2. App encrypts large data locally with the plaintext Data Key, then **wipes the plaintext key from memory**.
  3. App stores `(Encrypted Data + Encrypted Data Key)` together.
  4. To decrypt: send Encrypted Data Key to KMS `Decrypt` -> get plaintext Data Key -> decrypt data.

> **Exam Tip**: KMS keys are **Regional**! For cross-region encrypted snapshots/S3 replication, use **Multi-Region Keys** or re-encrypt with a key in the destination region.

---

## 2. Secrets Manager vs SSM Parameter Store

| Feature | AWS Secrets Manager | SSM Parameter Store |
| :--- | :--- | :--- |
| **Automatic Rotation** | **Built-in** (native RDS, Redshift, DocumentDB, custom Lambda) | Manual (via EventBridge + Lambda) |
| **Cost** | `$0.40 / secret / month` + API calls | **Free** (Standard tier up to 10,000 params) |
| **Max Size** | 64 KB | 4 KB (Standard) / 8 KB (Advanced) |
| **Cross-Account** | Resource-based policies supported | Resource sharing via RAM (Advanced) |
| **Best For** | Database credentials, API keys needing auto-rotation | App config flags, non-rotating secrets, cost-sensitive projects |

---

## 3. Edge Security: CloudFront, ACM, WAF & Shield

```mermaid
flowchart LR
    User["End User"] -->|HTTPS| CF["CloudFront + WAF + Shield"]
    CF -->|OAC / Private Origin| S3["Private S3 Bucket"]
    CF -->|HTTPS| ALB["Application Load Balancer"]
```

- **AWS Certificate Manager (ACM)**: Free public SSL/TLS certificates with **automatic renewal**.
  - Must be created in **`us-east-1`** to attach to **CloudFront**!
  - Created in the **same region** as the ALB/API Gateway.
- **Amazon CloudFront**: Global CDN caching static & dynamic content at 450+ Edge Locations.
  - Use **OAC (Origin Access Control)** so S3 buckets stay 100% private and only CloudFront can read them.
- **AWS WAF (Web Application Firewall)**: Layer 7 protection against SQL Injection (SQLi), Cross-Site Scripting (XSS), geo-blocking, rate limiting (IP throttling), and bot control. Attaches to CloudFront, ALB, API Gateway, AppSync.
- **AWS Shield**:
  - **Shield Standard**: **Free**, automatic Layer 3/4 DDoS protection (SYN floods, UDP reflection) for all AWS customers.
  - **Shield Advanced**: `$3,000/mo` 24/7 DDoS Response Team (DRT), WAF included, DDoS cost-spike protection.

---

## 4. Threat Detection & Security Posture

| Service | Purpose |
| :--- | :--- |
| **Amazon GuardDuty** | Intelligent ML threat detection analyzing CloudTrail, VPC Flow Logs, DNS Logs, EKS & S3 logs (detects crypto-mining, compromised IAM keys, port scans). |
| **Amazon Inspector** | Automated vulnerability scanning for EC2 (OS packages), ECR container images (CVEs), and Lambda functions. |
| **Amazon Macie** | ML discovery & classification of **sensitive data (PII, credit cards, AWS keys)** inside S3 buckets. |
| **AWS Security Hub** | Single pane of glass aggregating findings from GuardDuty, Inspector, Macie, Config, and Firewall Manager against CIS / PCI-DSS benchmarks. |
| **IAM Access Analyzer** | Uses mathematical reasoning to identify S3 buckets, IAM roles, KMS keys, or SQS queues shared with external accounts or the public. |

---

## 5. Amazon Cognito (App Authentication)

- **User Pools**: Managed user directory (sign-up, sign-in, MFA, JWT tokens, social login with Google/Apple/SAML). Integrates directly with API Gateway & ALB.
- **Identity Pools (Federated Identities)**: Exchanges JWT/social tokens for **temporary AWS IAM credentials (STS)** so mobile/web apps can talk directly to S3 or DynamoDB.
