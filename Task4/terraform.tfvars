cloud_id  = "b1gj4mqimg042p7dxxxx"
folder_id = "b1g3dtalhchhqt89xxxx"
zone      = "ru-central1-a"

project     = "future20"
environment = "prod"

public_subnet_cidr  = "10.10.10.0/24"
private_subnet_cidr = "10.10.20.0/24"
data_subnet_cidr    = "10.10.30.0/24"

allowed_https_cidrs = ["0.0.0.0/0"]
allowed_ssh_cidrs   = ["78.41.180.XX/32"]

ssh_user       = "ubuntu"
ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAXXXXXXXXXXXXX future20"

app_instance_count = 2

gateway_cores     = 2
gateway_memory    = 2
gateway_disk_size = 20

app_cores     = 2
app_memory    = 4
app_disk_size = 30

data_cores     = 4
data_memory    = 8
data_disk_size = 100

app_port  = 8080
data_port = 5432
