variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "vpc_id" {
  description = "VPC ID where RDS will be created"
  type        = string
}

# ================================================
# GENERIC RDS INSTANCE DEFINITION
# User defines their own databases
# Works for ANY project!
# Supports: MySQL, PostgreSQL, MariaDB, Oracle, SQL Server
# ================================================

variable "rds_instances" {
  description = "Map of RDS instances to create"
  type = map(object({
    # Engine settings
    engine         = string  # mysql, postgres, mariadb, oracle-ee, sqlserver-ex
    engine_version = string
    instance_class = string
    
    # Storage settings
    allocated_storage     = number
    max_allocated_storage = optional(number, null)
    storage_type          = optional(string, "gp3")
    iops                  = optional(number, null)
    storage_encrypted     = optional(bool, true)
    
    # Database settings
    db_name         = optional(string, "")
    username        = string
    password        = string
    port            = optional(number, null)
    
    # Network settings
    subnet_ids         = list(string)
    security_group_ids = list(string)
    publicly_accessible = optional(bool, false)
    
    # Multi-AZ settings
    multi_az = optional(bool, false)
    
    # Backup settings
    backup_retention_period = optional(number, 7)
    backup_window           = optional(string, "03:00-04:00")
    maintenance_window      = optional(string, "mon:04:00-mon:05:00")
    
    # Snapshot settings
    skip_final_snapshot       = optional(bool, true)
    final_snapshot_identifier = optional(string, null)
    copy_tags_to_snapshot     = optional(bool, true)
    
    # Deletion protection
    deletion_protection = optional(bool, false)
    
    # Performance Insights
    performance_insights_enabled = optional(bool, false)
    
    # CloudWatch Logs
    enabled_cloudwatch_logs_exports = optional(list(string), [])
    
    # Parameter group
    parameter_group_family = optional(string, null)
    parameters = optional(list(object({
      name  = string
      value = string
    })), [])
  }))
}

variable "tags" {
  description = "Additional tags for all resources"
  type        = map(string)
  default     = {}
}