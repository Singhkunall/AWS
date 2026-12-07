# 40+ AWS Interview Questions & Answers (Beginner -> Architect)

---

## Section 1: IAM & Security

**1. What is the difference between an IAM User, Group, and Role?**
- An **IAM User** is a permanent identity with long-term credentials. A **Group** organizes users to attach shared policies. A **Role** provides temporary STS credentials assumed by trusted identities (EC2, Lambda, cross-account users, GitHub OIDC) and has no permanent password or access keys.

**2. What happens if an IAM User has an `Allow` in one policy and an `Explicit Deny` in another?**
- **Explicit Deny always wins.** AWS evaluates explicit denies first; if any matching statement says `Deny`, access is rejected immediately.

**3. How do Service Control Policies (SCPs) differ from IAM Policies?**
- SCPs (in AWS Organizations) define the **maximum permission boundary** for an entire member account or OU. They **never grant** permissions by themselves—an action must be allowed by BOTH the SCP and the identity/resource policy. SCPs even restrict the member account's Root User.

**4. How do you allow an EC2 instance in Account A to access an S3 bucket in Account B without access keys?**
- Either attach an IAM Role to the EC2 in Account A and add a **cross-account S3 Bucket Policy** in Account B granting that Role ARN access (or use `sts:AssumeRole` into a Role in Account B).

**5. Secrets Manager vs SSM Parameter Store: when do you pick each?**
- Choose **Secrets Manager** when you need built-in **automatic credential rotation** (e.g., RDS passwords every 30 days). Choose **SSM Parameter Store** (`SecureString` with KMS) for app config and static secrets where cost matters (Standard tier is free).

**6. How does AWS KMS Envelope Encryption work?**
- KMS generates a Data Key (plaintext + encrypted copy). Your app encrypts large payloads locally using the plaintext Data Key, discards the plaintext key from memory, and stores the encrypted data alongside the encrypted Data Key.

**7. Why should you enforce IMDSv2 on EC2?**
- IMDSv1 uses simple `GET` requests (`169.254.169.254`), making it vulnerable to Server-Side Request Forgery (SSRF) attacks stealing IAM role credentials. IMDSv2 requires a session token via `PUT` with a custom header and TTL, blocking most SSRF exploits.

---

## Section 2: Networking & VPC

**8. What makes a Subnet "Public" vs "Private" in AWS?**
- A **Public Subnet** has a Route Table entry sending `0.0.0.0/0` to an **Internet Gateway (IGW)**. A **Private Subnet** has no route to an IGW; outbound internet traffic (if needed) routes through a **NAT Gateway** located in a public subnet.

**9. Compare Security Groups and Network ACLs.**
- Security Groups are **stateful** (return traffic auto-allowed), **Allow-only**, and operate at the **ENI/instance level**. NACLs are **stateless** (require explicit inbound + outbound rules including ephemeral ports `1024-65535`), support **Allow & Deny** rules evaluated in rule-number order, and operate at the **subnet level**.

**10. An EC2 instance in a private subnet needs to download files from S3 without paying NAT Gateway data processing fees. How?**
- Create an **S3 Gateway VPC Endpoint** and attach it to the private subnet's Route Table. It is **free** and keeps traffic inside the AWS backbone.

**11. Why can't VPC Peering work between `A <-> B` and `B <-> C` to let `A` reach `C`?**
- VPC Peering is **non-transitive**. To connect many VPCs transitively at scale, use **AWS Transit Gateway (TGW)**.

**12. How do you connect an on-premises data center to AWS with consistent 10 Gbps latency?**
- Use **AWS Direct Connect (DX)** (dedicated physical fiber), optionally backed up by an IPSec **Site-to-Site VPN** for high availability.

**13. Alias Record vs CNAME in Route 53?**
- An **Alias** record works at the root/apex domain (`example.com`), points natively to AWS resources (ALB, CloudFront, S3), and queries to AWS targets are free. A **CNAME** cannot be used on the zone apex.

---

## Section 3: Compute, Load Balancing & Storage

**14. When would you choose an NLB over an ALB?**
- Choose **NLB** for Layer 4 TCP/UDP/TLS traffic, ultra-low microsecond latency, millions of requests/sec, preserving source client IP natively, or when you need **static IP addresses** per AZ. Choose **ALB** for Layer 7 HTTP/HTTPS path/host/header routing or Lambda targets.

**15. How can engineers SSH into private EC2 instances with zero open inbound ports and no Bastion host?**
- Use **AWS Systems Manager (SSM) Session Manager** with the `AmazonSSMManagedInstanceCore` IAM role. Sessions are authenticated via IAM and logged to CloudTrail/S3.

**16. When should you use `gp3` vs `io2` EBS volumes?**
- Use **`gp3`** as the default for almost all workloads (3,000 IOPS & 125 MB/s baseline, tunable independently). Use **`io2` / `io2 Block Express`** for mission-critical sub-millisecond DBs needing >16,000 IOPS, 99.999% durability, or EBS Multi-Attach.

**17. Compare S3, EBS, and EFS.**
- **S3**: Regional object storage via HTTP API (11 nines durability, unlimited scale, cannot mount as OS disk).
- **EBS**: Single-AZ block storage attached to EC2 (OS root disk, databases).
- **EFS**: Multi-AZ POSIX NFSv4 shared file system mounted concurrently by many EC2/ECS/Lambda instances.

**18. How do you serve private S3 website assets globally over HTTPS?**
- Keep S3 **100% private** (`Block All Public Access = ON`), put **Amazon CloudFront** in front with **Origin Access Control (OAC)**, attach an **ACM certificate in `us-east-1`**, and optionally add **AWS WAF**.

**19. What happens to data on an EC2 Instance Store vs EBS when you Stop vs Terminate an instance?**
- **Instance Store** is ephemeral: data survives a *reboot*, but is **lost** on *Stop*, *Hibernate*, or *Terminate*. **EBS** persists across *Stop/Start* (and survives *Terminate* if `DeleteOnTermination` is `false`).

---

## Section 4: Databases, Serverless & Containers

**20. RDS Multi-AZ vs RDS Read Replica?**
- **Multi-AZ** is for **High Availability / DR** (synchronous replication to standby in another AZ, automatic failover, standby is not readable). **Read Replicas** are for **read scaling** (asynchronous replication, separate endpoints, can be cross-region).

**21. Why do serverless Lambda functions need RDS Proxy when talking to PostgreSQL/MySQL?**
- Thousands of concurrent Lambda invocations each open new TCP DB connections, quickly exhausting the RDS `max_connections` limit. **RDS Proxy** pools and multiplexes connections efficiently.

**22. In DynamoDB, why should you avoid `Scan` in production?**
- `Scan` reads every single item in the entire table (consuming massive RCUs and latency). Design Partition Keys, Sort Keys, and GSIs to use **`Query`** or **`GetItem`** instead.

**23. How do you prevent Lambda Cold Starts for latency-sensitive APIs?**
- Enable **Provisioned Concurrency**, minimize deployment package size/dependencies, avoid placing Lambda inside a VPC unless needed (though Hyperplane ENIs reduced VPC cold starts dramatically), and reuse SDK clients outside `lambda_handler`.

**24. When would you choose SQS vs SNS vs EventBridge?**
- **SQS**: Buffer work for asynchronous worker consumers (rate-leveling, retries, DLQ).
- **SNS**: Push fan-out to many subscribers simultaneously (`SNS -> multiple SQS`).
- **EventBridge**: Smart JSON content-based event routing across AWS services, SaaS partners, and microservices.

**25. ECS Fargate vs EKS: how do you decide?**
- Choose **ECS Fargate** for fastest AWS-native container orchestration with zero cluster/node management. Choose **EKS** when the team already uses Kubernetes/Helm, needs K8s CRDs/operators, or requires cloud-agnostic portability.

---

## Section 5: Architecture, DevOps & Troubleshooting Scenarios

**26. Scenario: Your web app behind an ALB shows `502 Bad Gateway` or `504 Gateway Timeout`. How do you debug?**
- **`502`**: Target returned malformed HTTP response or closed connection early -> check app logs & ALB health check logs.
- **`504`**: Target timed out -> check if app SG allows traffic from `ALB-SG`, check if target is overloaded (CPU/DB lock), or if ALB idle timeout (default 60s) is shorter than backend processing time.

**27. Scenario: An EC2 instance cannot reach the internet even though it is in a Public Subnet. Check what?**
1. Route table has `0.0.0.0/0 -> igw-xxx`?
2. Instance has a **Public IP** or Elastic IP?
3. Subnet's **NACL** allows outbound + inbound ephemeral ports (`1024-65535`)?
4. Security Group allows outbound traffic?

**28. Scenario: You need to deploy changes with zero downtime and instant rollback on ECS/EC2.**
- Use **Blue/Green deployment** via AWS CodeDeploy + ALB Target Groups (`Blue` = v1, `Green` = v2). Shift traffic gradually or all-at-once; keep Blue running briefly for instant rollback.

**29. Scenario: A critical app must survive an entire AWS Region outage with RTO < 5 mins and RPO < 1 min.**
- Use **Aurora Global Database** (or **DynamoDB Global Tables**) replicated cross-region + **Pilot Light / Warm Standby** compute + **Route 53 Failover** health checks.

**30. Scenario: How do you secure GitHub Actions deploying Terraform to AWS?**
- Configure **GitHub Actions OIDC** with an AWS IAM OIDC Identity Provider trusting only your repo/branch—eliminating static IAM access keys completely—and store Terraform state in an encrypted S3 bucket with state locking.
