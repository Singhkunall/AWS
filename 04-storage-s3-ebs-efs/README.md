# 04 — Storage: S3, EBS, EFS, FSx & Hybrid

## 1. Storage Types Overview

| Service | Type | Scope | Max Size | Primary Use Case |
| :--- | :--- | :--- | :--- | :--- |
| **Amazon S3** | Object Storage | Regional (replicated across >=3 AZs) | Unlimited (5 TB max single object) | Static assets, data lakes, backups, logs |
| **Amazon EBS** | Block Storage | **Single AZ** (attach to 1 EC2; Multi-Attach on io2) | 64 TB per volume | OS root volumes, databases on EC2 |
| **EC2 Instance Store** | Ephemeral Block | Physical host only | Varies by instance | Ultra-fast temporary scratch/cache (lost on stop!) |
| **Amazon EFS** | File Storage (NFSv4) | Multi-AZ Regional | Petabytes (auto-scales) | Shared Linux files across many EC2/ECS/Lambda |
| **Amazon FSx** | Managed File Systems | Single or Multi-AZ | Terabytes–Petabytes | Windows SMB (`FSx for Windows`), HPC (`Lustre`), NetApp (`ONTAP`) |

---

## 2. Amazon S3 Deep Dive

**S3 (Simple Storage Service)** guarantees **99.999999999% (11 nines) durability**!
- Bucket names are **globally unique** across all AWS accounts.
- S3 provides **Strong Read-After-Write Consistency** for all `PUT` and `DELETE` operations.

### S3 Storage Classes
| Storage Class | Durability | Availability | Min Storage Duration | Retrieval Fee | Use Case |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Standard** | 11 9s | 99.99% | None | None | Frequently accessed active data |
| **Intelligent-Tiering** | 11 9s | 99.9% | None (small monitoring fee) | None | Unknown or changing access patterns |
| **Standard-IA** | 11 9s | 99.9% | 30 days | Per GB | Infrequent access, rapid retrieval (backups) |
| **One Zone-IA** | 11 9s (1 AZ) | 99.5% | 30 days | Per GB | Reproducible backups / secondary copies (20% cheaper) |
| **Glacier Instant Retrieval** | 11 9s | 99.9% | 90 days | Per GB | Archive needing millisecond access (quarterly reports) |
| **Glacier Flexible Retrieval** | 11 9s | 99.99% | 90 days | Expedited (1–5m), Standard (3–5h), Bulk (5–12h) | Long-term archive |
| **Glacier Deep Archive** | 11 9s | 99.99% | **180 days** | Standard (12h), Bulk (48h) | Lowest cost (~$0.00099/GB/mo), 7–10 yr compliance |

### Essential S3 Features
- **Lifecycle Rules**: Automatically transition objects (`Standard -> Standard-IA -> Glacier -> Expire`) and delete incomplete multipart uploads. See [s3-lifecycle-policy.json](examples/s3-lifecycle-policy.json).
- **Versioning**: Protects against accidental deletes/overwrites (creates delete markers instead of erasing data). Required for Replication and Object Lock.
- **Encryption**:
  - **SSE-S3** (`AES-256`): Default on all new objects automatically, AWS-managed keys.
  - **SSE-KMS**: Audit trail in CloudTrail + key rotation + custom key policies.
  - **SSE-C**: You manage encryption keys on every API call.
  - **In-Transit**: Enforce HTTPS (`aws:SecureTransport: false` Deny). See [s3-bucket-policy-tls-only.json](examples/s3-bucket-policy-tls-only.json).
- **Pre-Signed URLs**: Time-limited URL allowing temporary upload/download of private S3 objects without making the bucket public.
- **Replication**: **CRR** (Cross-Region Replication for compliance/DR) and **SRR** (Same-Region Replication for log aggregation).
- **S3 Object Lock (WORM)**: Write-Once-Read-Many for SEC/FINRA compliance (Governance vs Compliance mode).
- **Performance Optimization**:
  - **Multipart Upload**: Recommended >100 MB, **required >5 GB**.
  - **S3 Transfer Acceleration**: Routes uploads through CloudFront Edge Locations for faster global uploads.
  - **Byte-Range Fetches**: Parallelize downloads or read only file headers.

---

## 3. Amazon EBS (Elastic Block Store)

Network-attached persistent block storage tied to a **single AZ**. (To move to another AZ/Region: take an **EBS Snapshot** -> stored in S3 -> create volume in target AZ/Region).

| Volume Type | Media | Max IOPS | Max Throughput | Use Case |
| :--- | :--- | :--- | :--- | :--- |
| **`gp3`** (General Purpose) | SSD | 16,000 | 1,000 MB/s | **Default choice** (3,000 IOPS & 125 MB/s baseline included, cheaper than `gp2`) |
| **`gp2`** (Legacy GP) | SSD | 16,000 | 250 MB/s | IOPS scales with size (3 IOPS/GB) |
| **`io2` / `io2 Block Express`** | SSD | 64,000 / 256,000 | 1,000 / 4,000 MB/s | Mission-critical sub-ms DBs (Oracle, SAP HANA), supports Multi-Attach |
| **`st1`** (Throughput Opt.) | HDD | 500 | 500 MB/s | Big data, Kafka, data warehouses (cannot be boot volume) |
| **`sc1`** (Cold HDD) | HDD | 250 | 250 MB/s | Lowest cost infrequent sequential data (cannot be boot volume) |

---

## 4. Amazon EFS (Elastic File System)

- **POSIX-compliant NFSv4** shared file system mountable by thousands of Linux EC2s, ECS tasks, and Lambda functions simultaneously across multiple AZs.
- **Performance Modes**: General Purpose (default) vs Max I/O.
- **Throughput Modes**: Elastic (recommended, pay per GB read/written), Bursting, Provisioned.
- **Storage Classes**: Standard, Infrequent Access (IA), Archive (up to 92% cheaper via Lifecycle Management).

---

## 5. Hybrid Storage & Data Migration

- **AWS Storage Gateway**:
  - **S3 File Gateway**: Local NFS/SMB cache backed by S3.
  - **Volume Gateway**: iSCSI block storage cached/stored in S3 + EBS snapshots.
  - **Tape Gateway**: Virtual Tape Library (VTL) replacing physical tape backups.
- **AWS Snow Family**:
  - **Snowball Edge**: Rugged 80 TB–210 TB suitcases for offline petabyte migration or edge compute when internet is slow/absent.
  - **Snowmobile**: Exabyte-scale shipping container truck (100 PB per truck).
- **AWS DataSync**: High-speed online data transfer over network/Direct Connect between on-prem NFS/SMB and S3/EFS/FSx.
