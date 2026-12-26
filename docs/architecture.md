# Architecture roadmap

## Current milestone
Single FastAPI learning service for catalogue, customers, accounts, simulated deposits/transfers
and orders. SQLite is local default; `DATABASE_URL` can point to PostgreSQL. CI tests and scans
source, dependencies and container build context.

## Target AWS architecture
Route 53 -> CloudFront + AWS WAF -> internet-facing ALB -> ECS Fargate in private application
subnets -> RDS PostgreSQL in isolated private database subnets.

Supporting services: ECR, IAM task roles, Secrets Manager, KMS, ACM, CloudWatch, CloudTrail,
GuardDuty, Security Hub, VPC Flow Logs and encrypted centralized S3 audit storage. Workforce
access uses IAM Identity Center. GitHub Actions assumes a narrowly scoped role via OIDC.

## Network segmentation
At least two Availability Zones. Public subnets contain ingress/load-balancing and optional NAT.
Application subnets host ECS tasks. Database subnets host RDS with no direct internet route.
Database security group permits PostgreSQL only from the application security group.

## Delivery sequence
1. Local API, tests, container and CI gates.
2. Authentication, authorization, idempotency and durable ledger semantics.
3. Terraform bootstrap and remote state; dev VPC, IAM and security groups.
4. RDS, Secrets Manager, KMS, ECR and ECS.
5. Route 53, CloudFront, WAF, ALB and ACM.
6. CloudTrail, GuardDuty, Security Hub, CloudWatch and centralized logs.
7. GitHub OIDC, PR plans, protected deployment environment and ECS rollout.
8. Staging tests, recovery exercises and production hardening.

This is an architecture learning exercise, not a production banking blueprint. Real services need
specialist security, legal, compliance, privacy, payment and reliability review.
