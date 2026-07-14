variable "cloud_id" {
  description = "Yandex Cloud ID."
  type        = string
}

variable "folder_id" {
  description = "Yandex Cloud folder ID."
  type        = string
}

variable "zone" {
  description = "Availability zone for resources."
  type        = string
  default     = "ru-central1-a"
}

variable "project" {
  description = "Project name used in resource names and labels."
  type        = string
  default     = "future20"
}

variable "environment" {
  description = "Environment name."
  type        = string
  default     = "prod"
}

variable "image_family" {
  description = "Compute image family."
  type        = string
  default     = "ubuntu-2204-lts"
}

variable "platform_id" {
  description = "Compute platform ID."
  type        = string
  default     = "standard-v3"
}

variable "disk_type" {
  description = "Boot disk type."
  type        = string
  default     = "network-ssd"
}

variable "public_subnet_cidr" {
  description = "CIDR for public subnet."
  type        = string
  default     = "10.10.10.0/24"
}

variable "private_subnet_cidr" {
  description = "CIDR for private application subnet."
  type        = string
  default     = "10.10.20.0/24"
}

variable "data_subnet_cidr" {
  description = "CIDR for private data subnet."
  type        = string
  default     = "10.10.30.0/24"
}

variable "allowed_https_cidrs" {
  description = "CIDRs allowed to reach HTTPS endpoint."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "allowed_ssh_cidrs" {
  description = "CIDRs allowed to connect over SSH."
  type        = list(string)
  default     = ["203.0.113.10/32"]
}

variable "ssh_user" {
  description = "SSH user for compute instances."
  type        = string
  default     = "ubuntu"
}

variable "ssh_public_key" {
  description = "Public SSH key used for compute metadata."
  type        = string
}

variable "app_instance_count" {
  description = "Number of application instances."
  type        = number
  default     = 2
}

variable "gateway_cores" {
  description = "Gateway instance CPU cores."
  type        = number
  default     = 2
}

variable "gateway_memory" {
  description = "Gateway instance memory in GB."
  type        = number
  default     = 2
}

variable "gateway_disk_size" {
  description = "Gateway boot disk size in GB."
  type        = number
  default     = 20
}

variable "app_cores" {
  description = "Application instance CPU cores."
  type        = number
  default     = 2
}

variable "app_memory" {
  description = "Application instance memory in GB."
  type        = number
  default     = 4
}

variable "app_disk_size" {
  description = "Application boot disk size in GB."
  type        = number
  default     = 30
}

variable "data_cores" {
  description = "Data instance CPU cores."
  type        = number
  default     = 4
}

variable "data_memory" {
  description = "Data instance memory in GB."
  type        = number
  default     = 8
}

variable "data_disk_size" {
  description = "Data instance boot disk size in GB."
  type        = number
  default     = 100
}

variable "app_port" {
  description = "Private application port."
  type        = number
  default     = 8080
}

variable "data_port" {
  description = "Private data service port."
  type        = number
  default     = 5432
}
