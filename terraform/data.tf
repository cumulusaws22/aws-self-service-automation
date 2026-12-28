data "aws_caller_identity" "current" {}

data "aws_ami" "selected" {
  most_recent = true

  owners = (
    #var.operating_system == "Amazon Linux 2023" ? ["amazon"] :
    var.operating_system == "Amazon Linux 2023" ? ["137112412989"] :
    var.operating_system == "Ubuntu 24.04" ? ["099720109477"] :
    var.operating_system == "Red Hat Enterprise Linux 9" ? ["309956199498"] :
    var.operating_system == "Windows Server 2022" ? ["801119661308"] :
    []
  )

  filter {
    name = "name"

    values = (
      var.operating_system == "Amazon Linux 2023" ? ["al2023-ami-2023.*-x86_64"] :
      var.operating_system == "Ubuntu 24.04" ? ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"] :
      var.operating_system == "Red Hat Enterprise Linux 10" ? ["RHEL-10*"] :
      var.operating_system == "Windows Server 2025" ? ["Windows_Server-2025-English-Full-Base-*"] :
      []
    )
  }

  filter {
    name   = "state"
    values = ["available"]
  }

  filter {
    name   = "architecture"
    values = ["x86_64"]
  }
}