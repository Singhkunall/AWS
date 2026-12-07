# 04 — Storage: Cloud Storage, S3, EBS, EFS & Hybrid

---

## 1. What is Cloud Storage?

**Cloud Storage** saves your files, backups, images, videos, and disks on remote, redundant servers accessed over the internet or private cloud network—scaling automatically without you buying hard drives.

### Cloud Storage Service Providers
| Provider | Object Storage | Block Storage | File Storage |
| :--- | :--- | :--- | :--- |
| **AWS** | **Amazon S3** | **Amazon EBS** | **Amazon EFS / FSx** |
| **Microsoft Azure** | Azure Blob Storage | Azure Managed Disks | Azure Files |
| **Google Cloud (GCP)** | Cloud Storage | Persistent Disk | Filestore |
| **Cloudflare** | Cloudflare R2 (Zero egress fees) | — | — |

### Cloud Storage Best Practices
1. **Block Public Access** by default (serve public files through **CloudFront + OAC**).
2. **Encrypt Data** at rest (SSE-S3 or SSE-KMS) and in transit (HTTPS/TLS).
3. **Enable Versioning** on important buckets to recover from accidental overwrites or ransomware.
4. **Automate Lifecycle Tiering** (`Standard -> Standard-IA -> Glacier -> Expire`) to cut costs by 70–90%.
5. **Follow the 3-2-1 Backup Rule**: 3 copies, 2 different media/tiers, 1 off-site/cross-region (**CRR**).

---

## 2. AWS Storage Types Overview

| Service | Type | Scope | Max Size | Primary Use Case |
| :--- | :--- | :--- | :--- | :--- |
| **Amazon S3** | Object Storage | Regional (replicated across >=3 AZs) | Unlimited (5 TB max single object) | Media, static assets, data lakes, backups |
| **Amazon EBS** | Block Storage | **Single AZ** (attach to 1 EC2) | 64 TB per volume | OS root volumes, databases on EC2 |
| **EC2 Instance Store** | Ephemeral Block | Physical host only | Varies by instance | Temporary scratch/cache (lost on stop!) |
| **Amazon EFS** | File Storage (NFSv4) | Multi-AZ Regional | Petabytes (auto-scales) | Shared Linux files across EC2/ECS/Lambda |
| **Amazon FSx** | Managed File Systems | Single or Multi-AZ | Terabytes–Petabytes | Windows SMB, HPC Lustre, NetApp ONTAP |

---

## 3. Amazon S3 Deep Dive (For Beginners -> Hero)

**S3 (Simple Storage Service)** stores files as **Objects** inside **Buckets**, with **99.999999999% (11 nines) durability**!
- **Bucket**: Top-level folder container with a **globally unique** name (`my-unique-app-bucket-2026`).
- **Object**: Your file (`data` + `key` like `movies/posters/inception.jpg` + `metadata` + `version ID`).
- **Strong Read-After-Write Consistency**: Immediately after uploading or deleting an object, every reader sees the latest change.

### S3 Storage Classes
| Storage Class | Min Duration | Retrieval Speed | Use Case |
| :--- | :--- | :--- | :--- |
| **Standard** | None | Milliseconds | Frequently accessed active data |
| **Intelligent-Tiering** | None | Milliseconds | Auto-moves objects when access patterns change |
| **Standard-IA** | 30 days | Milliseconds | Infrequent access, quick retrieval (backups) |
| **One Zone-IA** | 30 days | Milliseconds (1 AZ only) | Reproducible thumbnails / secondary copies (20% cheaper) |
| **Glacier Instant Retrieval** | 90 days | Milliseconds | Archive needing instant access (quarterly reports) |
| **Glacier Flexible Retrieval** | 90 days | 1 min – 12 hrs | Long-term archive |
| **Glacier Deep Archive** | **180 days** | 12 – 48 hrs | Lowest cost (~$0.00099/GB/mo), 7–10 yr compliance |

### Key S3 Features
- **Versioning**: Keeps every historical version of an object; deletes add a "Delete Marker" instead of destroying data.
- **Cross-Region Replication (CRR)**: Automatically copies every new object to a bucket in another AWS Region (for disaster recovery or low-latency global users). Requires **Versioning ON** on both buckets!
- **S3 Transfer Acceleration**: Speeds up large user uploads from anywhere in the world by routing traffic through the nearest **CloudFront Edge Location** over AWS's private backbone (`bucket.s3-accelerate.amazonaws.com`).
- **Pre-Signed URLs**: Temporary secure link (e.g., valid for 5 minutes) to download/upload a private S3 object.
- **Encryption**: SSE-S3 (default), SSE-KMS (audit trail), and TLS-only bucket policy ([s3-bucket-policy-tls-only.json](examples/s3-bucket-policy-tls-only.json)).
- **Lifecycle Policies**: See [s3-lifecycle-policy.json](examples/s3-lifecycle-policy.json).

---

## 4. Real-World Use Case: IMDb Media Storage

How does a huge media platform like **IMDb** (owned by Amazon) handle hundreds of millions of movie posters, actor headshots, and HD trailers?
1. **Raw Uploads -> S3 Standard**: Studios upload massive high-res trailers & posters into S3.
2. **Event-Driven Thumbnails**: S3 triggers **AWS Lambda** on upload to generate small/medium/large thumbnails.
3. **One Zone-IA for Regenerable Thumbnails**: Derived thumbnails can be recreated from the raw original, saving 20% in `One Zone-IA`.
4. **Glacier for Old Originals**: Raw 4K masters rarely touched after release move automatically via **S3 Lifecycle** to **Glacier**.
5. **CloudFront CDN in Front of S3**: Millions of visitors load posters from nearby Edge Locations in milliseconds while S3 stays private and cheap!

---

## 5. Demo: AWS S3 Complete Walkthrough

Follow these steps to master S3 end-to-end:

1. **Create a Bucket**:
   ```bash
   aws s3 mb s3://kunal-hero-demo-2026 --region ap-south-1
   ```
   *(In Console: S3 -> Create bucket -> keep **Block all public access = ON**).*
2. **Upload & Download Objects**:
   ```bash
   echo "Hello S3 Zero to Hero" > hello.txt
   aws s3 cp hello.txt s3://kunal-hero-demo-2026/docs/hello.txt
   aws s3 ls s3://kunal-hero-demo-2026/docs/
   ```
3. **Enable Versioning**:
   ```bash
   aws s3api put-bucket-versioning \
     --bucket kunal-hero-demo-2026 \
     --versioning-configuration Status=Enabled
   ```
   Upload `hello.txt` again with modified text -> inspect **Show versions** in Console to see both v1 and v2!
4. **Apply Lifecycle Rule**:
   - Console: Bucket -> **Management -> Create lifecycle rule** (or apply [s3-lifecycle-policy.json](examples/s3-lifecycle-policy.json)) to transition `logs/` to `Standard-IA` after 30 days and `Glacier` after 90 days.
5. **Test Cross-Region Replication (CRR)**:
   - Create a second bucket `kunal-hero-dr-2026` in `us-east-1` with **Versioning ON**.
   - On source bucket -> **Management -> Replication rules -> Create rule** -> pick destination bucket & let AWS create an IAM Replication Role.
   - Upload a new file to source -> watch it appear automatically in `us-east-1`!
6. **Enable Transfer Acceleration**:
   - Console: Bucket -> **Properties -> Transfer acceleration -> Edit -> Enable** (note the accelerated endpoint `bucket.s3-accelerate.amazonaws.com`).
7. **Generate a Pre-Signed URL (5-min temporary link)**:
   ```bash
   aws s3 presign s3://kunal-hero-demo-2026/docs/hello.txt --expires-in 300
   ```
8. **Cleanup**:
   ```bash
   aws s3 rb s3://kunal-hero-demo-2026 --force
   ```

---

## 6. EBS, EFS, FSx & Hybrid Storage

- **Amazon EBS**: Persistent block storage tied to **1 AZ**. Types: **`gp3`** (default SSD), `io2` (high-IOPS DBs), `st1`/`sc1` (HDD). Take **EBS Snapshots** to back up or move across AZs/Regions.
- **Amazon EFS**: Managed **NFSv4** shared Linux file system mountable across multiple AZs by EC2, ECS, and Lambda simultaneously.
- **Amazon FSx**: Managed SMB (`FSx for Windows`) or Lustre (`FSx for Lustre` for HPC/ML).
- **Hybrid**: **AWS Storage Gateway**, **DataSync**, and **Snowball Edge**.
