output "alb_url" {
  value = "http://${module.web.alb_dns_name}"
}

output "db_endpoint" {
  value = module.db.db_endpoint
}
