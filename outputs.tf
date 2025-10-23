output "elastic_ips" {
  description = "Elastic IP addresses assigned to instances"
  value = {
    vault_server = {
      allocation_id = aws_eip.vault_server_eip.id
      public_ip     = aws_eip.vault_server_eip.public_ip
      instance_id   = aws_eip.vault_server_eip.instance
    }
    vault_benchmark = {
      allocation_id = aws_eip.vault_benchmark_eip.id
      public_ip     = aws_eip.vault_benchmark_eip.public_ip
      instance_id   = aws_eip.vault_benchmark_eip.instance
    }
  }
}

output "ssh_connection_commands" {
  description = "SSH commands to connect to each instance"
  value = {
    vault_server    = "ssh -i ${path.module}/vault-private-key.pem ec2-user@${aws_eip.vault_server_eip.public_ip}"
    vault_benchmark = "ssh -i ${path.module}/vault-private-key.pem ec2-user@${aws_eip.vault_benchmark_eip.public_ip}"
  }
}

output "service_urls" {
  description = "URLs to access vault and benchmark services"
  value = {
    vault_server = {
      https_url = "https://${aws_eip.vault_server_eip.public_ip}:8200"
      fqdn_url  = "https://vault-${local.region_sanitized}-${random_string.random_name.result}.${local.domain}:8200"
    }
  }
}

/*
output "aws_secrets_manager" {
  description = "AWS Secrets Manager information for certificates and license"
  value = {
    tls_certificate = {
      secret_name = aws_secretsmanager_secret.vault_tls_certificate.name
      secret_arn  = aws_secretsmanager_secret.vault_tls_certificate.arn
      aws_cli_retrieve = "aws secretsmanager get-secret-value --secret-id ${aws_secretsmanager_secret.vault_tls_certificate.name} --region ${var.region}"
    }
    tls_private_key = {
      secret_name = aws_secretsmanager_secret.vault_tls_private_key.name
      secret_arn  = aws_secretsmanager_secret.vault_tls_private_key.arn
      aws_cli_retrieve = "aws secretsmanager get-secret-value --secret-id ${aws_secretsmanager_secret.vault_tls_private_key.name} --region ${var.region}"
    }
    tls_ca_certificate = {
      secret_name = aws_secretsmanager_secret.vault_tls_ca_certificate.name
      secret_arn  = aws_secretsmanager_secret.vault_tls_ca_certificate.arn
      aws_cli_retrieve = "aws secretsmanager get-secret-value --secret-id ${aws_secretsmanager_secret.vault_tls_ca_certificate.name} --region ${var.region}"
    }
    vault_license = {
      secret_name = aws_secretsmanager_secret.vault_license.name
      secret_arn  = aws_secretsmanager_secret.vault_license.arn
      aws_cli_retrieve = "aws secretsmanager get-secret-value --secret-id ${aws_secretsmanager_secret.vault_license.name} --region ${var.region}"
    }
  }
}
*/

output "retrieve_benchmark_results" {
  description = "Command to retrieve Vault Benchmark results from SSM Parameter Store"
  value =  "aws ssm get-parameter --name benchmark-result-initSecret-${random_string.random_name.result} --region ${var.region} --output text --query Parameter.Value | jq -r . > benchmark-${var.vault_server.instance_type}.json"
}

output "retrieve_token" {
  description = "Command to retrieve Vault token from AWS Secret Manager"
  value = "aws secretsmanager get-secret-value --secret-id initSecret-${random_string.random_name.result} --region ${var.region} --output text --query SecretString | jq -r .root_token"
}