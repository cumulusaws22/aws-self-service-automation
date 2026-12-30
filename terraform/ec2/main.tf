
locals {
  create_ec2 = contains(["ec2", "all"], var.resource_selection)
}

resource "aws_instance" "ec2" {
  count = local.create_ec2 ? 1 : 0

  ami                    = data.aws_ami.selected.id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  availability_zone      = var.availability_zone
  vpc_security_group_ids = var.security_group_ids
  key_name               = var.key_pair_name

  root_block_device {
    volume_size           = var.root_volume_size
    volume_type           = var.root_volume_type
    encrypted             = true
    delete_on_termination = true
  }

  tags = {
    Name        = var.instance_name
    Environment = var.environment
    AccountID   = var.aws_account_id
    ManagedBy   = "GitHubActions"
    Backup      = var.backup_config
    Patching    = var.patching_config
  }
}

