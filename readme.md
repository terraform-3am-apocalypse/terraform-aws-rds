# Terraform AWS RDS Module

A generic Terraform module to create RDS instances.
Supports MySQL, PostgreSQL, MariaDB, Oracle, SQL Server.
Works for ANY project!

## Features

- Multiple RDS engine support
- Multi-AZ deployment option
- Automated backups
- CloudWatch monitoring and alarms
- Storage auto-scaling
- Encryption at rest
- Custom parameter groups
- Performance Insights

## Usage

### MySQL Example
```hcl
module "rds" {
  source  = "terraform-3am-apocalypse/rds/aws"
  version = "1.0.0"

  project_name = "my-project"
  environment  = "prod"
  vpc_id       = module.vpc.vpc_id

  rds_instances = {
    "mysql-db" = {
      engine              = "mysql"
      engine_version      = "8.0.35"
      instance_class      = "db.t3.micro"
      allocated_storage   = 20
      max_allocated_storage = 100
      db_name             = "myapp"
      username            = "admin"
      password            = "ChangeMe123!"
      subnet_ids          = module.subnet.private_subnet_ids
      security_group_ids  = [module.sg.db_sg_id]
      multi_az            = true
    }
  }
}