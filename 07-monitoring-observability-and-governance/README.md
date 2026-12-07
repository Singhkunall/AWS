# 07 — Monitoring, Observability, Governance & FinOps

---

## 1. Need for Cloud-Based Monitoring

In traditional on-premises servers, you might SSH into 2 boxes and run `top` or check `/var/log/`. In the cloud:
- Auto Scaling adds/terminates EC2 instances dynamically (servers disappear!).
- Serverless apps split requests across Lambda, API Gateway, SQS, and DynamoDB.
- You need **centralized, real-time monitoring** to catch errors before users complain, auto-scale on demand, audit security actions, and prevent surprise cloud bills.

---

## 2. The Observability & Governance Quartet

| Service | Question It Answers | Key Data |
| :--- | :--- | :--- |
| **Amazon CloudWatch** | *"How is my system performing right now?"* | Metrics (CPU, Latency), Logs, Alarms, Dashboards |
| **AWS CloudTrail** | *"Who did what API call, when, and from what IP?"* | Governance & API audit trail |
| **AWS Config** | *"What did my resource config look like over time, and is it compliant?"* | Config history + compliance rules |
| **AWS X-Ray** | *"Where is the latency bottleneck across microservices?"* | Distributed request traces & service map |

---

## 3. Amazon CloudWatch (Metrics, Alarms, Logs & Events)

### A. CloudWatch Metrics & Alarms
- **Standard Metrics**: EC2 CPU, Network, Disk I/O; S3 Bucket size; Lambda Invocations/Errors/Duration.
- **Custom Metrics (OS RAM & Disk)**: AWS cannot see inside your EC2 OS by default—install the **CloudWatch Agent** to push Memory % and Disk Free %.

#### Demo: Create a CloudWatch CPU Alarm + Email Alert (5 Mins)
1. **Create an SNS Topic**:
   - AWS Console -> **SNS -> Topics -> Create topic** (`Standard`, name `ops-alerts`).
   - Create **Subscription** -> Protocol: **Email** -> Enter your email -> **Confirm subscription** in your inbox!
2. **Create a CloudWatch Alarm**:
   - **CloudWatch -> Alarms -> All alarms -> Create alarm -> Select metric -> EC2 -> Per-Instance Metrics -> `CPUUtilization`**.
   - Condition: **Greater than `70`%** for `1` datapoint (`5 minutes`).
   - Notification: Send notification to `ops-alerts`.
   - *(Optional test)*: Trigger alarm state via CLI:
     ```bash
     aws cloudwatch set-alarm-state --alarm-name "HighCPUAlarm" --state-value ALARM --state-reason "Testing SNS alert"
     ```

---

### B. Amazon CloudWatch Logs (With Demo)
Centralized log storage for EC2 (via Agent), Lambda (automatic!), VPC Flow Logs, and ECS.
- **Logs Insights**: Fast query language over millions of log lines (`fields @timestamp, @message | filter @message like /ERROR/ | sort @timestamp desc | limit 20`).
- **Metric Filters**: Turn text patterns (e.g., `404` or `Unauthorized`) into numerical metrics that trigger Alarms.

#### Quick CloudWatch Logs Demo
1. Run any Lambda function (or create a log group `/hero/app-logs`).
2. Open **CloudWatch -> Logs -> Log groups** -> click the group -> view **Log streams**.
3. Open **CloudWatch -> Logs -> Logs Insights**, select the log group, and run:
   ```sql
   fields @timestamp, @message
   | sort @timestamp desc
   | limit 20
   ```
4. Or tail live logs from your terminal:
   ```bash
   aws logs tail /aws/lambda/my-function --follow
   ```

---

### C. Amazon CloudWatch Events (Now Amazon EventBridge) + Demo
**CloudWatch Events** was evolved and renamed to **Amazon EventBridge** (both names appear in older tutorials & exams—they use the same underlying engine!).
- It watches for **state changes** in AWS (e.g., *"EC2 instance changed to `stopped`"*) or runs **cron schedules** (e.g., *"Every night at 10 PM"*), and triggers targets like Lambda, SNS, or Step Functions.

#### Demo: Get Instant Alert When Any EC2 Instance Stops
1. Open **Amazon EventBridge** (or *CloudWatch -> Events -> Rules*) -> **Create rule**.
2. Name: `ec2-stop-notifier` -> Rule type: **Rule with an event pattern**.
3. Event source: **AWS services** -> Service: **EC2** -> Event type: **EC2 Instance State-change Notification** -> Specific state(s): **`stopped`**, **`terminated`**.
4. Target: **SNS topic** -> select `ops-alerts`.
5. Stop any test EC2 instance -> within seconds, EventBridge emails you the exact Instance ID and account details!

---

## 4. AWS CloudTrail, AWS Config, SSM & FinOps

- **AWS CloudTrail**: Records every console, CLI, and SDK API call (`90 days` Event History free; create a Multi-Region Trail to S3 for long-term compliance + Log Integrity Validation).
- **AWS Config**: Tracks resource config snapshots & evaluates compliance rules (`s3-bucket-public-read-prohibited`) with optional SSM auto-remediation.
- **AWS Systems Manager (SSM)**: Session Manager (zero-SSH access), Parameter Store (free config/secrets), Patch Manager, Run Command.
- **Cost Explorer & AWS Budgets**: Track spend by tags, forecast bills, and trigger email alerts before hitting budget limits.
