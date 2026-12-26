output "vpc_id" {
  description = "Development VPC ID."
  value       = aws_vpc.this.id
}
output "availability_zones" {
  description = "Availability Zones used."
  value       = local.availability_zones
}
output "public_subnet_ids" {
  description = "Public subnet IDs."
  value       = aws_subnet.public[*].id
}
output "application_subnet_ids" {
  description = "Private application subnet IDs."
  value       = aws_subnet.app[*].id
}
output "database_subnet_ids" {
  description = "Isolated database subnet IDs."
  value       = aws_subnet.database[*].id
}
output "application_security_group_id" {
  description = "Application SG ID."
  value       = aws_security_group.application.id
}
output "database_security_group_id" {
  description = "Database SG ID."
  value       = aws_security_group.database.id
}
