# 08 — Cloud Security, Threat Troubleshooting & Edge Protection

---

## 1. Why Cloud Security?

In the cloud, anyone on the internet can scan your public endpoints 24/7. A single misconfigured S3 bucket, an exposed `.env` Access Key pushed to GitHub, or an open `0.0.0.0/0` SSH port can lead to:
- **Crypto-mining attacks** (attackers spin up huge GPU instances and run up a `$20,000` bill overnight!).
- **Data breaches & Ransomware** (customer PII leaked or encrypted).
- **DDoS downtime** (botnets flooding your site offline).

---

## 2. Public, Private, or Hybrid Cloud Security?

| Model | Security & Control Profile | Typical Use Case |
| :--- | :--- | :--- |
| **Public Cloud** | Shared physical infrastructure, strong logical isolation (VPC, IAM, KMS). AWS handles physical + hypervisor security. | Most startups, SaaS, modern web/mobile apps |
| **Private Cloud** | Dedicated physical hardware on-prem; you manage everything (hardware -> physical security -> OS). | Ultra-strict defense/government or legacy air-gapped workloads |
| **Hybrid Cloud** | Sensitive core data stays on-prem (or Private Subnet), connected via encrypted VPN / Direct Connect to AWS for elastic compute. | Banks, healthcare (HIPAA), enterprises migrating gradually |

---

## 3. How Secure Should You Make Your Application? (Defense in Depth)

Never rely on just one firewall! Match security investment to your data risk using **layered defense**:

1. **Identity Layer**: MFA everywhere, Least-Privilege IAM Roles, **zero hardcoded keys** (use IAM Roles / OIDC / Secrets Manager).
2. **Perimeter / Edge Layer**: CloudFront + OAC + **AWS WAF** + **AWS Shield** + ACM HTTPS.
3. **Network Layer**: Private Subnets for App & DB tiers, tight Security Groups (`ALB-SG -> App-SG -> DB-SG`), VPC Endpoints instead of internet.
4. **Data Layer**: Encryption at rest (**KMS** / SSE-S3) and in transit (TLS 1.2+), S3 Block Public Access ON.
5. **Detection Layer**: CloudTrail + GuardDuty + CloudWatch Alarms + Security Hub.

---

## 4. How to Troubleshoot a Threat in the Cloud? ("How Did They Come to Know?")

Imagine a developer accidentally pushes an AWS Access Key to a public GitHub repo, or an EC2 instance gets compromised. **How do security teams detect it and investigate?**

### Phase 1: "How Did They Come to Know?" (Detection)
1. **Amazon GuardDuty Alert**: GuardDuty automatically analyzes **CloudTrail**, **VPC Flow Logs**, and **DNS Logs** using ML and flags:
   - *`UnauthorizedAccess:IAMUser/InstanceCredentialExfiltration`* (IAM role token used from a suspicious external IP).
   - *`CryptoCurrency:EC2/BitcoinTool.B!DNS`* (EC2 querying a known crypto-mining pool!).
2. **AWS Billing / Budget Anomaly**: Sudden spike in EC2 usage in an unused region (e.g., `sa-east-1`).
3. **AWS Health / Abuse Notice**: AWS automated scanners detect keys leaked on GitHub within seconds and send an urgent notification!

### Phase 2: Investigation & Troubleshooting (Step-by-Step)
1. **Check CloudTrail (`Who did what, when, from where?`)**:
   - Open **CloudTrail -> Event history** (or query CloudTrail logs in Athena).
   - Filter by the suspicious **User name / Access Key ID** or **Event name** (`RunInstances`, `CreateUser`, `CreateAccessKey`).
   - Record the attacker's **Source IP**, **User Agent**, and **all resources created/modified**.
2. **Check VPC Flow Logs (`What network traffic happened?`)**:
   - Inspect `ACCEPT` vs `REJECT` records on the affected ENI to see if data was exfiltrated outbound or which ports were probed.
3. **Check IAM Credential Report & Access Analyzer**:
   - Spot newly created backdoor IAM users, access keys, or publicly shared S3 buckets.

### Phase 3: Containment & Remediation
1. **Disable/Revoke Compromised Credentials Immediately** (deactivate Access Key, revoke active STS sessions with a timestamp Deny policy).
2. **Isolate (Do NOT Immediately Terminate) Compromised EC2**:
   - Attach a **Forensic Quarantine Security Group** (0 inbound, 0 outbound) and take an **EBS Snapshot** for investigation before terminating.
3. **Rotate All Secrets**: Database passwords in Secrets Manager, API tokens, SSH keys.
4. **Prevent Recurrence**: Enforce SCPs restricting unused regions, turn on `GuardDuty` + `Security Hub`, and eliminate static IAM keys!

---

## 5. AWS Security Services Reference

### AWS KMS (Key Management Service)
- Centralized encryption key management using **Envelope Encryption** (Data Key encrypts data locally; KMS CMK encrypts the Data Key).
- KMS keys are **Regional** (use Multi-Region Keys for cross-region DR).

### Secrets Manager vs SSM Parameter Store
| Feature | AWS Secrets Manager | SSM Parameter Store |
| :--- | :--- | :--- |
| **Auto Rotation** | **Built-in** (RDS, Redshift, custom Lambda) | Manual |
| **Cost** | `$0.40/secret/mo` | **Free** (Standard tier) |
| **Best For** | DB passwords & rotating API keys | App config & static secrets |

### Edge & Threat Detection Services
- **CloudFront + ACM + WAF + Shield**: See full guide & demo in [cloudfront-cdn.md](cloudfront-cdn.md).
- **Amazon GuardDuty**: ML threat detection on CloudTrail, Flow Logs, DNS, S3, EKS.
- **Amazon Inspector**: Vulnerability/CVE scanning for EC2, ECR containers, and Lambda.
- **Amazon Macie**: Discovers sensitive PII / credit cards / keys stored inside S3 buckets.
- **AWS Security Hub**: Central security dashboard aggregating GuardDuty, Inspector, Macie, and Config.
- **Amazon Cognito**: Managed User Pools (sign-up/login/MFA/JWT) & Identity Pools (temporary AWS credentials).
