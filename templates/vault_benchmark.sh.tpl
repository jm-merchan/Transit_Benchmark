#!/bin/bash

# Update the system
yum update -y

# Install basic packages
yum install -y htop curl wget git jq unzip sslscan

cd /tmp
sudo wget https://releases.hashicorp.com/vault-benchmark/0.3.0/vault-benchmark_0.3.0_linux_amd64.zip -O vault-benchmark.zip
sudo unzip -o vault-benchmark.zip
sudo mv vault-benchmark /usr/bin/vault-benchmark
sudo chmod +x /usr/bin/vault-benchmark


echo "Vault Benchmark tool installed."

sleep 100

# Read previous secret from AWS SM to use as token
REGION=$(curl -s http://169.254.169.254/latest/meta-data/placement/region)

# Get the ARN of matching secrets
SECRET_ARN=$(aws secretsmanager list-secrets \
    --region "$REGION" \
    --query "SecretList[?contains(Name, '${initSecret}')].ARN" \
    --output text)

# Retrieve using ARN
SECRET_VALUE=$(aws secretsmanager get-secret-value \
    --secret-id "$SECRET_ARN" \
    --region "$REGION" \
    --query SecretString \
    --output text)

SECRET_VALUE=$(aws secretsmanager get-secret-value \
    --secret-id "$SECRET_ARN" \
    --region "$REGION" \
    --query SecretString \
    --output text)

export VAULT_TOKEN=$(echo "$SECRET_VALUE" | jq -r '.root_token')



# Create benchmark script with variable expansion
cat << EOF > /home/ec2-user/vault-benchmark-config.hcl
vault_addr = "https://${vault_address}:8200"
vault_token = "$VAULT_TOKEN"
vault_namespace = "root"
duration = "120s"
cleanup = true

test "transit_sign" "transit_sign_test_1" {
    weight = 20
}

test "transit_verify" "transit_verify_test_1" {
    weight = 20
    config {
        verify {
            signature_algorithm = "pkcs1v15"
        }
    }
}

test "transit_encrypt" "transit_encrypt_test_1" {
    weight = 20
    config {
      payload_len = 128
      context_len = 32
      keys {
        convergent_encryption = true
        derived = true
        type = "aes256-gcm96"
      }
    }
}

test "transit_encrypt" "transit_encrypt_test_2" {
    weight = 20
    config {
      payload_len = 128
      context_len = 32
      keys {
        convergent_encryption = true
        derived = true
        type = "chacha20-poly1305"
      }
    }
}

test "transit_decrypt" "transit_decrypt_test_1" {
    weight = 20
    config {
        payload_len = 64
    }
}

EOF



# Run the benchmark
sudo vault-benchmark run -config=/home/ec2-user/vault-benchmark-config.hcl -report_mode=json > benchmark.json

# Save the report to AWS SM
sudo aws ssm put-parameter --name "benchmark-result-${initSecret}" --type "String" --value file:///tmp/benchmark.json --overwrite --region "$REGION"
echo "Vault Benchmark completed and results saved to SSM Parameter Store."

