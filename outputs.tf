output "db_instance_ids" {
  description = "Map of RDS instance name to ID"
  value = {
    for name, instance in aws_db_instance.this :
    name => instance.id
  }
}

output "db_instance_arns" {
  description = "Map of RDS instance name to ARN"
  value = {
    for name, instance in aws_db_instance.this :
    name => instance.arn
  }
}

output "db_instance_endpoints" {
  description = "Map of RDS instance name to endpoint"
  value = {
    for name, instance in aws_db_instance.this :
    name => instance.endpoint
  }
}

output "db_instance_addresses" {
  description = "Map of RDS instance name to address (hostname)"
  value = {
    for name, instance in aws_db_instance.this :
    name => instance.address
  }
}

output "db_instance_ports" {
  description = "Map of RDS instance name to port"
  value = {
    for name, instance in aws_db_instance.this :
    name => instance.port
  }
}

output "db_subnet_group_names" {
  description = "Map of instance name to DB subnet group name"
  value = {
    for name, group in aws_db_subnet_group.this :
    name => group.name
  }
}