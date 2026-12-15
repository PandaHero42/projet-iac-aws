output "public_dns" {
  value = module.application.public_dns
}

output "url" {
  value = "http://${module.application.public_dns}"
}