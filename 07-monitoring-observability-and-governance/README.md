# 07 — Monitoring, Observability, Governance & FinOps

You cannot run production workloads safely without visibility into **metrics, logs, traces, API audits, compliance, and cost**.

---

## 1. The Observability & Governance Quartet (Know the Difference!)

| Service | Question It Answers | Key Data |
| :--- | :--- | :--- |
| **Amazon CloudWatch** | *"How is my system performing right now?"* | Metrics (CPU, Latency), Logs, Alarms, Dashboards |
| **AWS CloudTrail** | *"Who did what API call, when, and from what IP?"* | Governance & API audit trail (IAM, console, CLI, SDK) |
| **AWS Config** | *"What did my resource configuration look like over time, and is it compliant?"* | Resource configuration history + compliance rules |
| **AWS X-Ray** | *"Where is the latency bottleneck inside my distributed microservices?"* | End-to-end distributed request traces & service map |

---

## 2. Amazon CloudWatch

1. **Metrics**:
   - Standard resolution: 1 minute (EC2 Basic = 5 mins free, Detailed = 1 min paid).
   - **OS-level metrics** like **RAM (Memory) and Disk Usage** are NOT collected by default — install the **CloudWatch Agent** on EC2 to push them as custom metrics.
2. **CloudWatch Logs**:
   - **Logs Insights**: Fast SQL-like query engine over JSON/text logs.
   - **Metric Filters**: Count occurrences (e.g., `"ERROR"` or `"401 Unauthorized"`) and trigger Alarms.
   - **Subscription Filters**: Stream logs in real time to Lambda, Kinesis, or OpenSearch.
3. **Alarms**: States = `OK`, `ALARM`, `INSUFFICIENT_DATA`. Actions -> SNS notification, Auto Scaling, or EC2 Stop/Reboot/Recover.
4. **CloudWatch Synthetics (Canaries)**: Headless scripts checking endpoints/URLs every few minutes like real users.

---

## 3. AWS CloudTrail

- Enabled by default for **90 days of Event History** (Management Events).
- Create a **Trail** (multi-region + Organization trail) delivering immutable logs to S3 + CloudWatch Logs for long-term retention and **Log File Integrity Validation**.
- **Management Events** (control plane: `CreateBucket`, `RunInstances`) vs **Data Events** (high volume data plane: `s3:GetObject`, `lambda:InvokeFunction` — opt-in).
- **CloudTrail Insights**: Detects unusual API call spikes or error rate anomalies automatically.

---

## 4. AWS Config

- Tracks configuration changes over time (e.g., *"When was port 22 opened on `sg-1234`?"*).
- **Config Rules**: Evaluate compliance continuously (e.g., `s3-bucket-public-read-prohibited`, `encrypted-volumes`, `iam-mfa-enabled-for-console-access`).
- **Auto-Remediation**: Trigger an **SSM Automation Document** to automatically fix non-compliant resources (e.g., enable S3 encryption or revoke public access).

---

## 5. AWS Systems Manager (SSM)

The Swiss Army knife for fleet management (works on EC2 AND on-prem servers):
- **Session Manager**: Zero-SSH encrypted shell access via IAM + CloudTrail session logging.
- **Parameter Store**: Hierarchical config & secrets storage (`/prod/db/url`). Free for standard parameters!
- **Patch Manager**: Automated OS patching on maintenance windows.
- **Run Command**: Execute scripts across hundreds of EC2 instances at once without SSH.

---

## 6. Cost Management & FinOps

- **AWS Cost Explorer**: Visualize historical spend and 12-month forecasts; filter by Service, Region, and **Cost Allocation Tags** (`Environment=Prod`, `Owner=Platform`).
- **AWS Budgets**: Alert (and optionally auto-restrict via IAM) on Cost, Usage, Reservation, or Savings Plan thresholds.
- **AWS Compute Optimizer**: ML recommendations to right-size overprovisioned EC2, EBS, and Lambda.
- **AWS Trusted Advisor**: Best-practice checks across Cost, Performance, Security, Fault Tolerance, and Service Limits (full checks require Business/Enterprise Support; core security checks are free for all).
