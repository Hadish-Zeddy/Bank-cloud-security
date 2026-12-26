output "cloudfront_waf_web_acl_arn" {
  description = "CloudFront-scoped WAF web ACL ARN; associate it with CloudFront."
  value       = aws_wafv2_web_acl.cloudfront.arn
}

output "cloudfront_waf_web_acl_id" {
  description = "CloudFront-scoped WAF web ACL ID."
  value       = aws_wafv2_web_acl.cloudfront.id
}
