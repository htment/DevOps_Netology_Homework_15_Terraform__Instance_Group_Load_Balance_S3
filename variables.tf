variable "cloud_id" {
  description = "ID клиента Yandex Cloud"
  type        = string
}

variable "folder_id" {
  description = "ID каталога Yandex Cloud"
  type        = string
}

variable "default_zone" {
  description = "Зона доступности ru-central1-a"
  type        = string
  default     = "ru-central1-a"
}

variable "public_subnet_cidr" {
  description = "CIDR публичной подсети"
  type        = string
  default     = "192.168.10.0/24"
}

variable "private_subnet_cidr" {
  description = "CIDR приватной подсети"
  type        = string
  default     = "192.168.20.0/24"
}

variable "nat_instance_image_id" {
  description = "ID образа для NAT-инстанса (из задания)"
  type        = string
  default     = "fd80mrhj8fl2oe87o4e1"
}

variable "nat_instance_private_ip" {
  description = "Внутренний IP NAT-инстанса"
  type        = string
  default     = "192.168.10.254"
}

#variable "ssh_public_key" {
#  description = "Публичный SSH-ключ для доступа к ВМ"
#  type        = string
#  sensitive   = true
#  default     = file("~/.ssh/id_ed25519.pub")
#}

locals {
  ssh_public_key = file("~/.ssh/id_ed25519.pub")
}



variable "bucket_name" {
  description = "Имя бакета"
  type        = string
  default     = "hav-netology-test-bucket"
}


variable "lamp_image_id" {
  description = "ID образа LAMP (из задания)"
  type        = string
  default     = "fd827b91d99psvq5fjit"
}


variable "instance_group_size" {
  description = "Количество ВМ в группе"
  type        = number
  default     = 3
}



locals {
  user_script_content = templatefile("${path.module}/user_data.sh", {
    image_url = "https://storage.yandexcloud.net/${yandex_storage_bucket.this.bucket}/${yandex_storage_object.image.key}"
  })
}