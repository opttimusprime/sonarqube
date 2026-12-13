
# ---------------------------------------------
# VPC ID
# ---------------------------------------------

output "roboshop_vpc_id" {
  value = data.terraform_remote_state.roboshop_vpc.outputs.vpc_id
}

# ---------------------------------------------
# SonarQube Instance ID
# ---------------------------------------------

output "sonarqube_instance_id" {
  value = aws_instance.sonarqube.id
}

# ---------------------------------------------
# SonarQube Security Group
# ---------------------------------------------

output "sonarqube_security_group_id" {
  value = aws_security_group.sonarqube.id
}

# ---------------------------------------------
# SonarQube Private IP
# ---------------------------------------------

output "sonarqube_private_ip" {
  value = aws_instance.sonarqube.private_ip
}

# ---------------------------------------------
# SonarQube Public IP
# ---------------------------------------------

output "sonarqube_public_ip" {
  value = aws_instance.sonarqube.public_ip
}

# ---------------------------------------------
# SonarQube Public URL
# ---------------------------------------------

output "sonarqube_url" {
  value = "http://${aws_route53_record.sonarqube.fqdn}:9000"
}

# ---------------------------------------------
# SonarQube Internal URL for Jenkins
# ---------------------------------------------

output "sonarqube_internal_url" {
  value = "http://${aws_instance.sonarqube.private_ip}:9000"
}
