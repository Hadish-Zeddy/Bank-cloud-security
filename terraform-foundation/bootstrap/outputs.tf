output "state_bucket_name" {
  description = "S3 bucket for dev backend."
  value       = aws_s3_bucket.terraform_state.id
}
output "state_bucket_arn" {
  description = "Terraform state bucket ARN."
  value       = aws_s3_bucket.terraform_state.arn
}
