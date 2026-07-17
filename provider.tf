terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = ">= 0.47.0"
    }
  }
}

#provider "yandex" {
  # folder_id можно задать через переменную или через переменную окружения YC_FOLDER_ID
#  folder_id = var.folder_id
  # zone     = var.zone   # можно задать глобально, но мы будем указывать зону явно в ресурсах
#}

provider "yandex" {
  # token     = var.token
  cloud_id                 = var.cloud_id
  folder_id                = var.folder_id
  zone                     = var.default_zone
  service_account_key_file = file("~/.authorized_key.json")
}
