terraform {
  required_version = ">= 1.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 4.0"
    }
  }
}

# ================================================
# DB SUBNET GROUP
# Group of subnets where RDS instances will run
# ================================================

resource "aws_db_subnet_group" "this" {
  for_each = var.rds_instances

  name        = "${var.project_name}-${each.key}-subnet-group"
  description = "Subnet group for ${var.project_name} ${each.key} RDS instance"
  subnet_ids  = each.value.subnet_ids

  tags = merge(
    {
      Name        = "${var.project_name}-${each.key}-subnet-group"
      Environment = var.environment
      ManagedBy   = "Terraform"
    },
    var.tags
  )
}

# ================================================
# DB PARAMETER GROUP (Optional)
# Custom database parameters
# ================================================

resource "aws_db_parameter_group" "this" {
  for_each = {
    for name, instance in var.rds_instances :
    name => instance if instance.parameter_group_family != null && length(instance.parameters) > 0
  }

  name        = "${var.project_name}-${each.key}-params"
  family      = each.value.parameter_group_family
  description = "Parameter group for ${var.project_name} ${each.key}"

  dynamic "parameter" {
    for_each = each.value.parameters
    content {
      name  = parameter.value.name
      value = parameter.value.value
    }
  }

  tags = merge(
    {
      Name        = "${var.project_name}-${each.key}-params"
      Environment = var.environment
      ManagedBy   = "Terraform"
    },
    var.tags
  )
}

# ================================================
# RDS INSTANCES
# Generic - creates whatever user defines
# Supports: MySQL, PostgreSQL, MariaDB, Oracle, SQL Server
# ================================================

resource "aws_db_instance" "this" {
  for_each = var.rds_instances

  identifier = "${var.project_name}-${each.key}"

  # Engine settings
  engine         = each.value.engine
  engine_version = each.value.engine_version
  instance_class = each.value.instance_class

  # Storage settings
  allocated_storage     = each.value.allocated_storage
  max_allocated_storage = each.value.max_allocated_storage
  storage_type          = each.value.storage_type
  iops                  = each.value.iops
  storage_encrypted     = each.value.storage_encrypted

  # Database settings
  db_name  = each.value.db_name
  username = each.value.username
  password = each.value.password
  port     = each.value.port

  # Network settings
  db_subnet_group_name   = aws_db_subnet_group.this[each.key].name
  vpc_security_group_ids = each.value.security_group_ids
  publicly_accessible    = each.value.publicly_accessible

  # Multi-AZ
  multi_az = each.value.multi_az

  # Backup settings
  backup_retention_period = each.value.backup_retention_period
  backup_window           = each.value.backup_window
  maintenance_window      = each.value.maintenance_window

  # Snapshot settings
  skip_final_snapshot       = each.value.skip_final_snapshot
  final_snapshot_identifier = each.value.skip_final_snapshot ? null : (
    each.value.final_snapshot_identifier != null ? 
    each.value.final_snapshot_identifier : 
    "${var.project_name}-${each.key}-final-snapshot-${formatdate("YYYY-MM-DD-hhmm", timestamp())}"
  )
  copy_tags_to_snapshot = each.value.copy_tags_to_snapshot

  # Deletion protection
  deletion_protection = each.value.deletion_protection

  # Performance Insights
  performance_insights_enabled = each.value.performance_insights_enabled

  # CloudWatch Logs
  enabled_cloudwatch_logs_exports = each.value.enabled_cloudwatch_logs_exports

  # Parameter group
  parameter_group_name = (
    each.value.parameter_group_family != null && length(each.value.parameters) > 0 ?
    aws_db_parameter_group.this[each.key].name :
    null
  )

  tags = merge(
    {
      Name        = "${var.project_name}-${each.key}"
      Environment = var.environment
      ManagedBy   = "Terraform"
    },
    var.tags
  )

  lifecycle {
    ignore_changes = [final_snapshot_identifier, password]
  }
}

# ================================================
# CLOUDWATCH ALARMS
# Monitor database CPU, storage, and connections
# ================================================

resource "aws_cloudwatch_metric_alarm" "cpu" {
  for_each = var.rds_instances

  alarm_name          = "${var.project_name}-${each.key}-high-cpu"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "This metric monitors ${each.key} RDS CPU utilization"

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.this[each.key].identifier
  }

  tags = merge(
    {
      Name        = "${var.project_name}-${each.key}-high-cpu-alarm"
      Environment = var.environment
      ManagedBy   = "Terraform"
    },
    var.tags
  )
}

resource "aws_cloudwatch_metric_alarm" "storage" {
  for_each = var.rds_instances

  alarm_name          = "${var.project_name}-${each.key}-low-storage"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 1
  metric_name         = "FreeStorageSpace"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Average"
  threshold           = 10000000000  # 10 GB in bytes
  alarm_description   = "This metric monitors ${each.key} RDS free storage space"

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.this[each.key].identifier
  }

  tags = merge(
    {
      Name        = "${var.project_name}-${each.key}-low-storage-alarm"
      Environment = var.environment
      ManagedBy   = "Terraform"
    },
    var.tags
  )
}

resource "aws_cloudwatch_metric_alarm" "connections" {
  for_each = var.rds_instances

  alarm_name          = "${var.project_name}-${each.key}-high-connections"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "DatabaseConnections"
  namespace           = "AWS/RDS"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "This metric monitors ${each.key} RDS database connections"

  dimensions = {
    DBInstanceIdentifier = aws_db_instance.this[each.key].identifier
  }

  tags = merge(
    {
      Name        = "${var.project_name}-${each.key}-high-connections-alarm"
      Environment = var.environment
      ManagedBy   = "Terraform"
    },
    var.tags
  )
}