# Terraform infrastructure foundation

Two stages are provided: `bootstrap/` creates a private, encrypted, versioned S3 state bucket; `environments/dev/` creates a two-AZ VPC with public, private application and isolated database subnets.

No NAT Gateway, RDS, ALB or ECS is created in this first milestone. Private subnets have no default internet route; later workloads will need selected VPC endpoints or controlled egress.

## Prerequisites

- Terraform >= 1.5 and AWS CLI v2
- AWS credentials for a non-production account (prefer IAM Identity Center / AWS SSO)
- IAM permissions to create the listed S3 and VPC resources

## 1. Bootstrap remote state

Choose a globally unique bucket name. From the repository root:

```bash
cd terraform/bootstrap
terraform init
terraform fmt -recursive
terraform validate
terraform plan -var="state_bucket_name=YOUR-UNIQUE-BUCKET-NAME"
terraform apply -var="state_bucket_name=YOUR-UNIQUE-BUCKET-NAME"
terraform output
```

Review the plan before applying. The bucket has `prevent_destroy` enabled. Bootstrap state is local initially; keep it safe.

## 2. Initialize the dev remote backend

```bash
cd ../environments/dev
cp backend.hcl.example backend.hcl
```

Edit `backend.hcl` and replace the placeholder bucket name. Then:

```bash
terraform init -backend-config=backend.hcl
terraform fmt -recursive
terraform validate
terraform plan
```

Review the plan carefully. Apply only when ready to create AWS resources:

```bash
terraform apply
```

## 3. Inspect and destroy the dev network

```bash
terraform output
terraform destroy
```

Destroy only the dev network when finished. Keep the bootstrap bucket until state has been deliberately migrated or archived.

## Network notes

- Default region: `eu-west-1`; VPC CIDR: `10.20.0.0/16`.
- Two AZs by default; one /24 subnet per tier in each AZ.
- Database ingress permits TCP/5432 only from the application security group.
- Application security group has no ingress until an ALB is added.
- Security-group egress is permissive for this learning baseline and should be tightened later.
- State bucket blocks public access, enforces TLS, enables versioning and default encryption. S3 native lock files are enabled.

Educational foundation only, not a production banking blueprint. Review IAM, state access, key policy, logging, backups and compliance before production use.


## AWS WAF for CloudFront

The dev configuration creates a CloudFront-scoped AWS WAF web ACL in `us-east-1`.
AWS requires this region for WAF resources with `scope = "CLOUDFRONT"`, although
the VPC remains in `eu-west-1`.

Rules include AWS Managed Rules for common web exploits, known bad inputs and IP
reputation, plus an example per-IP rate limit of 2,000 requests in a five-minute
evaluation window. CloudWatch metrics and sampled requests are enabled.

The web ACL is not associated with a CloudFront distribution yet. When CloudFront
is added, set its `web_acl_id` to `cloudfront_waf_web_acl_arn`. Review managed-rule
behavior and tune the rate threshold before production. AWS WAF has ongoing
charges; check current AWS pricing before applying.
