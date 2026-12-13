# AWS EC2 instance

Terraform configuration that launches a single EC2 instance on AWS.

## What it creates

- An EC2 instance running the latest Amazon Linux 2023 AMI (`t3.micro` by default)
- A security group with all outbound traffic allowed and optional SSH ingress
- An IAM role and instance profile with `AmazonSSMManagedInstanceCore`, so you can open a shell through SSM Session Manager without opening port 22
- An encrypted gp3 root volume, with IMDSv2 enforced

By default it uses a subnet of the default VPC. Set `subnet_id` to use your own.

## Prerequisites

- Terraform 1.5 or newer
- AWS credentials configured (for example `aws configure`, or `AWS_ACCESS_KEY_ID` / `AWS_SECRET_ACCESS_KEY`)
- A default VPC in the chosen region, or a `subnet_id`

## Usage

```bash
cd aws-ec2-instance
cp terraform.tfvars.example terraform.tfvars   # edit as needed
terraform init
terraform plan
terraform apply
```

Connect to the instance:

```bash
$(terraform output -raw ssm_connect_command)
```

Tear it down when done:

```bash
terraform destroy
```

## Inputs

| Name | Description | Default |
|------|-------------|---------|
| `aws_region` | AWS region | `eu-central-1` |
| `name` | Name prefix for resources | `demo-ec2` |
| `instance_type` | EC2 instance type | `t3.micro` |
| `subnet_id` | Subnet to launch in (null = default VPC) | `null` |
| `key_name` | Existing key pair for SSH | `null` |
| `ssh_allowed_cidrs` | CIDRs allowed on port 22 | `[]` |
| `root_volume_size` | Root volume size in GiB | `20` |
| `tags` | Tags applied to all resources | see `variables.tf` |

## Outputs

`instance_id`, `public_ip`, `private_ip`, `ssm_connect_command`

## Note

State is stored locally. For team use, add an `s3` backend block to `versions.tf`.
