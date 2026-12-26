# Cloud Security for a Microservices Banking Application

Educational e-commerce + simulated banking API with DevSecOps automation.
**Not for real money, real bank integrations, payment-card data, or production banking.**

## Run locally
```bash
cd app
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
uvicorn main:app --reload
```
Browse http://127.0.0.1:8000/docs.

Endpoints: `GET /health`, `GET /products`, `POST /products`, `POST /customers`,
`POST /accounts`, `GET /accounts/{id}`, `POST /accounts/{id}/deposit`,
`POST /accounts/{id}/transfer`, `POST /orders`.

SQLite is the local default. Set `DATABASE_URL` for PostgreSQL. Use fictitious test data only.
The demo endpoints are intentionally unauthenticated; do not expose publicly.

## DevSecOps
GitHub Actions runs pytest, pip-audit, Gitleaks, Semgrep, Trivy filesystem scanning,
Docker build, and Terraform format/validation when Terraform files are added.
AWS deployment and OIDC are deliberately not enabled until the AWS IAM role and
protected GitHub environments are configured.

## Roadmap
1. Add authentication, authorization, idempotency and a durable double-entry ledger.
2. Bootstrap encrypted/versioned remote Terraform state.
3. Build multi-AZ VPC, public/app/database subnets, routing, SGs, endpoints and flow logs.
4. Add ECR, ECS Fargate, RDS PostgreSQL, KMS and Secrets Manager.
5. Add Route 53, CloudFront, WAF, ALB and ACM.
6. Add CloudTrail, GuardDuty, Security Hub, CloudWatch and centralized audit logs.
7. Configure GitHub OIDC, PR Terraform plans and approval-gated deployment.

NAT Gateways, RDS, ALB, ECS and security services can incur AWS charges. Start small
and destroy lab resources when finished. Never commit credentials, `.env` files or Terraform state.
