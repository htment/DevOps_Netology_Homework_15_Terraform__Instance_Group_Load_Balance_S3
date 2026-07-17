# instance_group.tf
locals {
  user_data_rendered = templatefile("${path.module}/user_data.sh", {
    image_url = "https://storage.yandexcloud.net/${yandex_storage_bucket.this.bucket}/${yandex_storage_object.image.key}"
  })
}

resource "yandex_compute_instance_group" "lamp" {
  name               = "lamp-ig"
  folder_id          = var.folder_id
  service_account_id = yandex_iam_service_account.ig_sa.id

  instance_template {
    platform_id = "standard-v3"
    resources {
      cores  = 2
      memory = 2
    }

    boot_disk {
      mode = "READ_WRITE"
      initialize_params {
        image_id = var.lamp_image_id   # fd827b91d99psvq5fjit
        size     = 20
      }
      

    }

    network_interface {
      subnet_ids = [yandex_vpc_subnet.public.id]   # используем существующую публичную подсеть
      nat        = true
      security_group_ids = [yandex_vpc_security_group.common.id] 
    }

    metadata = {
      # ВАЖНО: мы вручную добавляем #cloud-config, который съел yamlencode
      user-data = "#cloud-config\n${yamlencode({
        users = [
          {
            name                = "user"
            sudo                = "ALL=(ALL) NOPASSWD:ALL"
            shell               = "/bin/bash"
            ssh_authorized_keys = [trimspace(local.ssh_public_key)]
            lock_passwd         = true
          },
          {
            name              = "art"
            sudo              = "ALL=(ALL) NOPASSWD:ALL"
            shell             = "/bin/bash"
            passwd            = "$6$Pr6b83g.0r5k6Z4A$JEwruHhI25I1aGMT6iCcOHTpjcOBHiyPoXHknOi7ETyTOQZ5dO1j5yE6kgUYgYDpcC0KsWh7z0gcbqjNyKvl4/"
            lock_passwd       = false
          }
        ]
        runcmd = [
          # Принудительно включаем вход по паролю для тестового юзера
          "sed -i 's/^#*PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config",
          "systemctl restart sshd",
          # Ваш скрипт
          local.user_script_content
        ]
      })}"
    }
    
  }

  scale_policy {
    fixed_scale {
      size = var.instance_group_size
    }
  }

  allocation_policy {
    zones = [var.default_zone]
  }

  deploy_policy {
    max_unavailable = 1
    max_expansion   = 1
  }

  health_check {
    interval = 30
    timeout  = 10
    http_options {
      port = 80
      path = "/"
    }
  }

  # целевая группа для Network Load Balancer создаётся автоматически
 # target_group_name = "lamp-tg"
}