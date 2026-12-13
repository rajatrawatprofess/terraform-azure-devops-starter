output "instance_id" {
  description = "ID of the EC2 instance."
  value       = aws_instance.main.id
}

output "public_ip" {
  description = "Public IP of the instance (null if the subnet does not assign one)."
  value       = aws_instance.main.public_ip
}

output "private_ip" {
  description = "Private IP of the instance."
  value       = aws_instance.main.private_ip
}

output "ssm_connect_command" {
  description = "Command to open a shell on the instance via SSM Session Manager."
  value       = "aws ssm start-session --target ${aws_instance.main.id} --region ${var.aws_region}"
}
