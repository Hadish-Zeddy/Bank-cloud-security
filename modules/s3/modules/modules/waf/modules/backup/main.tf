resource "aws_backup_vault" "main" {
  name        = "${var.name_prefix}-vault"
  kms_key_arn = var.kms_key_arn
}

resource "aws_backup_plan" "daily" {
  name = "${var.name_prefix}-daily-plan"

  rule {
    rule_name         = "daily-35d"
    target_vault_name = aws_backup_vault.main.name
    schedule          = "cron(0 2 * * ? *)"
    lifecycle { delete_after = 35 }
  }
}

resource "aws_backup_selection" "targets" {
  iam_role_arn = var.iam_role_arn
  name         = "${var.name_prefix}-selection"
  plan_id      = aws_backup_plan.daily.id
  resources    = var.resource_arns
}