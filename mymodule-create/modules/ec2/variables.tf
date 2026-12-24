variable "vpc_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "key_name" {
  type    = string
  default = "mykeypair"
}

variable "public_key_path" {
  type    = string
  default = "~/.ssh/id_rsa.pub"
}