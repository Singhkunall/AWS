# AWS Interview Questions & Answers (Beginner -> Hero)

Organized into clear sections so you can revise **EC2**, **Amazon Storage**, **AWS VPC**, **Amazon Database**, **IAM & Security**, **Serverless**, and **DevOps/Architecture** in one go.

---

## Section 1: EC2 Questions (Compute, Load Balancing & Auto Scaling)

**1. What is an EC2 Instance, and what do the naming parts in `c6i.xlarge` mean?**
- An EC2 instance is a virtual server in AWS. In `c6i.xlarge`: `c` = Compute optimized family, `6` = 6th generation, `i` = Intel CPU (`g` = Graviton ARM, `a` = AMD), `xlarge` = CPU/RAM size.

**2. Compare On-Demand, Reserved Instances, Savings Plans, and Spot Instances.**
- **On-Demand**: Pay per second, zero commitment (unpredictable/short-term workloads).
- **Reserved Instances / Savings Plans**: Up to 72% discount for 1- or 3-year steady-state commitments (Savings Plans are more flexible across instance families/regions).
- **Spot**: Up to 90% off unused capacity, can be reclaimed with a **2-minute warning** (great for batch jobs, CI/CD, stateless workers).

**3. What is the difference between an EBS Snapshot and an AMI?**
- An **EBS Snapshot** is an incremental backup of a single EBS volume. An **AMI (Amazon Machine Image)** is a complete bootable server template (OS + software + EBS snapshots + launch permissions) used to launch new EC2 instances.

**4. Why should you enforce IMDSv2 on EC2?**
- IMDSv1 (`GET 169.254.169.254`) can be exploited via SSRF vulnerabilities to steal IAM role credentials. IMDSv2 requires a session token obtained via `PUT` with a custom header and TTL, blocking SSRF exploits.

**5. How can engineers connect to private EC2 instances without opening port 22 or using a Bastion host?**
- Use **AWS Systems Manager (SSM) Session Manager** with the `AmazonSSMManagedInstanceCore` IAM role. Access is governed by IAM and logged to CloudTrail/S3.

**6. When do you choose an ALB vs an NLB?**
- Choose **ALB (Layer 7)** for HTTP/HTTPS path/host routing, WebSockets, or Lambda targets. Choose **NLB (Layer 4)** for TCP/UDP/TLS, microsecond latency, millions of requests/sec, preserving source client IP, or **static IP addresses** per AZ.

**7. How does Auto Scaling work with an ALB?**
- Auto Scaling Groups use a **Launch Template** and **ELB Health Checks** to automatically add instances (`scale out`) when CPU/request load rises and replace crashed instances across multiple AZs.

**8. When would you use AWS Elastic Beanstalk instead of raw EC2?**
- When you want **PaaS**: upload your Python/Node/Java/Docker code and let AWS automatically provision and manage the EC2, ALB, Auto Scaling, and health monitoring.

---

## Section 2: Amazon Storage Questions (S3, EBS, EFS)

**9. Compare Amazon S3, EBS, and EFS.**
- **S3**: Regional object storage accessed via HTTP/API (`11 nines` durability, unlimited size, cannot mount as OS boot disk).
- **EBS**: **Single-AZ** block storage attached to EC2 (OS root disk, transactional DB volumes).
- **EFS**: Multi-AZ **NFSv4** shared Linux file system mounted simultaneously by many EC2/ECS/Lambda instances.

**10. What happens to data on EC2 Instance Store vs EBS when you Stop vs Terminate an instance?**
- **Instance Store** is ephemeral: survives a *reboot*, **lost** on *Stop*, *Hibernate*, or *Terminate*. **EBS** persists across *Stop/Start* (and survives *Terminate* if `DeleteOnTermination` is `false`).

**11. When should you use `gp3` vs `io2` EBS volumes?**
- **`gp3`** is the default for almost everything (3,000 IOPS & 125 MB/s baseline, cheaper than `gp2`). **`io2` / `io2 Block Express`** is for mission-critical sub-ms DBs needing >16,000 IOPS or EBS Multi-Attach.

**12. Explain S3 Storage Classes (`Standard` vs `One Zone-IA` vs `Glacier`).**
- **Standard**: Frequent active data. **Standard-IA**: Infrequent access, 30-day minimum, multi-AZ. **One Zone-IA**: 20% cheaper, 1 AZ only (great for regenerable thumbnails). **Glacier Instant / Flexible / Deep Archive**: Long-term archives (Deep Archive costs ~`$0.00099/GB/mo`, 180-day min, 12–48h restore).

**13. What is required to enable S3 Cross-Region Replication (CRR)?**
- **S3 Versioning must be enabled** on both the source and destination buckets, plus an IAM Replication Role.

**14. How do you serve private S3 website files globally over HTTPS?**
- Keep S3 **Block Public Access = ON**, place **Amazon CloudFront** in front with **Origin Access Control (OAC)**, and attach an **ACM certificate (created in `us-east-1`)**.

**15. How do you let a user temporarily upload/download a private S3 object without making the bucket public?**
- Generate an **S3 Pre-Signed URL** with an expiration time (`aws s3 presign ... --expires-in 300`).

---

## Section 3: AWS VPC Questions (Networking & DNS)

**16. What makes a Subnet "Public" vs "Private" in AWS?**
- A **Public Subnet** has a Route Table rule `0.0.0.0/0 -> Internet Gateway (IGW)`. A **Private Subnet** has no direct route to IGW (outbound internet goes through a **NAT Gateway** placed in a public subnet).

**17. How many IPs are usable in a `/24` AWS subnet (`10.0.1.0/24`)?**
- **251 usable IPs** (`256 - 5`). AWS reserves `.0` (network), `.1` (VPC router), `.2` (DNS), `.3` (future use), and `.255` (broadcast).

**18. Compare Security Groups and Network ACLs (NACLs).**
- **Security Groups**: Instance/ENI level, **Stateful** (return traffic auto-allowed), **Allow-only** rules.
- **NACLs**: Subnet level, **Stateless** (must allow both inbound + outbound ephemeral ports `1024-65535`), supports **Allow & Deny** rules evaluated in rule-number order.

**19. An EC2 in a private subnet needs to access S3 without paying NAT Gateway data fees. How?**
- Create a **Gateway VPC Endpoint for S3** (free!) and add it to the private subnet's Route Table.

**20. Why doesn't VPC Peering work transitively (`A <-> B` and `B <-> C` letting `A` reach `C`)?**
- VPC Peering is **non-transitive** by design. To connect dozens/hundreds of VPCs transitively, use **AWS Transit Gateway (TGW)**.

**21. Site-to-Site VPN vs AWS Direct Connect?**
- **Site-to-Site VPN** is an encrypted IPSec tunnel over the public internet (fast to deploy, ~1.25 Gbps/tunnel). **Direct Connect** is a dedicated physical fiber line (consistent 1–100 Gbps latency, takes weeks/months).

**22. Alias Record vs CNAME in Route 53?**
- **Alias** works on the root apex domain (`example.com`), points natively to AWS resources (ALB, CloudFront, S3), and queries are free. **CNAME** cannot be used on the zone apex.

**23. Scenario: An EC2 instance in a Public Subnet cannot reach the internet. What 4 things do you check?**
1. Route table has `0.0.0.0/0 -> igw-xxx`?
2. Instance has a **Public IP / Elastic IP**?
3. Subnet **NACL** allows outbound + inbound ephemeral ports (`1024-65535`)?
4. **Security Group** allows outbound traffic?

---

## Section 4: Amazon Database Questions (RDS, Aurora, DynamoDB, Redshift, ElastiCache)

**24. RDS Multi-AZ vs RDS Read Replica?**
- **Multi-AZ** is for **High Availability / DR** (synchronous replication to standby in another AZ, automatic failover, standby is not readable). **Read Replicas** are for **scaling reads** (asynchronous replication, own endpoint, can be cross-region).

**25. Why choose Amazon Aurora over standard RDS MySQL/PostgreSQL?**
- Aurora stores **6 copies across 3 AZs**, auto-scales storage up to **128 TB**, is up to 3x–5x faster, and supports **Aurora Serverless v2** and **Global Databases** (<1s cross-region replication).

**26. Why do AWS Lambda functions need RDS Proxy?**
- High-concurrency Lambdas open thousands of direct DB connections, exhausting RDS `max_connections`. **RDS Proxy** pools and shares connections safely.

**27. In DynamoDB, why avoid `Scan` in production?**
- `Scan` reads every item in the whole table (slow & expensive RCUs). Design Partition Keys, Sort Keys, and **GSIs** to use **`Query`** or **`GetItem`** instead.

**28. LSI vs GSI in DynamoDB?**
- **LSI (Local Secondary Index)**: Same Partition Key, different Sort Key, **must be created when creating the table** (max 5). **GSI (Global Secondary Index)**: Different Partition/Sort Key, can be added/deleted anytime (max 20).

**29. When do you use Amazon Redshift vs Amazon RDS?**
- **RDS** is for **OLTP** (row-level app transactions: insert/update an order). **Redshift** is a columnar **OLAP Data Warehouse** for fast SQL aggregations across billions of historical rows.

**30. Redis vs Memcached in Amazon ElastiCache?**
- Choose **Redis / Valkey** for persistence, Multi-AZ failover, complex data types (Sorted Sets for leaderboards), and Pub/Sub. Choose **Memcached** for simple multi-threaded ephemeral key-value caching.

---

## Section 5: IAM, Security, Serverless & DevOps

**31. What happens if an IAM policy has both an `Allow` and an `Explicit Deny`?**
- **Explicit Deny always wins.**

**32. How do Service Control Policies (SCPs) work?**
- SCPs (in AWS Organizations) set the **maximum permission boundary** for member accounts (even restricting the member account's Root User). They never grant permissions by themselves.

**33. Secrets Manager vs SSM Parameter Store?**
- **Secrets Manager** has built-in **automatic rotation** (`$0.40/secret/mo`). **SSM Parameter Store** is **free** (Standard tier) for config and static encrypted secrets.

**34. How do security teams detect and investigate a compromised IAM key ("How did they come to know?")?**
- **Detection**: Amazon GuardDuty alert / AWS Billing anomaly / GitHub secret scan alert.
- **Investigation**: Filter **CloudTrail** by Access Key ID / Source IP (`RunInstances`, `CreateUser`) + inspect **VPC Flow Logs**.
- **Remediation**: Revoke key & STS sessions immediately, quarantine compromised EC2 with an empty Security Group + EBS snapshot, rotate secrets.

**35. How do you avoid Lambda Cold Starts?**
- Enable **Provisioned Concurrency**, keep packages slim, and initialize SDK/DB clients outside `lambda_handler`.

**36. SQS vs SNS vs EventBridge?**
- **SQS**: Pull queue buffering work for consumers (DLQ, retries). **SNS**: Push fan-out to many subscribers (`SNS -> multiple SQS`). **EventBridge**: JSON content-based event routing & cron schedules.

**37. ECS Fargate vs EKS?**
- **ECS Fargate**: Simplest AWS-native serverless containers. **EKS**: Managed Kubernetes for teams using Helm, K8s CRDs, or multi-cloud portability.

**38. How do you deploy updates with zero downtime and instant rollback in AWS?**
- **Blue/Green deployment** (CodeDeploy + ALB Target Groups or Elastic Beanstalk URL swap).

**39. How do you secure GitHub Actions deploying to AWS without storing Access Keys?**
- Use **GitHub Actions OIDC** (`aws-actions/configure-aws-credentials@v4`) assuming an IAM Role scoped to your exact repo/branch.

**40. Scenario: An ALB returns `502 Bad Gateway` vs `504 Gateway Timeout`. What's the difference?**
- **`502`**: Target returned a malformed HTTP response or crashed/closed connection early. **`504`**: Target timed out (SG blocked traffic from `ALB-SG`, slow DB query, or backend exceeded ALB idle timeout).
