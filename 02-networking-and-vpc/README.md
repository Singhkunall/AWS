# 02 — Networking & Amazon VPC

Amazon Virtual Private Cloud (**VPC**) is your logically isolated virtual network in AWS. Understanding VPC is one of the highest-leverage skills in AWS.

---

## 1. CIDR & Subnetting Crash Course

IPv4 addresses are 32 bits (`4 octets x 8 bits`). A CIDR block like `10.0.0.0/16` fixes the first 16 bits and leaves `32 - 16 = 16` host bits (`2^16 = 65,536` IPs).

| CIDR | Total IPs | AWS Usable IPs (`-5`) | Typical Use |
| :--- | :--- | :--- | :--- |
| `/16` | 65,536 | 65,531 | Entire VPC (AWS max VPC size) |
| `/20` | 4,096 | 4,091 | Large subnet |
| `/24` | 256 | 251 | Standard subnet |
| `/28` | 16 | 11 | Smallest allowed AWS subnet |

> **Why 5 IPs reserved in every AWS subnet?**
> For `10.0.1.0/24`:
> - `.0` = Network address
> - `.1` = VPC Router
> - `.2` = AWS DNS server
> - `.3` = Reserved by AWS for future use
> - `.255` = Network broadcast address

---

## 2. Production 2-Tier VPC Architecture

```mermaid
flowchart TB
    Internet(("Internet")) <--> IGW["Internet Gateway (IGW)"]
    subgraph VPC["VPC (10.0.0.0/16)"]
        subgraph AZ1["Availability Zone A"]
            Pub1["Public Subnet (10.0.1.0/24) - ALB / NAT GW"]
            Priv1["Private Subnet (10.0.11.0/24) - App EC2 / ECS"]
            DB1["Isolated DB Subnet (10.0.21.0/24) - RDS"]
        end
        subgraph AZ2["Availability Zone B"]
            Pub2["Public Subnet (10.0.2.0/24) - ALB"]
            Priv2["Private Subnet (10.0.12.0/24) - App EC2 / ECS"]
            DB2["Isolated DB Subnet (10.0.22.0/24) - RDS Standby"]
        end
    end
    IGW <--> Pub1
    IGW <--> Pub2
    Pub1 -->|"NAT Gateway"| Priv1
    Pub1 -->|"NAT Gateway"| Priv2
```

### Core Components
1. **Internet Gateway (IGW)**: Horizontally scaled, redundant gateway connecting your VPC to the public internet (1 per VPC).
2. **Public Subnet**: A subnet whose Route Table has a route `0.0.0.0/0 -> igw-xxxx`.
3. **Private Subnet**: A subnet with **no direct route to IGW**. Outbound internet access (e.g., OS updates) goes via a **NAT Gateway** located in a **Public Subnet** (`0.0.0.0/0 -> nat-xxxx`).
4. **Route Tables**: Control where traffic leaves a subnet. Always matches the **most specific route** (longest prefix match), with `10.0.0.0/16 -> local` always present.
5. **Elastic IP (EIP)**: Static public IPv4 address. Remember: unattached EIPs or EIPs attached to stopped instances incur a small hourly charge!

---

## 3. Security Groups vs Network ACLs (NACLs)

| Feature | Security Group (SG) | Network ACL (NACL) |
| :--- | :--- | :--- |
| **Level** | Instance / ENI level | Subnet level |
| **Statefulness** | **Stateful** (return traffic automatically allowed) | **Stateless** (must explicitly allow both inbound AND outbound, including ephemeral ports `1024-65535`) |
| **Rules** | **Allow only** (implicit deny) | **Allow and Deny** rules |
| **Evaluation** | All rules evaluated before deciding | Rules evaluated in **number order** (lowest number first, e.g., `100` before `200`) |
| **Default** | Default SG allows all outbound, allows inbound from itself | Default NACL allows all inbound & outbound |
| **SG Chaining** | Yes (`App-SG` can allow traffic from `ALB-SG`) | No (IP CIDRs only) |

---

## 4. Connecting VPCs & On-Premises Networks

| Option | Use Case | Key Fact |
| :--- | :--- | :--- |
| **VPC Peering** | Direct 1-to-1 private connection between 2 VPCs (same or cross-account/region) | **Non-transitive** (`A-B` and `B-C` does NOT let `A` talk to `C`). CIDRs cannot overlap! |
| **AWS Transit Gateway (TGW)** | Hub-and-spoke connecting **dozens/hundreds of VPCs** + VPN/Direct Connect | Transitive hub, simplifies routing at scale |
| **VPC Gateway Endpoint** | Private access to **S3** and **DynamoDB** without internet/NAT | **Free!** Adds prefix list route to Route Table |
| **VPC Interface Endpoint (PrivateLink)** | Private ENI inside your subnet for 100+ AWS services (SQS, Secrets Manager, ECR) or SaaS | Charged hourly + per GB; keeps traffic on AWS backbone |
| **Site-to-Site VPN** | Encrypted IPSec tunnel over public internet to on-prem | Quick to set up (minutes), max ~1.25 Gbps per tunnel |
| **AWS Direct Connect (DX)** | Dedicated physical fiber from on-prem to AWS | Consistent bandwidth (1–100 Gbps), lower latency, takes weeks/months to provision |

---

## 5. VPC Flow Logs
Capture metadata about IP traffic going to/from ENIs (source/dest IP, port, protocol, `ACCEPT`/`REJECT`).
- Destination: **CloudWatch Logs**, **S3**, or **Kinesis Data Firehose**.
- Great for debugging *"Why is my connection timing out?"* (checks whether SG/NACL rejected packets).

---

## 6. Amazon Route 53 (DNS)

- **Hosted Zones**: Public (internet DNS) and Private (internal VPC DNS, e.g., `db.internal.company.local`).
- **Alias vs CNAME**:
  - **Alias** (AWS-specific): Works on zone apex (`example.com`), **free** for AWS targets (ALB, CloudFront, S3), auto-updates IPs.
  - **CNAME**: Cannot be used on root domain (`example.com`), only subdomains (`www.example.com`).
- **Routing Policies**:
  1. **Simple**: Single resource or random multiple IPs.
  2. **Weighted**: Split traffic by percentage (e.g., 90% v1 / 10% v2 canary testing).
  3. **Latency-Based**: Route users to the AWS Region with lowest latency.
  4. **Failover**: Active-Passive health-checked failover to DR region.
  5. **Geolocation**: Route based on user's country/continent (compliance/localization).
  6. **Geoproximity**: Route based on physical location + bias factor.
  7. **Multivalue Answer**: Up to 8 healthy records returned (client-side load balancing).

---

## Hands-On Lab
Check out [vpc-cli-setup.sh](labs/vpc-cli-setup.sh) to create a complete 2-AZ VPC with public/private subnets, IGW, and route tables via AWS CLI.
