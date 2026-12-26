locals {
  availability_zones = slice(data.aws_availability_zones.available.names, 0, var.availability_zone_count)
  public_subnet_cidrs = [for i in range(var.availability_zone_count) : cidrsubnet(var.vpc_cidr, 8, i + 1)]
  app_subnet_cidrs = [for i in range(var.availability_zone_count) : cidrsubnet(var.vpc_cidr, 8, i + 11)]
  database_subnet_cidrs = [for i in range(var.availability_zone_count) : cidrsubnet(var.vpc_cidr, 8, i + 21)]
}
resource "aws_vpc" "this" {
  cidr_block = var.vpc_cidr
  enable_dns_support = true
  enable_dns_hostnames = true
  tags = { Name = "${var.project_name}-dev-vpc" }
}
resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id
  tags = { Name = "${var.project_name}-dev-igw" }
}
resource "aws_subnet" "public" {
  count = var.availability_zone_count
  vpc_id = aws_vpc.this.id
  availability_zone = local.availability_zones[count.index]
  cidr_block = local.public_subnet_cidrs[count.index]
  map_public_ip_on_launch = true
  tags = { Name = "${var.project_name}-dev-public-${count.index + 1}", Tier = "public" }
}
resource "aws_subnet" "app" {
  count = var.availability_zone_count
  vpc_id = aws_vpc.this.id
  availability_zone = local.availability_zones[count.index]
  cidr_block = local.app_subnet_cidrs[count.index]
  map_public_ip_on_launch = false
  tags = { Name = "${var.project_name}-dev-app-${count.index + 1}", Tier = "application" }
}
resource "aws_subnet" "database" {
  count = var.availability_zone_count
  vpc_id = aws_vpc.this.id
  availability_zone = local.availability_zones[count.index]
  cidr_block = local.database_subnet_cidrs[count.index]
  map_public_ip_on_launch = false
  tags = { Name = "${var.project_name}-dev-database-${count.index + 1}", Tier = "database" }
}
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id
  tags = { Name = "${var.project_name}-dev-public-rt" }
}
resource "aws_route" "public_internet" {
  route_table_id = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id = aws_internet_gateway.this.id
}
resource "aws_route_table_association" "public" {
  count = var.availability_zone_count
  subnet_id = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}
# Private application and database subnets intentionally have no internet default route.
resource "aws_route_table" "app" {
  count = var.availability_zone_count
  vpc_id = aws_vpc.this.id
  tags = { Name = "${var.project_name}-dev-app-rt-${count.index + 1}" }
}
resource "aws_route_table_association" "app" {
  count = var.availability_zone_count
  subnet_id = aws_subnet.app[count.index].id
  route_table_id = aws_route_table.app[count.index].id
}
resource "aws_route_table" "database" {
  count = var.availability_zone_count
  vpc_id = aws_vpc.this.id
  tags = { Name = "${var.project_name}-dev-database-rt-${count.index + 1}" }
}
resource "aws_route_table_association" "database" {
  count = var.availability_zone_count
  subnet_id = aws_subnet.database[count.index].id
  route_table_id = aws_route_table.database[count.index].id
}
resource "aws_security_group" "application" {
  name = "${var.project_name}-dev-application"
  description = "Application SG; ingress will be added with the load balancer."
  vpc_id = aws_vpc.this.id
  egress {
    description = "Temporary learning baseline; tighten after VPC endpoints are designed."
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = { Name = "${var.project_name}-dev-application-sg" }
}
resource "aws_security_group" "database" {
  name = "${var.project_name}-dev-database"
  description = "PostgreSQL only from application security group."
  vpc_id = aws_vpc.this.id
  ingress {
    description = "PostgreSQL from application workloads only"
    from_port = 5432
    to_port = 5432
    protocol = "tcp"
    security_groups = [aws_security_group.application.id]
  }
  egress {
    description = "Review when database integrations are defined."
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = { Name = "${var.project_name}-dev-database-sg" }
}
