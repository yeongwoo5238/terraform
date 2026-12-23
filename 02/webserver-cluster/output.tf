output "myALB_dns_name" {
  value       = aws_lb.myALB.dns_name
  description = "The domain name of the load balancer"
}