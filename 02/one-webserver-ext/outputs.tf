output "myinstance_public_ip" {
  description = "myinstance Public IP"
  value = aws_instance.myinstance.public_ip
}

variable "web_port" {
    description = "My Web Server Port"
    type = number
    default = 80
}