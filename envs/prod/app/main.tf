module "ecr" {
  source = "../../../modules/ecr"

  name         = local.name
  force_delete = false
}

module "codebuild" {
  source = "../../../modules/codebuild"

  name               = local.name
  ecr_repository_url = module.ecr.repository_url
  ecr_repository_arn = module.ecr.repository_arn
  log_retention_days = 30
}

module "alb" {
  source = "../../../modules/alb"

  name              = local.name
  vpc_id            = local.vpc_id
  vpc_cidr          = local.vpc_cidr
  public_subnet_ids = local.public_subnet_ids
  target_port       = local.container_port
}

module "ecs" {
  source = "../../../modules/ecs"

  name                  = local.name
  vpc_id                = local.vpc_id
  vpc_cidr              = local.vpc_cidr
  private_subnet_ids    = local.private_subnet_ids
  alb_security_group_id = module.alb.security_group_id
  target_group_arn      = module.alb.target_group_arn
  ecr_repository_arn    = module.ecr.repository_arn
  image                 = "${module.ecr.repository_url}:${var.image_tag}"
  container_port        = local.container_port
  cpu                   = 256
  memory                = 512
  desired_count         = 2
  db_host               = module.rds.address
  db_port               = module.rds.port
  db_name               = module.rds.db_name
  db_secret_arn         = module.rds.master_user_secret_arn
  log_retention_days    = 30
}

module "rds" {
  source = "../../../modules/rds"

  name                    = local.name
  vpc_id                  = local.vpc_id
  private_subnet_ids      = local.private_subnet_ids
  app_security_group_id   = module.ecs.security_group_id
  instance_class          = "db.t4g.micro"
  multi_az                = true
  backup_retention_period = 7
  # Prod: standby in a second AZ, final snapshot and deletion protection
  deletion_protection = true
  skip_final_snapshot = false
}
