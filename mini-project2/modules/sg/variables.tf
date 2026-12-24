variable "vpc_id" {
  
}

variable "albsg_tag" {
  default = {Name = "alb_sg"}
}

variable "websg_tag" {
    default = {Name = "web_sg"}
}

variable "dbsg_tag" {
    default = {Name = "db_sg"}
}