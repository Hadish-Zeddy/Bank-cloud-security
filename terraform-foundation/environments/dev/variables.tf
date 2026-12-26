variable "aws_region" {
  description = "AWS region."
  type        = string
  default     = "eu-west-1"
}
variable "project_name" {
  description = "Project identifier."
  type        = string
  default     = "secure-commerce-bank"
}
variable "vpc_cidr" {
  description = "VPC IPv4 CIDR."
  type        = string
  default     = "10.20.0.0/16"
}
variable "availability_zone_count" {
  description = "Number of AZs (2 or 3)."
  type        = number
  default     = 2
  validation {
    condition     = var.availability_zone_count >= 2 && var.availability_zone_count <= 3
    error_message = "Use 2 or 3 Availability Zones."
  }
}
