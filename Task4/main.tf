terraform {
  required_version = ">= 1.6.0"

  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "~> 0.140"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "yandex" {
  cloud_id  = var.cloud_id
  folder_id = var.folder_id
  zone      = var.zone
}

locals {
  name_prefix = "${var.project}-${var.environment}"

  common_labels = {
    project     = var.project
    environment = var.environment
    managed_by  = "terraform"
  }
}

resource "random_id" "bucket_suffix" {
  byte_length = 4
}

data "yandex_compute_image" "ubuntu" {
  family = var.image_family
}

resource "yandex_vpc_network" "main" {
  name        = "${local.name_prefix}-network"
  description = "Network for Future 2.0 cloud landing zone"
  labels      = local.common_labels
}

resource "yandex_vpc_subnet" "public" {
  name           = "${local.name_prefix}-public-subnet"
  zone           = var.zone
  network_id     = yandex_vpc_network.main.id
  v4_cidr_blocks = [var.public_subnet_cidr]
  labels         = local.common_labels
}

resource "yandex_vpc_subnet" "private" {
  name           = "${local.name_prefix}-private-subnet"
  zone           = var.zone
  network_id     = yandex_vpc_network.main.id
  v4_cidr_blocks = [var.private_subnet_cidr]
  labels         = local.common_labels
}

resource "yandex_vpc_subnet" "data" {
  name           = "${local.name_prefix}-data-subnet"
  zone           = var.zone
  network_id     = yandex_vpc_network.main.id
  v4_cidr_blocks = [var.data_subnet_cidr]
  labels         = local.common_labels
}

resource "yandex_vpc_security_group" "gateway" {
  name        = "${local.name_prefix}-gateway-sg"
  description = "Public ingress for API Gateway and SSH administration"
  network_id  = yandex_vpc_network.main.id
  labels      = local.common_labels

  ingress {
    protocol       = "TCP"
    description    = "HTTPS from the internet"
    v4_cidr_blocks = var.allowed_https_cidrs
    port           = 443
  }

  ingress {
    protocol       = "TCP"
    description    = "SSH from trusted admin networks"
    v4_cidr_blocks = var.allowed_ssh_cidrs
    port           = 22
  }

  egress {
    protocol       = "ANY"
    description    = "Outbound access"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_vpc_security_group" "app" {
  name        = "${local.name_prefix}-app-sg"
  description = "Private application services"
  network_id  = yandex_vpc_network.main.id
  labels      = local.common_labels

  ingress {
    protocol          = "TCP"
    description       = "Application traffic from gateway"
    security_group_id = yandex_vpc_security_group.gateway.id
    port              = var.app_port
  }

  ingress {
    protocol          = "TCP"
    description       = "SSH through gateway"
    security_group_id = yandex_vpc_security_group.gateway.id
    port              = 22
  }

  egress {
    protocol       = "ANY"
    description    = "Outbound access through NAT"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_vpc_security_group" "data" {
  name        = "${local.name_prefix}-data-sg"
  description = "Private data services"
  network_id  = yandex_vpc_network.main.id
  labels      = local.common_labels

  ingress {
    protocol          = "TCP"
    description       = "Data access from app services"
    security_group_id = yandex_vpc_security_group.app.id
    port              = var.data_port
  }

  ingress {
    protocol          = "TCP"
    description       = "SSH through gateway"
    security_group_id = yandex_vpc_security_group.gateway.id
    port              = 22
  }

  egress {
    protocol       = "ANY"
    description    = "Outbound access through NAT"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_compute_disk" "gateway_boot" {
  name     = "${local.name_prefix}-gateway-boot"
  type     = var.disk_type
  zone     = var.zone
  image_id = data.yandex_compute_image.ubuntu.id
  size     = var.gateway_disk_size
  labels   = local.common_labels
}

resource "yandex_compute_instance" "gateway" {
  name        = "${local.name_prefix}-gateway"
  hostname    = "${local.name_prefix}-gateway"
  platform_id = var.platform_id
  zone        = var.zone
  labels      = local.common_labels

  resources {
    cores  = var.gateway_cores
    memory = var.gateway_memory
  }

  boot_disk {
    disk_id = yandex_compute_disk.gateway_boot.id
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.public.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.gateway.id]
  }

  metadata = {
    ssh-keys = "${var.ssh_user}:${var.ssh_public_key}"
  }
}

resource "yandex_compute_disk" "app_boot" {
  count    = var.app_instance_count
  name     = "${local.name_prefix}-app-${count.index + 1}-boot"
  type     = var.disk_type
  zone     = var.zone
  image_id = data.yandex_compute_image.ubuntu.id
  size     = var.app_disk_size
  labels   = local.common_labels
}

resource "yandex_compute_instance" "app" {
  count       = var.app_instance_count
  name        = "${local.name_prefix}-app-${count.index + 1}"
  hostname    = "${local.name_prefix}-app-${count.index + 1}"
  platform_id = var.platform_id
  zone        = var.zone
  labels      = local.common_labels

  resources {
    cores  = var.app_cores
    memory = var.app_memory
  }

  boot_disk {
    disk_id = yandex_compute_disk.app_boot[count.index].id
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.private.id
    nat                = false
    security_group_ids = [yandex_vpc_security_group.app.id]
  }

  metadata = {
    ssh-keys = "${var.ssh_user}:${var.ssh_public_key}"
  }
}

resource "yandex_compute_disk" "data_boot" {
  name     = "${local.name_prefix}-data-boot"
  type     = var.disk_type
  zone     = var.zone
  image_id = data.yandex_compute_image.ubuntu.id
  size     = var.data_disk_size
  labels   = local.common_labels
}

resource "yandex_compute_instance" "data" {
  name        = "${local.name_prefix}-data"
  hostname    = "${local.name_prefix}-data"
  platform_id = var.platform_id
  zone        = var.zone
  labels      = local.common_labels

  resources {
    cores  = var.data_cores
    memory = var.data_memory
  }

  boot_disk {
    disk_id = yandex_compute_disk.data_boot.id
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.data.id
    nat                = false
    security_group_ids = [yandex_vpc_security_group.data.id]
  }

  metadata = {
    ssh-keys = "${var.ssh_user}:${var.ssh_public_key}"
  }
}

resource "yandex_storage_bucket" "automation_artifacts" {
  bucket = "${local.name_prefix}-automation-artifacts-${random_id.bucket_suffix.hex}"
  folder_id = var.folder_id
  tags   = local.common_labels

  versioning {
    enabled = true
  }
}
