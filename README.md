# 🚀 Real-Time E-Commerce Streaming Pipeline (AWS & Terraform)

## Project Overview

This project demonstrates an end-to-end, serverless streaming data architecture designed to ingest, process, and analyze high-velocity e-commerce events in real-time. Built from scratch with a focus on scalability and cost-optimization (AWS Free Tier friendly), the entire infrastructure is managed via Terraform (Infrastructure as Code).


## 🏗️ Architecture & Technology Stack

**Producer:** A Python simulation script utilizing boto3 and Faker to generate unbounded streams of e-commerce transactions (views, cart adds, purchases).

**Ingestion:** Amazon Kinesis Data Streams (On-Demand) acting as the high-throughput entry point for raw data.

**Processing:** AWS Lambda serverless function triggered by Kinesis shards, performing Base64 decoding and dynamic data partitioning.

**Storage (Data Lake):** Amazon S3 organized by date-based partitions (year/month/day) to optimize query efficiency and lower storage costs.

**Analytics:** AWS Glue Crawler and Data Catalog for automated schema discovery, enabling SQL-based insights via Amazon Athena.

**Automation:** Full lifecycle management (Create/Update/Destroy) via Terraform.


## 🛠️ Key Technical Challenges Solved

#### 1. The "Cold Start" & Trigger Management

    Faced initial hurdles with Lambda triggers not processing existing data. Resolved by configuring the starting_position to LATEST and implementing retry logic in the Python producer to ensure zero data loss during infrastructure spin-up.

#### 2. IAM Cross-Service Security

    Implemented the Principle of Least Privilege by engineering custom IAM Trust Policies. This allowed AWS Glue and Lambda to securely assume roles and interact with S3 and Kinesis without over-exposing the account.

#### 3. Cost-Effective Data Partitioning

    By implementing a date-partitioned folder structure in S3, I ensured that Amazon Athena only scans relevant data subsets per query, significantly reducing compute costs compared to a "flat" data lake.

## 🛠️ Technical Experience & Impact
* **Infrastructure Automation (IaC)**

    Architected and deployed a serverless end-to-end streaming data pipeline using Terraform to automate the lifecycle of AWS Kinesis, Lambda, S3, and Glue.

* **Real-Time Data Ingestion**

    Developed a Python-based producer using the boto3 library to simulate high-velocity e-commerce event streams (views, carts, purchases) into Amazon Kinesis.

* **Serverless Stream Processing**

    Engineered an AWS Lambda consumer to process real-time records, implementing Base64 decoding and dynamic S3 partitioning (Year/Month/Day) to optimize downstream query performance.

* **Data Lake & Analytics**

    Implemented a Schema-on-Read layer by configuring AWS Glue Crawlers and a Data Catalog, enabling immediate serverless SQL-based analytics via Amazon Athena.

* **Infrastructure Troubleshooting**

    Resolved complex cloud challenges, including IAM trust relationship failures and provider dependency locks, to ensure 100% data integrity from producer to data lake.