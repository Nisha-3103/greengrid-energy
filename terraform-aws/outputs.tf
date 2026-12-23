
output "vpc_id" {
  description = "GreenGrid VPC ID"
  value       = aws_vpc.greengrid_vpc.id
}

output "public_subnet_id" {
  description = "GreenGrid public subnet ID"
  value       = aws_subnet.greengrid_public_subnet.id
}

output "security_group_id" {
  description = "GreenGrid security group ID"
  value       = aws_security_group.greengrid_sg.id
}

output "ec2_instance_id" {
  description = "GreenGrid EC2 instance ID"
  value       = aws_instance.greengrid_server.id
}

output "ec2_public_ip" {
  description = "GreenGrid EC2 public IP"
  value       = aws_instance.greengrid_server.public_ip
}

output "application_url" {
  description = "GreenGrid application URL"
  value       = "http://${aws_instance.greengrid_server.public_ip}:5000"
}
