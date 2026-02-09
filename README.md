# RDS Upgrade Alerts

[![Terraform](https://img.shields.io/badge/terraform-1.6+-blue.svg)](https://www.terraform.io/)
[![AWS](https://img.shields.io/badge/AWS-RDS%20%7C%20SNS%20%7C%20EventBridge-orange.svg)](https://aws.amazon.com/)
[![CI/CD](https://img.shields.io/badge/CI%2FCD-GitHub%20Actions-success.svg)](https://github.com/features/actions)

A comprehensive Terraform-managed infrastructure solution for monitoring and alerting on RDS database upgrade and maintenance events. This project provides automated email notifications for database maintenance windows, version upgrades, and availability changes.

## 📋 Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Architecture](#architecture)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Configuration](#configuration)
- [CI/CD Pipeline](#cicd-pipeline)
- [Monitoring Layers](#monitoring-layers)
- [Troubleshooting](#troubleshooting)
- [Contributing](#contributing)
- [License](#license)

## 🎯 Overview

This project automates the deployment of an RDS monitoring infrastructure that alerts you via email when AWS schedules database maintenance, upgrades, or configuration changes. It uses a dual-layer monitoring approach combining RDS native event subscriptions and EventBridge rules to ensure comprehensive coverage of all maintenance events.

### Use Cases

- **Proactive Maintenance Planning**: Receive advance notifications about scheduled RDS maintenance
- **Version Upgrade Alerts**: Get notified when AWS plans to upgrade your database engine version
- **Configuration Change Monitoring**: Track any configuration changes that might affect your database availability
- **Multi-Environment Support**: Deploy monitoring across dev, staging, and production environments

## ✨ Features

- 🔔 **Dual-Layer Monitoring**: Combines RDS Event Subscriptions and EventBridge rules for comprehensive coverage
- 📧 **Email Notifications**: Automated SNS-based email alerts for all maintenance events
- 🏗️ **Infrastructure as Code**: Fully managed with Terraform for version control and reproducibility
- 🔄 **CI/CD Integration**: Automated deployment via GitHub Actions with OIDC authentication
- 🔒 **Secure by Default**: No credentials stored, uses AWS OIDC for authentication
- 🌐 **Network Isolation**: Deploys RDS instances in private subnets within a custom VPC
- 📊 **State Management**: Remote state storage in S3 with DynamoDB locking

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    GitHub Repository                         │
│                  (Source of Truth)                           │
└──────────────────────┬───────────────────────────────────────┘
                       │
                       │ Push/PR
                       ▼
┌─────────────────────────────────────────────────────────────┐
│              GitHub Actions (CI/CD Pipeline)                 │
│  ┌──────────────────────────────────────────────────────┐  │
│  │  OIDC Authentication → AWS IAM Role Assumption       │  │
│  │  Terraform Plan/Apply → S3 State Management         │  │
│  └──────────────────────────────────────────────────────┘  │
└──────────────────────┬───────────────────────────────────────┘
                       │
                       │ Deploy Infrastructure
                       ▼
┌─────────────────────────────────────────────────────────────┐
│                      AWS Infrastructure                      │
│                                                              │
│  ┌──────────────┐      ┌──────────────┐                    │
│  │  RDS Instance │      │  VPC/Subnets │                    │
│  │  (MySQL 8.0) │◄─────┤  (Private)   │                    │
│  └──────┬───────┘      └──────────────┘                    │
│         │                                                    │
│         │ Events                                            │
│         ▼                                                    │
│  ┌──────────────────────────────────────┐                   │
│  │  Layer 1: RDS Event Subscription     │                   │
│  │  Layer 2: EventBridge Rule          │                   │
│  └──────────────┬───────────────────────┘                   │
│                 │                                           │
│                 │ Publish                                   │
│                 ▼                                           │
│         ┌──────────────┐                                    │
│         │  SNS Topic   │                                    │
│         │  (Alerts)    │                                    │
│         └──────┬───────┘                                    │
│                │                                            │
│                │ Email                                       │
│                ▼                                            │
│         ┌──────────────┐                                    │
│         │   Email      │                                    │
│         │ Subscription │                                    │
│         └──────────────┘                                    │
└─────────────────────────────────────────────────────────────┘
```

### Components

- **RDS Database Instance**: MySQL 8.0 instance in private subnets
- **VPC & Networking**: Custom VPC with multi-AZ subnets for high availability
- **SNS Topic**: Central notification hub for all alerts
- **RDS Event Subscription**: Native RDS event monitoring
- **EventBridge Rule**: CloudWatch Events rule for maintenance events
- **S3 Backend**: Remote Terraform state storage
- **DynamoDB**: State locking to prevent concurrent modifications

## 📋 Prerequisites

Before you begin, ensure you have:

- **AWS Account** with appropriate permissions
- **Terraform** >= 1.6.0 installed ([Installation Guide](https://learn.hashicorp.com/tutorials/terraform/install-cli))
- **AWS CLI** configured with credentials ([Setup Guide](https://docs.aws.amazon.com/cli/latest/userguide/cli-configure-quickstart.html))
- **Git** for version control
- **GitHub Account** for CI/CD (if using automated deployment)
- **Email Address** for receiving alerts (must be verified in SNS)

## 🚀 Quick Start

### 1. Clone the Repository

```bash
git clone https://github.com/hassan-farooq-6/rds-upgrade-alerts.git
cd rds-upgrade-alerts
```

### 2. Configure Variables

Edit `variables.tf` or create a `terraform.tfvars` file:

```hcl
aws_region  = "us-east-1"
alert_email = "your-email@example.com"
db_name     = "rds-alert-test-db"
```

### 3. Initialize Terraform

```bash
terraform init
```

### 4. Review the Plan

```bash
terraform plan
```

### 5. Deploy Infrastructure

```bash
terraform apply
```

Type `yes` when prompted to create the resources.

### 6. Verify Email Subscription

1. Check your email inbox for a subscription confirmation from AWS SNS
2. Click the confirmation link to activate email notifications

## ⚙️ Configuration

### Variables

| Variable | Description | Default | Required |
|----------|-------------|---------|----------|
| `aws_region` | AWS region for resource deployment | `us-east-1` | No |
| `alert_email` | Email address for receiving alerts | - | Yes |
| `db_name` | RDS instance identifier | `rds-alert-test-db-v2` | No |

### Customization Examples

#### Change Database Engine

Edit `main.tf`:

```hcl
resource "aws_db_instance" "test_db" {
  engine         = "postgres"  # Change from mysql
  engine_version = "15.4"      # Update version
  # ... rest of configuration
}
```

#### Modify Maintenance Window

```hcl
resource "aws_db_instance" "test_db" {
  maintenance_window = "sun:04:00-sun:05:00"  # Sunday 4-5 AM UTC
  # ... rest of configuration
}
```

#### Add Additional Event Categories

Edit `monitoring.tf`:

```hcl
event_categories = [
  "maintenance",
  "configuration change",
  "availability",
  "failure",  # Add failure events
  "recovery"  # Add recovery events
]
```

## 🔄 CI/CD Pipeline

This project includes a fully automated CI/CD pipeline using GitHub Actions with OIDC authentication.

### Pipeline Features

- ✅ **Automatic Deployment**: Deploys on push to `main` branch
- ✅ **Plan on PRs**: Shows Terraform plan for pull requests
- ✅ **No Credentials**: Uses AWS OIDC for secure authentication
- ✅ **State Management**: Remote state in S3 with DynamoDB locking

### Setup Instructions

1. **Create OIDC Provider & Backend** (one-time setup):
   ```bash
   terraform apply -target=aws_s3_bucket.terraform_state \
                   -target=aws_s3_bucket_versioning.terraform_state \
                   -target=aws_dynamodb_table.terraform_locks
   ```

2. **Get Backend Outputs**:
   ```bash
   terraform output s3_bucket_name
   ```

3. **Update Backend Configuration** in `provider.tf` with the bucket name

4. **Migrate State to S3**:
   ```bash
   terraform init -migrate-state -force-copy
   ```

5. **Add GitHub Secret**:
   - Go to: `Settings → Secrets → Actions`
   - Add secret: `AWS_ROLE_ARN` with the role ARN from `terraform output github_role_arn`

6. **Push and Deploy**:
   ```bash
   git push origin main
   ```

The pipeline will automatically:
- Run `terraform plan` on pull requests
- Run `terraform apply` on pushes to main

See [PIPELINE-CONTEXT.md](./PIPELINE-CONTEXT.md) for detailed pipeline documentation.

## 📊 Monitoring Layers

### Layer 1: RDS Native Event Subscription

Monitors database instance events directly from RDS:

- **Event Categories**: Maintenance, Configuration Change, Availability
- **Source**: Specific RDS instance
- **Delivery**: SNS topic

### Layer 2: EventBridge Rule

Catches RDS maintenance events via CloudWatch Events:

- **Event Pattern**: RDS DB Instance Events with maintenance category
- **Source**: All RDS instances in the account
- **Delivery**: SNS topic

### Why Two Layers?

- **Layer 1** provides instance-specific monitoring
- **Layer 2** provides account-wide coverage and catches events that might be missed
- Together, they ensure comprehensive event detection

## 🐛 Troubleshooting

### Email Not Received

1. **Check SNS Subscription Status**:
   ```bash
   aws sns list-subscriptions-by-topic --topic-arn <topic-arn>
   ```

2. **Verify Email Confirmation**: Check spam folder for AWS SNS confirmation email

3. **Resend Confirmation**:
   ```bash
   aws sns confirm-subscription --topic-arn <topic-arn> --token <token>
   ```

### Terraform State Lock Error

If you encounter a state lock:

```bash
terraform force-unlock <LOCK_ID>
```

### CI/CD Pipeline Fails

1. **Check GitHub Secrets**: Verify `AWS_ROLE_ARN` is set correctly
2. **Verify IAM Role Trust Policy**: Ensure repository is allowed in the role's trust policy
3. **Check GitHub Actions Logs**: Review the workflow run for detailed error messages

### RDS Instance Not Accessible

1. **Check Security Groups**: Ensure proper ingress rules
2. **Verify Subnet Configuration**: Confirm DB subnet group includes correct subnets
3. **Check VPC Configuration**: Verify route tables and internet gateway (if needed)

## 📁 Project Structure

```
rds-upgrade-alerts/
├── .github/
│   └── workflows/
│       └── terraform.yml          # CI/CD pipeline configuration
├── main.tf                        # Core resources (RDS, SNS)
├── monitoring.tf                  # Event subscriptions and rules
├── networking.tf                  # VPC and subnet configuration
├── provider.tf                    # Terraform provider and backend
├── variables.tf                   # Input variables
├── backend-setup.tf               # S3 backend and DynamoDB setup
├── github-oidc-setup.tf          # OIDC provider and IAM role
├── .gitignore                     # Git ignore rules
├── PIPELINE-CONTEXT.md           # Detailed pipeline documentation
└── README.md                      # This file
```

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Development Guidelines

- Follow Terraform best practices
- Update documentation for new features
- Add appropriate variable descriptions
- Test changes in a development environment first

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🔗 Resources

- [AWS RDS Documentation](https://docs.aws.amazon.com/rds/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [GitHub Actions OIDC](https://docs.github.com/en/actions/deployment/security-hardening-your-deployments/configuring-openid-connect-in-amazon-web-services)
- [AWS SNS Documentation](https://docs.aws.amazon.com/sns/)

## 📧 Support

For issues, questions, or contributions, please open an issue on the [GitHub repository](https://github.com/hassan-farooq-6/rds-upgrade-alerts/issues).

---

**Made with ❤️ using Terraform and AWS**
