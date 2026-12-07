# 03 — Compute: EC2, Load Balancing & Auto Scaling

## 1. Amazon EC2 (Elastic Compute Cloud)

Virtual servers in AWS. Understanding instance families, pricing, metadata, and access patterns is critical.

### EC2 Instance Family Naming (`c6i.xlarge`)
- `c` = **Family** (Compute optimized)
- `6` = **Generation** (Newer = faster & cheaper per unit!)
- `i` = **Processor / Capability** (`i` = Intel, `a` = AMD, `g` = AWS Graviton ARM, `n` = high network, `d` = NVMe instance store)
- `xlarge` = **Size** (`nano`, `micro`, `small`, `medium`, `large`, `xlarge`, `2xlarge`, ...)

### Common Families
| Prefix | Category | Best For |
| :--- | :--- | :--- |
| **T** (`t3`, `t4g`) | Burstable General Purpose | Web apps, dev/test, small microservices (CPU credits) |
| **M** (`m6i`, `m7g`) | Balanced General Purpose | Application servers, mid-size DBs |
| **C** (`c6i`, `c7g`) | Compute Optimized | High-performance APIs, batch processing, gaming, ML inference |
| **R** (`r6i`, `r7g`) | Memory Optimized | In-memory caches (Redis), large relational DBs, analytics |
| **I / D** (`i4i`, `d3`) | Storage Optimized | High-IOPS NoSQL DBs, data warehousing |
| **P / G / Inf** (`g5`, `p4d`) | Accelerated Computing | GPU ML training/inference, graphics rendering |

> **Pro Tip**: **AWS Graviton (`t4g`, `m7g`, `c7g`)** ARM instances give up to **40% better price-performance** than x86 for Linux workloads!

---

## 2. EC2 Pricing Options

| Option | Savings | Commitment | Best Use Case |
| :--- | :--- | :--- | :--- |
| **On-Demand** | 0% (Baseline) | None (per second) | Short-term, unpredictable workloads |
| **Savings Plans** | Up to 72% | 1 or 3 yr $/hr spend | Flexible across instance families/regions (Compute SP) |
| **Reserved Instances (RI)** | Up to 72% | 1 or 3 yr specific instance | Steady-state predictable workloads (Standard vs Convertible) |
| **Spot Instances** | Up to 90% | None (can be reclaimed with **2-min warning**) | Batch jobs, CI/CD runners, stateless fault-tolerant workers |
| **Dedicated Hosts / Instances** | Premium | Physical server isolation | Per-socket software licenses (Windows/SQL/Oracle), strict compliance |

---

## 3. EC2 Bootstrapping, Metadata & Access

1. **AMI (Amazon Machine Image)**: Pre-configured OS + software snapshot (Region-specific!).
2. **User Data**: Shell script / cloud-init executed **once on first boot** as `root`. See [ec2-userdata-nginx.sh](examples/ec2-userdata-nginx.sh).
3. **Instance Metadata (IMDSv2)**: Query instance info from inside the EC2 (`169.254.169.254`). Always enforce **IMDSv2** (session-token based) to block SSRF attacks!
   ```bash
   TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600")
   curl -H "X-aws-ec2-metadata-token: $TOKEN" http://169.254.169.254/latest/meta-data/instance-id
   ```
4. **SSM Session Manager (Modern SSH Replacement)**:
   - Connect to private EC2 shells directly via IAM + AWS Console/CLI **without opening port 22**, without Bastion hosts, and without `.pem` keys!
   - Requires: `AmazonSSMManagedInstanceCore` IAM Role + SSM Agent (pre-installed on Amazon Linux 2023 & Ubuntu).

---

## 4. Placement Groups

- **Cluster**: Packs instances physically close in 1 AZ -> lowest latency, 10–100 Gbps networking (HPC).
- **Spread**: Spreads instances across distinct hardware racks (max 7 per AZ) -> critical apps where hardware failure must affect max 1 instance.
- **Partition**: Spreads across logical partitions of racks -> HDFS, Kafka, Cassandra.

---

## 5. Elastic Load Balancing (ELB)

| Feature | Application LB (ALB) | Network LB (NLB) | Gateway LB (GWLB) |
| :--- | :--- | :--- | :--- |
| **OSI Layer** | Layer 7 (HTTP/HTTPS, gRPC, WebSockets) | Layer 4 (TCP, UDP, TLS) | Layer 3 (IP packets) |
| **Routing** | Path (`/api/*`), Host (`api.site.com`), Headers, Query strings | Port & IP only | Transparent inline inspection |
| **Static IP** | No (DNS name only) | **Yes** (1 static/Elastic IP per AZ) | No |
| **Latency** | Milliseconds | **Ultra-low** (microseconds, millions req/sec) | Low |
| **Targets** | EC2, ECS, IP, **Lambda** | EC2, IP, **ALB** | Third-party firewalls/IDS |
| **X-Forwarded-For** | Yes (client IP in header) | Preserves source IP natively | N/A |

---

## 6. Auto Scaling Groups (ASG)

Automatically adds (`scale out`) or removes (`scale in`) EC2 instances based on demand and replaces unhealthy instances.

- **Launch Templates**: Replaces legacy Launch Configurations (versioned AMI, instance type, SG, IAM role, User Data).
- **Scaling Policies**:
  - **Target Tracking**: *"Keep average CPU at 50%"* (easiest & most common).
  - **Step / Simple Scaling**: *"If CPU > 80% for 2 mins, add 2 instances"*.
  - **Scheduled**: Scale up before 9 AM Monday rush.
  - **Predictive**: ML forecasts traffic spikes ahead of time.
- **Cooldown / Warm-up**: Prevents thrashing while new instances boot.
- **Health Checks**: Use **ELB Health Check** (not just EC2 status check) so failed app processes get replaced automatically.
