# modules/cloudtrail/main.tf
resource "aws_cloudtrail" "main" {
  name                          = "${var.name_prefix}-trail"
  s3_bucket_name                = var.s3_bucket_name
  include_global_service_events = true
  is_multi_region_trail         = true
  enable_log_file_validation    = true
  kms_key_id                    = var.kms_key_arn
  cloud_watch_logs_group_arn    = "${var.log_group_arn}:*"
}

# modules/guardduty/main.tf
resource "aws_guardduty_detector" "main" {
  enable = true
}