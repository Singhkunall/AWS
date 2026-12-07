# 05 — Databases & Analytics

Choosing the right database for the access pattern is a core AWS Solutions Architect skill.

---

## 1. AWS Database Decision Matrix

| Workload / Pattern | AWS Service | Category |
| :--- | :--- | :--- |
| Standard relational SQL, ACID transactions, joins | **Amazon RDS** (PostgreSQL, MySQL, MariaDB, Oracle, SQL Server) | OLTP Relational |
| High-performance cloud-native SQL, auto-scaling storage | **Amazon Aurora** (PostgreSQL / MySQL compatible) | OLTP Relational |
| Key-value / document at massive scale, single-digit ms latency | **Amazon DynamoDB** | NoSQL (Key-Value) |
| Sub-millisecond caching, session store, leaderboards | **Amazon ElastiCache** (Redis OSS / Valkey / Memcached) | In-Memory Cache |
| Petabyte-scale SQL Data Warehouse / BI | **Amazon Redshift** | OLAP Analytics |
| Full-text search, log analytics, fuzzy matching | **Amazon OpenSearch Service** | Search Engine |
| Social graphs, fraud rings, knowledge graphs | **Amazon Neptune** | Graph DB |
| Time-series IoT metrics / DevOps telemetry | **Amazon Timestream** | Time-Series |
| Serverless SQL queries directly on S3 files | **Amazon Athena** | Serverless Query |

---

## 2. Amazon RDS vs Amazon Aurora

### Amazon RDS
Managed relational DB where AWS handles OS patching, automated backups, and failover.
- **Multi-AZ (High Availability / DR)**:
  - **Synchronous** replication to a standby in another AZ.
  - Same DNS endpoint; automatic failover in ~60–120 seconds.
  - Standby is **NOT** readable (except in Multi-AZ DB Cluster with 2 readable standbys).
- **Read Replicas (Scaling Reads)**:
  - **Asynchronous** replication (up to 15 in RDS, same or cross-region).
  - Each replica has its own endpoint for read-heavy queries (`SELECT`).
- **RDS Proxy**: Pools & shares DB connections for serverless apps (Lambda) so thousands of Lambdas don't exhaust `max_connections`.

### Amazon Aurora
AWS's cloud-native relational database: **5x faster than MySQL, 3x faster than PostgreSQL**, storage auto-scales from 10 GB up to **128 TB** in 10 GB increments!
- Stores **6 copies of data across 3 AZs** (tolerates loss of 2 copies without losing write availability, 3 copies without losing read availability).
- **Aurora Serverless v2**: Scales capacity (ACUs) instantaneously in fractions of a second for spiky or unpredictable workloads.
- **Aurora Global Database**: 1 primary region + up to 5 secondary read regions with **<1 second replication latency** and <1 minute RPO/RTO promotion.

---

## 3. Amazon DynamoDB Deep Dive

Serverless, fully managed NoSQL key-value & document database with single-digit millisecond latency at any scale.

### Keys & Indexes
- **Partition Key (PK)** only: Unique item identifier (`UserId`), hashed to determine physical storage partition.
- **Composite Key (PK + Sort Key / SK)**: `PK` groups items (`CustomerId`), `SK` sorts them (`OrderDate#OrderId`), enabling fast range queries (`begins_with`, `between`).
- **LSI (Local Secondary Index)**: Same PK, different SK. Must be created **at table creation time** (max 5).
- **GSI (Global Secondary Index)**: Different PK and optional SK. Can be added/deleted anytime (max 20).

### Capacity Modes
- **On-Demand**: Pay per request (WCU/RCU). Ideal for unpredictable/spiky traffic or new apps.
- **Provisioned**: Set RCUs/WCUs (+ Auto Scaling). Up to 7x cheaper for steady predictable traffic.
  - `1 RCU` = 1 strongly consistent read/sec (up to 4 KB) OR 2 eventually consistent reads/sec.
  - `1 WCU` = 1 write/sec (up to 1 KB).

### Power Features
- **DAX (DynamoDB Accelerator)**: In-memory cache reducing read latency from milliseconds to **microseconds**.
- **DynamoDB Streams**: Ordered log of item changes (`INSERT`, `MODIFY`, `REMOVE`) -> trigger Lambda for event-driven workflows or replication.
- **Global Tables**: Multi-region, **Active-Active** replication across AWS Regions.
- **TTL (Time to Live)**: Automatically expire/delete old items (sessions, logs) at **zero WCU cost**.

See CLI examples in [dynamodb-commands.sh](examples/dynamodb-commands.sh).

---

## 4. Amazon ElastiCache: Redis vs Memcached

| Feature | Redis / Valkey | Memcached |
| :--- | :--- | :--- |
| **Persistence & Snapshots** | Yes (AOF/RDB, Multi-AZ auto-failover) | No (pure ephemeral cache) |
| **Data Structures** | Strings, Lists, Sets, Sorted Sets (Leaderboards), Pub/Sub | Simple key-value strings only |
| **Multi-threaded** | Mostly single-threaded (Cluster mode shards) | Multi-threaded out of the box |
| **Use Case** | Production caching, sessions, rate limiting, Pub/Sub | Simple horizontal object caching |

---

## 5. Analytics & Big Data Pipeline

```mermaid
flowchart LR
    Src["App Logs / IoT / DBs"] --> Kinesis["Kinesis Data Streams / Firehose"]
    Kinesis --> S3["Amazon S3 (Data Lake)"]
    S3 --> Glue["AWS Glue (ETL + Data Catalog)"]
    Glue --> Athena["Amazon Athena (Presto SQL on S3)"]
    Glue --> Redshift["Amazon Redshift (Data Warehouse)"]
    Athena --> QS["Amazon QuickSight (BI Dashboards)"]
    Redshift --> QS
```

- **Amazon Kinesis Data Streams**: Real-time streaming ingestion (shard-based, 24h–365d retention, consumers: Lambda, Fargate, Analytics).
- **Amazon Data Firehose**: Near-real-time managed delivery straight to S3, Redshift, OpenSearch (auto-batching & Parquet conversion).
- **AWS Glue**: Serverless Spark ETL + **Glue Data Catalog** (schema discovery via Crawlers).
- **Amazon Athena**: Pay **$5 per TB scanned** — **always store data in Parquet/ORC + partition by date (`year=/month=/day=`)** to slash costs by 90%+!
- **Amazon Redshift**: Columnar MPP Data Warehouse; **Redshift Spectrum** queries S3 directly without loading data first. See the complete **[Amazon Redshift Deep Dive & Warehouse Setup Demo](redshift-demo.md)**!
