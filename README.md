# HashiCorp Vault Enterprise Transit Benchmark

This Terraform project deploys HashiCorp Vault Enterprise with automated benchmarking capabilities on AWS. The infrastructure includes two EC2 instances: one running Vault Enterprise with AWS KMS auto-unseal and another running performance benchmarks against the Vault Transit secrets engine.

## 🏗️ Architecture Overview

- **Vault Server**: HashiCorp Vault Enterprise with TLS certificates, AWS KMS auto-unseal, and automated initialization
- **Benchmark Server**: Dedicated instance running vault-benchmark tool against Transit engine operations
- **Security**: Let's Encrypt certificates, AWS Secrets Manager integration, IAM best practices
- **Automation**: Complete infrastructure as code with minimal manual intervention

## 🚀 Quick Start

### Prerequisites

- AWS CLI configured with appropriate permissions
- Terraform >= 1.0
- Domain name configured in Route53 (for Let's Encrypt certificates)
- HashiCorp Vault Enterprise license

### 1. Configure Variables

Copy and customize the Terraform variables:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` with your specific values:

```hcl
region          = "eu-west-2"
environment     = "production"
vault_version   = "1.20.4+ent"
instance_type   = "t3.medium"
domain_name     = "your-domain.com"
vault_license   = "your-vault-license-key"
```

### 2. Deploy Infrastructure

```bash
# Initialize Terraform
terraform init

# Plan the deployment
terraform plan

# Apply the configuration
terraform apply
```

### 3. Verify Deployment

After deployment, Terraform will output important information:

```bash
# Access URLs
vault_server_url = "https://vault-abc123.your-domain.com:8200"

# SSH access
ssh_to_vault_server = "ssh -i your-key.pem ec2-user@<vault-ip>"
ssh_to_benchmark_server = "ssh -i your-key.pem ec2-user@<benchmark-ip>"

# Initialization check
vault_init_check = "aws secretsmanager get-secret-value --secret-id initSecret-abc123 --region eu-west-2"
```

## 🎓 Interactive Demo Notebooks

The `demo/` folder contains hands-on Jupyter notebooks that demonstrate HashiCorp Vault Enterprise cryptographic and key management capabilities:

### 📓 Available Notebooks

| Notebook | Secrets Engine | Description |
|----------|----------------|-------------|
| **Demo_Transit_Tokenization.ipynb** | Transit & Transform | Comprehensive guide to encryption, signing, tokenization, and format-preserving encryption (FPE) |
| **Demo_KMSE_aws.ipynb** | Key Management (KMSE) | Demonstrates key lifecycle management and distribution to AWS KMS |
| **Demo_HYOK.ipynb** | KMIP | Hold Your Own Key (HYOK) scenarios with AWS KMS External Key Stores and KMIP protocol |

### 🔐 Demo_Transit_Tokenization.ipynb

**Transit Secrets Engine** - Encryption as a Service
- ✅ Encryption/Decryption operations (AES256-GCM96, ChaCha20-Poly1305)
- ✅ Digital signatures and verification (RSA, ECDSA, Ed25519)
- ✅ Batch operations for high-throughput scenarios
- ✅ Key rotation and versioning
- ✅ Post-Quantum Cryptography (ML-DSA, SLH-DSA)

**Transform Secrets Engine** - Format-Preserving Encryption & Tokenization
- ✅ Credit card tokenization
- ✅ Format-preserving encryption (FPE)
- ✅ Custom transformation templates
- ✅ Role-based access control

### 🔑 Demo_KMSE_aws.ipynb

**Key Management Secrets Engine (KMSE)**
- ✅ Create and manage cryptographic keys in Vault
- ✅ Distribute keys to AWS KMS as customer-managed keys
- ✅ Key lifecycle management (rotation, deletion)
- ✅ Multi-cloud key orchestration
- ✅ Centralized key governance

**Use Cases:**
- Centralized key management across multiple AWS accounts
- Compliance requirements for key ownership and control
- Key backup and disaster recovery
- Unified key policies across cloud providers

### 🏰 Demo_HYOK.ipynb

**KMIP Secrets Engine** - Hold Your Own Key (HYOK)
- ✅ KMIP protocol integration with Vault
- ✅ AWS KMS External Key Stores (XKS) setup
- ✅ PKCS#11 key generation and management
- ✅ Hybrid cloud key architecture
- ✅ XKS Proxy configuration with ngrok

**Architecture:**
```
Application → AWS KMS → XKS Proxy → Vault KMIP → HSM/Transit
```

**Use Cases:**
- Maintain cryptographic material outside AWS infrastructure
- Regulatory compliance requiring on-premises key storage
- Centralized key management for hybrid cloud
- Integration with existing HSM infrastructure

### 🚀 Getting Started with Demo Notebooks

1. **Prerequisites:**
   ```bash
   pip install jupyter pandas requests python-dotenv
   ```

2. **Launch Jupyter:**
   ```bash
   cd demo/
   jupyter notebook
   ```

3. **Select a notebook** based on your use case:
   - Start with **Demo_Transit_Tokenization.ipynb** for encryption basics
   - Use **Demo_KMSE_aws.ipynb** for multi-cloud key management
   - Explore **Demo_HYOK.ipynb** for hybrid/on-premises scenarios

4. **Follow the step-by-step cells** - Each notebook is self-contained with explanations and executable code

## 📊 Benchmarking Process

### Automated Benchmark Execution

The benchmark server automatically:

1. **Waits for Vault initialization** - Retrieves root token from AWS Secrets Manager
2. **Configures benchmark tests** - Sets up Transit engine performance tests
3. **Runs benchmarks** - Executes the following test scenarios:
   - Transit sign operations (20% weight)
   - Transit verify operations (20% weight)  
   - Transit encrypt with AES256-GCM96 (20% weight)
   - Transit encrypt with ChaCha20-Poly1305 (20% weight)
   - Transit decrypt operations (20% weight)
4. **Saves results** - Stores JSON results in AWS Systems Manager Parameter Store

### Benchmark Configuration

The benchmark runs for 120 seconds with the following test matrix:

| Test Type | Algorithm/Type | Weight | Description |
|-----------|----------------|--------|-------------|
| `transit_sign` | PKCS1v15 | 20% | Digital signature operations |
| `transit_verify` | PKCS1v15 | 20% | Signature verification operations |
| `transit_encrypt` | AES256-GCM96 | 20% | Encryption with AES-256 |
| `transit_encrypt` | ChaCha20-Poly1305 | 20% | Encryption with ChaCha20 |
| `transit_decrypt` | Various | 20% | Decryption operations |

## 📈 Results Analysis

### Step 1: Download Benchmark Results (Manual)

After the benchmark completes, manually download the results from AWS Systems Manager:

```bash
# Get the parameter name from Terraform output
aws ssm get-parameter \
    --name "benchmark-result-initSecret-<random-suffix>" \
    --region eu-west-2 \
    --query "Parameter.Value" \
    --output text > benchmark-results.json
```

You can also use the AWS Console:
1. Navigate to **Systems Manager** → **Parameter Store**
2. Find parameter named `benchmark-result-initSecret-<suffix>`
3. Copy the JSON value to a local file

### Step 2: Process Results with Jupyter Notebook

Use the provided Jupyter notebook to convert JSON results to Excel format:

```bash
# Start Jupyter notebook
jupyter analysis.ipynb
```

The notebook will:
- Load the JSON benchmark results
- Parse performance metrics and statistics
- Generate comprehensive Excel reports with:
  - Summary dashboard
  - Detailed performance metrics
  - Graphs and visualizations
  - Comparison tables

### Step 3: Excel Output

The final Excel file will contain multiple sheets:

| Sheet Name | Content |
|------------|---------|
| **Summary** | Executive dashboard with key metrics |
| **Transit_Sign** | Detailed signing performance data |
| **Transit_Verify** | Verification performance metrics |
| **Transit_Encrypt** | Encryption performance (both algorithms) |
| **Transit_Decrypt** | Decryption performance data |
| **Charts** | Performance visualizations |
| **Raw_Data** | Complete JSON data for reference |

## 🔧 Configuration Details

### Instance Types

Recommended instance types by workload:

| Use Case | Instance Type | vCPUs | Memory | Network | Cost |
|----------|---------------|-------|--------|---------|------|
| **Development** | t3.medium | 2 | 4 GiB | Up to 5 Gbps | Low |
| **Testing** | t3.large | 2 | 8 GiB | Up to 5 Gbps | Low |
| **Production** | m5.large | 2 | 8 GiB | Up to 10 Gbps | Medium |
| **High Performance** | c5.xlarge | 4 | 8 GiB | Up to 10 Gbps | Medium-High |

### Security Features

- **TLS Encryption**: Let's Encrypt certificates with automatic renewal
- **AWS KMS Auto-Unseal**: Vault automatically unseals using AWS KMS
- **IAM Best Practices**: Least-privilege policies following HashiCorp recommendations
- **Secrets Management**: All sensitive data stored in AWS Secrets Manager
- **Network Security**: Security groups with minimal required access

## 🔍 Monitoring and Troubleshooting

### Check Vault Status

```bash
# SSH to Vault server
ssh -i your-key.pem ec2-user@<vault-server-ip>

# Check Vault status
export VAULT_ADDR="https://127.0.0.1:8200"
export VAULT_SKIP_VERIFY="true"
vault status

# Check initialization keys
./verify-secrets-access.sh
```

### Check Benchmark Status

```bash
# SSH to benchmark server
ssh -i your-key.pem ec2-user@<benchmark-server-ip>

# Check benchmark logs
sudo journalctl -u cloud-init -f

# Verify benchmark results
aws ssm describe-parameters --region eu-west-2 | grep benchmark-result
```

### Common Issues

| Issue | Solution |
|-------|----------|
| **Vault not initialized** | Check AWS Secrets Manager for initialization keys |
| **TLS certificate issues** | Verify Route53 DNS configuration |
| **Benchmark fails** | Check IAM permissions for SSM Parameter Store |
| **KMS auto-unseal fails** | Verify KMS key permissions |

## 📁 Project Structure

```
├── README.md                              # This file
├── main.tf                                # Main Terraform configuration
├── variables.tf                           # Variable definitions
├── outputs.tf                             # Output definitions
├── iam.tf                                 # IAM roles and policies
├── kms.tf                                 # KMS key configuration
├── cert_acme.tf                           # Let's Encrypt certificates
├── terraform.tfvars                       # Your configuration values
│
├── demo/                                  # Interactive demonstration notebooks
│   ├── Demo_Transit_Tokenization.ipynb   # Transit & Transform demos
│   ├── Demo_KMSE_aws.ipynb               # Key Management (AWS KMS)
│   ├── Demo_HYOK.ipynb                   # KMIP & Hold Your Own Key
│   └── aws-kms-xks-proxy/                # XKS proxy configuration
│
├── analisys/                              # Benchmark results analysis
│   └── analysis.ipynb                    # Jupyter notebook for results
│
├── templates/
│   ├── vault_server.sh.tpl               # Vault server user data
│   ├── vault_benchmark.sh.tpl            # Benchmark server user data
│   └── vault-server-role.json.tpl        # IAM assume role policy
│
└── scripts/
    └── vault-secret-functions.sh          # Helper scripts
```

## 🧹 Cleanup

To destroy all resources:

```bash
terraform destroy -var-file=terraform.tfvars
```

**Note**: This will permanently delete all infrastructure and data. Ensure you've downloaded any important benchmark results before destroying the environment.



## 🔗 Related Documentation

### Vault Core & Enterprise
- [HashiCorp Vault Enterprise Documentation](https://www.vaultproject.io/docs/enterprise)
- [AWS KMS Auto-Unseal](https://www.vaultproject.io/docs/configuration/seal/awskms)
- [Vault Benchmark Tool](https://github.com/hashicorp/vault-benchmark)

### Secrets Engines (Covered in Demo Notebooks)
- [Transit Secrets Engine](https://www.vaultproject.io/docs/secrets/transit) - Encryption as a Service
- [Transform Secrets Engine](https://developer.hashicorp.com/vault/docs/secrets/transform) - Tokenization & FPE
- [Key Management Secrets Engine (KMSE)](https://developer.hashicorp.com/vault/docs/secrets/key-management) - Multi-cloud Key Distribution
- [KMIP Secrets Engine](https://developer.hashicorp.com/vault/docs/secrets/kmip) - Hold Your Own Key (HYOK)

### AWS Integration
- [AWS KMS Key Management](https://docs.aws.amazon.com/kms/latest/developerguide/overview.html)
- [AWS KMS External Key Stores (XKS)](https://docs.aws.amazon.com/kms/latest/developerguide/keystore-external.html)
- [KMIP Protocol Specification](https://www.oasis-open.org/committees/tc_home.php?wg_abbrev=kmip)
