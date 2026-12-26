# Initial threat model

## Scope
Educational simulated commerce/banking API. No real financial or payment data.
Trust boundaries: public HTTP API, application process, database, container image,
GitHub CI and (future) AWS deployment role.

## Assets
Demo customer/account data, simulated balances and ledger entries, order records,
CI credentials, Terraform state and centralized audit logs.

## Threats and controls
| Threat | Initial control | Follow-up |
|---|---|---|
| Secret committed | Gitleaks; `.gitignore` | Secret rotation and push protection |
| Vulnerable dependency | pip-audit and Trivy | Update policy |
| Insecure code pattern | Semgrep | CodeQL and review |
| Unauthorized account access | Not implemented in demo | Authentication and object-level authorization |
| Balance race/manipulation | Demo ledger rows only | Atomic double-entry ledger, locks and idempotency |
| Database exposure | Local DB only | Private subnets and app-SG-only ingress |
| CI credential theft | No AWS keys in CI | OIDC and least-privilege IAM |
| Audit tampering | Not production-ready | Restricted centralized log archive |

## Explicit limitations
No authentication/authorization, rate limiting, fraud controls, robust double-entry ledger,
or production concurrency/idempotency protection. Never expose publicly or use for real funds.
