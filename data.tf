
# ---------------------------------------------
# Existing RoboShop VPC Remote State
# ---------------------------------------------

data "terraform_remote_state" "roboshop_vpc" {
  backend = "s3"

  config = {
    bucket = "roboshop-tf-state-${var.aws_account_id}"
    key    = "${var.project}/${var.environment}/bootstrap/vpc/terraform.tfstate"
    region = var.aws_region
  }
}

# ---------------------------------------------
# Route 53 Public Hosted Zone
# ---------------------------------------------

data "aws_route53_zone" "optimusprime" {
  name         = var.domain_name
  private_zone = false
}

# ---------------------------------------------
# Amazon Linux 2023 AMI
# ---------------------------------------------

data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }
}

# ---------------------------------------------
# Current AWS Account Identity
# ---------------------------------------------

data "aws_caller_identity" "current" {}

# ---------------------------------------------
# Existing Jenkins Security Group
# ---------------------------------------------

data "aws_security_group" "jenkins_controller" {
  name   = "${var.project}-${var.environment}-jenkins-controller-sg"
  vpc_id = data.terraform_remote_state.roboshop_vpc.outputs.vpc_id
}

# ---------------------------------------------
# Existing Kubernetes Workstation Security Group
# ---------------------------------------------

data "aws_security_group" "k8s_workstation" {
  name   = "${var.project}-${var.environment}-k8s-workstation-sg"
  vpc_id = data.terraform_remote_state.roboshop_vpc.outputs.vpc_id
}
