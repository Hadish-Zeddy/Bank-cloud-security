data "aws_caller_identity" "current" {}

module "kms" {
  source       = "../../modules/kms"
  name_prefix  = "${var.project_name}-${var.environment}"
  account_id   = data.aws_caller_identity.current.account_id
  aws_region   = var.aws_region
}

module "s3" {
  source        = "../../modules/s3"
  name_prefix   = "${var.project_name}-${var.environment}"
  kms_key_arn   = module.kms.key_arn
  account_id    = data.aws_caller_identity.current.account_id
}

module "logging" {
  source      = "../../modules/logging"
  name_prefix = "${var.project_name}-${var.environment}"
  kms_key_arn = module.kms.key_arn
}

module "cloudtrail" {
  source         = "../../modules/cloudtrail"
  name_prefix    = "${var.project_name}-${var.environment}"
  s3_bucket_name = module.s3.audit_bucket_name
  s3_bucket_arn  = module.s3.audit_bucket_arn
  kms_key_arn    = module.kms.key_arn
  log_group_arn  = module.logging.trail_log_group_arn
}

module "guardduty" {
  source = "../../modules/guardduty"
}

module "secrets" {
  source      = "../../modules/secrets"
  name_prefix = "${var.project_name}-${var.environment}"
  kms_key_arn = module.kms.key_arn
  db_username = var.db_username
  db_name     = var.db_name
}

module "iam" {
  source         = "../../modules/iam"
  name_prefix    = "${var.project_name}-${var.environment}"
  secret_arn     = module.secrets.db_secret_arn
  kms_key_arn    = module.kms.key_arn
  backup_enabled = true
}

module "rds" {
  source             = "../../modules/rds"
  name_prefix        = "${var.project_name}-${var.environment}"
  vpc_id             = var.vpc_id
  subnet_ids         = var.private_subnet_ids
  kms_key_arn        = module.kms.key_arn
  db_name            = var.db_name
  db_username        = var.db_username
  secret_arn         = module.secrets.db_secret_arn
  monitoring_role_arn = module.iam.rds_monitoring_role_arn
}

module "ecs" {
  source              = "../../modules/ecs"
  name_prefix         = "${var.project_name}-${var.environment}"
  vpc_id              = var.vpc_id
  subnet_ids          = var.private_subnet_ids
  container_image     = var.container_image
  log_group_name      = module.logging.ecs_log_group_name
  execution_role_arn  = module.iam.ecs_execution_role_arn
  task_role_arn       = module.iam.ecs_task_role_arn
  secret_arn          = module.secrets.db_secret_arn
  db_endpoint         = module.rds.endpoint
}

module "waf" {
  source      = "../../modules/waf"
  name_prefix = "${var.project_name}-${var.environment}"
}

module "api_gateway" {
  source          = "../../modules/api_gateway"
  name_prefix     = "${var.project_name}-${var.environment}"
  vpc_id          = var.vpc_id
  subnet_ids      = var.api_subnet_ids
  ecs_sg_id       = module.ecs.service_security_group_id
  web_acl_arn     = module.waf.web_acl_arn
  log_group_arn   = module.logging.api_log_group_arn
}

module "backup" {
  source           = "../../modules/backup"
  name_prefix      = "${var.project_name}-${var.environment}"
  kms_key_arn      = module.kms.key_arn
  iam_role_arn     = module.iam.backup_role_arn
  resource_arns    = [module.rds.db_arn]
}

module "monitoring" {
  source         = "../../modules/monitoring"
  name_prefix    = "${var.project_name}-${var.environment}"
  alarm_email    = var.alarm_email
  api_id         = module.api_gateway.api_id
  ecs_cluster    = module.ecs.cluster_name
  ecs_service    = module.ecs.service_name
  rds_identifier = module.rds.db_identifier
}