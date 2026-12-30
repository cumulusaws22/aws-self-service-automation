# AWS Self-Service Infrastructure Automation

## Overview

An automated, self-service AWS infrastructure provisioning and decommissioning platform built using **Terraform, GitHub Actions, AWS IAM OIDC authentication, and Amazon S3**.

The platform enables users to provision and destroy AWS resources without requiring direct access to the AWS Management Console or manual Terraform execution.

Users can select the target AWS account, region, environment, and resource configuration through GitHub Actions workflow forms. Terraform automatically provisions the requested infrastructure, and an email notification is sent to the resource owner after successful provisioning.

The solution also maintains Terraform state files and configuration backups in Amazon S3, enabling reliable resource tracking, future reference, and controlled infrastructure destruction.

## Key Features

### 1. Self-Service AWS Resource Provisioning

Users can provision AWS resources by submitting parameters through GitHub Actions workflow forms.

Supported resources:

- **Amazon EC2**
  - Operating system selection.
  - Automatic AMI discovery based on the selected operating system.
  - Instance type selection.
  - Subnet and Availability Zone selection.
  - EC2 key pair configuration.
  - Root EBS volume size configuration.
  - Security group selection.
  - IAM instance profile association.
  - Instance naming and environment tagging.

- **Amazon S3**
  - Custom bucket name with naming convention validation.
  - Configurable bucket versioning.
  - Server-side encryption selection:
    - SSE-S3
    - SSE-KMS
    - Encryption configuration not explicitly managed by Terraform.
  - Configurable S3 Block Public Access settings.
  - Resource tagging.

### 2. Multi-Account AWS Provisioning

- Supports provisioning resources in different AWS accounts from a single GitHub repository.
- Uses AWS IAM OIDC federation for secure authentication.
- Dynamically assumes the deployment role in the selected target AWS account.
- Supports region and environment-based deployment.
- Eliminates the need to store long-lived AWS access keys in GitHub Secrets.

### 3. Modular Terraform Architecture

Terraform modules provide reusable and maintainable infrastructure components.

Example module structure:

```text
terraform/
│
├── backend.tf
├── providers.tf
├── variables.tf
├── main.tf
├── outputs.tf
│
└── modules/
    ├── ec2/
    │   ├── main.tf
    │   ├── variables.tf
    │   ├── data.tf
    │   └── outputs.tf
    │
    ├── s3/
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    │
    └── iam/
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

Benefits:

- Reusable Terraform modules.
- Centralized infrastructure management.
- Consistent resource configurations.
- Easier maintenance and future expansion.
- Separation of resource-specific configurations.

### 4. Dynamic Terraform Backend Configuration

The Terraform S3 backend is dynamically configured based on the selected AWS account, environment, resource type, and resource identifier.

Each independently managed resource uses its own Terraform state file.

Example state structure:

```text
company-terraform-state-<AWS_ACCOUNT_ID>/
│
├── dev/
│   ├── ec2/
│   │   ├── web-server-01.tfstate
│   │   └── web-server-02.tfstate
│   │
│   ├── s3/
│   │   ├── application-logs.tfstate
│   │   └── application-backup.tfstate
│   │
│   └── iam/
│       └── cloudops-role.tfstate
│
└── prod/
    ├── ec2/
    └── s3/
```

This approach enables independent resource lifecycle management and prevents provisioning a new EC2 instance from unintentionally replacing an existing instance managed through a different state file.

### 5. Automated Terraform Configuration Backup

After successful provisioning:

- The generated `terraform.tfvars` file is uploaded to the designated S3 location.
- The Terraform state file is maintained in the S3 backend.
- Each resource has a corresponding state and configuration backup.
- The saved configuration can be retrieved during future destruction operations.

This eliminates the need for users to remember or re-enter the original provisioning parameters.

### 6. Automated Email Notification

After successful provisioning, an email notification is sent to the resource owner.

The notification can provide relevant deployment information, such as:

- AWS account ID.
- AWS region.
- Environment.
- Resource type.
- Resource name.
- Provisioning status.
- Relevant resource details.

### 7. Self-Service AWS Resource Destruction

A separate GitHub Actions workflow handles infrastructure decommissioning.

Users only need to provide the resource identification details instead of entering all original provisioning parameters.

Destruction workflow:

1. Select the target AWS account.
2. Select the AWS region and environment.
3. Select the resource type.
4. Enter the resource identifier.
5. Confirm the destruction request.
6. Authenticate using AWS OIDC.
7. Retrieve the corresponding Terraform state and saved configuration.
8. Generate a Terraform destroy plan.
9. Execute Terraform destroy.
10. Archive the Terraform state and `.tfvars` configuration in S3 for future reference.

This provides a controlled and repeatable infrastructure decommissioning process.

**Note:** The archived state and configuration are retained for auditing and reference. They are not automatically usable as active Terraform state after destruction.

## Architecture

```text
                   Infrastructure Consumer
                            |
                            |
                  GitHub Actions Forms
                            |
               +------------+------------+
               |                         |
               |                         |
        Provision Workflow        Destroy Workflow
               |                         |
               |                         |
               +------------+------------+
                            |
                     AWS IAM OIDC
                            |
                   Assume Deployment Role
                            |
                   Selected AWS Account
                            |
                     Terraform CLI
                            |
                 Modular Terraform Code
                            |
              +-------------+-------------+
              |                           |
          EC2 Module                  S3 Module
              |                           |
              +-------------+-------------+
                            |
                     AWS Resources
                            |
               +------------+------------+
               |                         |
         Email Notification        S3 State Storage
                                         |
                                  Terraform State
                                         |
                                  TFVars Backup
                                         |
                                  Destroy Archive
```

## Technology Stack

| Technology | Purpose |
|---|---|
| AWS EC2 | Virtual machine provisioning |
| Amazon S3 | Object storage and Terraform state storage |
| AWS IAM | Identity and access management |
| AWS OIDC | Secure GitHub-to-AWS authentication |
| AWS KMS | Customer-managed encryption keys |
| Terraform | Infrastructure as Code |
| Terraform Modules | Reusable infrastructure components |
| GitHub Actions | CI/CD and self-service workflows |
| Amazon Linux / Ubuntu / RHEL / Windows | EC2 operating systems |
| Git | Source code management |

## Repository Workflows

The repository contains two primary GitHub Actions workflows:

| Workflow | Description |
|---|---|
| `terraform-provision.yml` | Provision AWS resources through user-submitted workflow parameters. |
| `terraform-destroy.yml` | Destroy previously provisioned AWS resources using their saved Terraform configuration and state. |

## Provisioning Workflow

### Step 1: Select AWS Configuration

Provide:

- AWS Account ID.
- AWS Region.
- Environment.
- Resource selection.

### Step 2: Configure the Resource

For EC2, provide the required instance configuration.

For S3, provide the bucket name, versioning, encryption, and public access configuration.

### Step 3: Execute Provisioning

GitHub Actions:

1. Validates user inputs.
2. Authenticates with the selected AWS account using OIDC.
3. Generates dynamic Terraform backend configuration.
4. Generates the Terraform variables file.
5. Initializes Terraform.
6. Executes Terraform validation and plan.
7. Applies the infrastructure configuration.
8. Saves the configuration backup.
9. Sends an email notification to the resource owner.

## Destruction Workflow

The destruction workflow uses the same AWS account, environment, resource type, and resource identifier to locate the original Terraform state.

GitHub Actions:

1. Validates the destruction request.
2. Authenticates with the target AWS account.
3. Generates the matching backend configuration.
4. Retrieves the saved Terraform variables.
5. Initializes Terraform against the existing state.
6. Generates a destruction plan.
7. Executes Terraform destroy after confirmation.
8. Moves or archives the state file and `.tfvars` file in S3 for future reference.

## Security and Governance

The platform follows these security practices:

- AWS OIDC authentication instead of long-lived AWS access keys.
- IAM role-based access control.
- Account-specific deployment roles.
- Terraform state stored in Amazon S3.
- Server-side encryption for state and configuration backups.
- S3 public access blocking as the recommended default.
- Configurable KMS encryption for S3 workloads.
- Resource naming and configuration validation.
- Separate provisioning and destruction workflows.
- Destruction confirmation and optional GitHub Environment approval.

## Benefits

- Enables self-service infrastructure provisioning.
- Reduces manual AWS operational activities.
- Eliminates the need for direct AWS Console access for routine provisioning.
- Supports multiple AWS accounts through a centralized GitHub repository.
- Standardizes infrastructure deployment through reusable Terraform modules.
- Reduces configuration errors through automated validation.
- Provides independent Terraform state management for resources.
- Simplifies infrastructure destruction and decommissioning.
- Maintains historical Terraform configuration and state backups.
- Improves operational efficiency and infrastructure governance.

## Future Enhancements

Potential enhancements include:

- Additional AWS resource modules such as RDS, EBS, EFS, Lambda, and VPC.
- Automated EC2 naming convention validation.
- Mandatory resource tagging and policy enforcement.
- Automated cost estimation before provisioning.
- Integration with ServiceNow or another ITSM platform.
- Automated resource inventory and lifecycle reporting.
- Approval-based production provisioning.
- Automated email notifications for destruction operations.
- Centralized audit logging and deployment reporting.

## Conclusion

This project provides a centralized AWS self-service automation platform that simplifies the complete infrastructure lifecycle, from provisioning to decommissioning.

By combining Terraform modules, GitHub Actions, AWS OIDC authentication, and S3-based state management, the platform delivers a reusable, secure, and scalable approach to AWS infrastructure automation.

It reduces dependency on manual infrastructure operations while maintaining configuration consistency, resource traceability, and controlled infrastructure management.
