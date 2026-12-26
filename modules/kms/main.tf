resource "aws_kms_key" "platform" {
  description             = "CMK for ${var.name_prefix} data, logs, and backups"
  enable_key_rotation     = true
  deletion_window_in_days = 30
}

resource "aws_kms_alias" "platform" {
  name          = "alias/${var.name_prefix}-cmk"
  target_key_id = aws_kms_key.platform.key_id
}