Production-oriented AWS infrastructure managed with Terraform. This repository provisions a secure API platform using AWS best practices, encryption, private networking, centralized logging, monitoring, and disaster recovery controls.

Architecture
The platform includes:

Amazon API Gateway
AWS WAF with managed rules and rate limiting
Amazon ECS on AWS Fargate
Amazon RDS for PostgreSQL
Virtual Private Cloud across three Availability Zones
Private subnets for ECS and RDS
NAT gateways and VPC endpoints
AWS KMS customer-managed encryption keys
Amazon S3 encrypted storage
AWS Secrets Manager
AWS CloudTrail
Amazon GuardDuty
Amazon CloudWatch logs, metrics, and alarms
AWS Backup
Least-privilege IAM roles
GitHub Actions deployment using AWS OIDC

# Repository structure

.
├── environments/
│   ├── dev/
│   ├── staging/
│   └── prod/
├── modules/
│   ├── api-gateway/
│   ├── backup/
│   ├── cloudtrail/
│   ├── ecs/
│   ├── guardduty/
│   ├── iam/
│   ├── kms/
│   ├── monitoring/
│   ├── networking/
│   ├── rds/
│   ├── s3/
│   ├── secrets-manager/
│   └── waf/
├── docs/
├── policies/
└── .github/workflows/

# Prerequisites
Install and configure:

Terraform 1.6 or later
AWS CLI
An AWS account with appropriate deployment permissions
Git
Docker, if building application images
The default AWS Region is af-south-1. Change it in the relevant environment variables if required.

Before deployment
Create the Terraform state S3 bucket.
Create the Terraform state locking table.
Update the backend configuration in each environment.
Configure AWS authentication locally or through GitHub Actions OIDC.
Review all variables and security settings.
Confirm the AWS cost impact of NAT gateways, Multi-AZ RDS, backups, and logging.
Do not commit:

AWS access keys
Terraform state files
Database passwords
Secret values
Private certificates
Unencrypted configuration files
Deployment
Change to the required environment:

cd environments/dev

Initialize Terraform:
terraform init

Format and validate the configuration:
terraform fmt -recursive
terraform validate

Review the planned changes:
terraform plan -out=tfplan

Apply only after reviewing the plan:
terraform apply tfplan

To remove an environment, first confirm that backups and required data have been preserved:
terraform destroy


Production destruction should require an explicit approval process.

Security recommendations
Use separate AWS accounts for development, staging, and production.
Restrict deployment roles to approved GitHub repositories and branches.
Enable multi-factor authentication for human users.
Use private subnets for ECS tasks and RDS.
Keep RDS deletion protection enabled in production.
Rotate secrets regularly.
Review CloudTrail, GuardDuty, and CloudWatch findings.
Test backup restoration periodically.
Apply Terraform changes through pull requests.
GitHub Actions
The recommended workflow uses GitHub Actions with AWS OpenID Connect authentication. Long-lived AWS access keys should not be stored in GitHub secrets.

Configure the following repository or environment variables as needed:

AWS account identifier
AWS Region
Terraform state bucket name
Terraform lock table name
Deployment environment
Container image URI
Protect the production branch and require code review before deployment.

Cost considerations
This configuration may incur charges for:

NAT gateways
Amazon RDS
ECS Fargate
Application and network logs
CloudTrail data events
AWS Backup storage
S3 storage and requests
Public IPv4 addresses
Always review the Terraform plan and AWS billing estimates before applying changes.

License
Add your preferred license before publishing this repository.
