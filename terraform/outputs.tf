output "ec2_public_ip" {
  description = "Public IP address of the E-Commerce EC2 instance"
  value       = aws_instance.ecommerce_server.public_ip
}

output "ec2_public_dns" {
  description = "Public DNS of the E-Commerce EC2 instance"
  value       = aws_instance.ecommerce_server.public_dns
}

output "frontend_url" {
  description = "Direct URL to access the E-Commerce Frontend"
  value       = "http://${aws_instance.ecommerce_server.public_ip}"
}
