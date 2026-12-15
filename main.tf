
# ---------------------------------------------
# SonarQube Security Group
# ---------------------------------------------

resource "aws_security_group" "sonarqube" {
  name        = "${local.name}-sg"
  description = "SonarQube security group"
  vpc_id      = data.terraform_remote_state.roboshop_vpc.outputs.vpc_id

  # SonarQube UI access from laptop
  ingress {
    description = "SonarQube UI from my laptop"
    from_port   = 9000
    to_port     = 9000
    protocol    = "tcp"

    cidr_blocks = [
      data.terraform_remote_state.roboshop_vpc.outputs.my_public_ip
    ]
  }

  # SSH access from laptop
  ingress {
    description = "SSH from my laptop"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"

    cidr_blocks = [
      data.terraform_remote_state.roboshop_vpc.outputs.my_public_ip
    ]
  }

  # SonarQube access from Jenkins
  ingress {
    description = "SonarQube access from Jenkins"
    from_port   = 9000
    to_port     = 9000
    protocol    = "tcp"

    security_groups = [
      data.aws_security_group.jenkins_controller.id
    ]
  }

  # SonarQube access from Kubernetes workstation
  ingress {
    description = "SonarQube access from K8s workstation"
    from_port   = 9000
    to_port     = 9000
    protocol    = "tcp"

    security_groups = [
      data.aws_security_group.k8s_workstation.id
    ]
  }

  # Allow outbound traffic
  egress {
    description = "Allow outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, {
    Name = "${local.name}-sg"
  })
}

# ---------------------------------------------
# SonarQube EC2 Instance
# ---------------------------------------------

resource "aws_instance" "sonarqube" {
  ami                         = data.aws_ami.amazon_linux_2023.id
  instance_type               = var.instance_type
  subnet_id                   = data.terraform_remote_state.roboshop_vpc.outputs.public_subnets[0]
  associate_public_ip_address = true

  vpc_security_group_ids = [
    aws_security_group.sonarqube.id
  ]

  key_name = var.key_name

  user_data = file("${path.module}/userdata/sonarqube.sh")

  user_data_replace_on_change = false

  root_block_device {
    volume_size = var.root_volume_size
    volume_type = "gp3"
    encrypted   = true
  }

  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  tags = merge(local.common_tags, {
    Name = local.name
  })
}

# ---------------------------------------------
# Route53 DNS Record
# ---------------------------------------------

resource "aws_route53_record" "sonarqube" {
  zone_id = data.aws_route53_zone.optimusprime.zone_id
  name    = "sonarqube.${var.domain_name}"
  type    = "A"
  ttl     = 60

  records = [
    aws_instance.sonarqube.public_ip
  ]
}
