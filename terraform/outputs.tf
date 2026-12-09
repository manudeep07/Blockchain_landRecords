
output "server_public_ip" {
  description = "Public IP address of EC2"
  value       = aws_instance.app.public_ip
}

output "application_url" {
  description = "Land Records application URL"
  value       = "http://${aws_instance.app.public_ip}:3000"
}

output "nagios_url" {
  description = "Nagios dashboard URL"
  value       = "http://${aws_instance.app.public_ip}/nagios4/"
}

output "ssh_command" {
  description = "SSH command to connect to EC2"
  value       = "ssh -i YOUR_KEY.pem ubuntu@${aws_instance.app.public_ip}"
}
