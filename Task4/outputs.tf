output "network_id" {
  description = "ID of the created VPC network."
  value       = yandex_vpc_network.main.id
}

output "public_subnet_id" {
  description = "ID of the public subnet."
  value       = yandex_vpc_subnet.public.id
}

output "private_subnet_id" {
  description = "ID of the private application subnet."
  value       = yandex_vpc_subnet.private.id
}

output "data_subnet_id" {
  description = "ID of the private data subnet."
  value       = yandex_vpc_subnet.data.id
}

output "gateway_public_ip" {
  description = "Public IP address of the gateway instance."
  value       = yandex_compute_instance.gateway.network_interface[0].nat_ip_address
}

output "app_private_ips" {
  description = "Private IP addresses of application instances."
  value       = yandex_compute_instance.app[*].network_interface[0].ip_address
}

output "data_private_ip" {
  description = "Private IP address of the data instance."
  value       = yandex_compute_instance.data.network_interface[0].ip_address
}

output "automation_artifacts_bucket" {
  description = "Private bucket for automation artifacts or Terraform state."
  value       = yandex_storage_bucket.automation_artifacts.bucket
}
