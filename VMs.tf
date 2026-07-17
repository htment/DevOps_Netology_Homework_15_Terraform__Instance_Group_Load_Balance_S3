# data "yandex_compute_image" "ubuntu" {
#   family = "ubuntu-2204-lts"
# }



# ===== ВИРТУАЛЬНЫЕ МАШИНЫ =====
# NAT-инстанс (публичная подсеть, есть внешний IP)
resource "yandex_compute_instance" "nat" {
  name        = "nat-instance"
  hostname    = "nat-instance"
  platform_id = "standard-v3"
  zone        = var.default_zone

  resources {
    cores         = 2
    memory        = 1
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      image_id = var.nat_instance_image_id
      size     = 20
      type     = "network-hdd"
    }
  }
  scheduling_policy {
    preemptible = true
  }
  network_interface {
    subnet_id          = yandex_vpc_subnet.public.id
    ip_address         = var.nat_instance_private_ip
    nat                = true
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
# Тестовая ВМ в публичной подсети (есть внешний IP)
resource "yandex_compute_instance" "public_vm" {
  name        = "public-vm"
  hostname    = "public-vm"
  platform_id = "standard-v3"
  zone        = var.default_zone

  resources {
    cores         = 2
    memory        = 1
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      #image_id = data.yandex_compute_image.ubuntu.id
      image_id = var.lamp_image_id
      size     = 20
      type     = "network-hdd"
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.public.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.common.id]
  }

  scheduling_policy {
    preemptible = true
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
# Тестовая ВМ в приватной подсети (БЕЗ внешнего IP)
resource "yandex_compute_instance" "private_vm" {
  name        = "private-vm"
  hostname    = "private-vm"
  platform_id = "standard-v3"
  zone        = var.default_zone

  resources {
    cores         = 2
    memory        = 1
    core_fraction = 20
  }

  boot_disk {
    initialize_params {
      #image_id = data.yandex_compute_image.ubuntu.id
      image_id = var.lamp_image_id
      size     = 20
      type     = "network-hdd"
    }
  }

  scheduling_policy {
    preemptible = true
  }
  network_interface {
    subnet_id          = yandex_vpc_subnet.private.id
    nat                = false
    security_group_ids = [
      yandex_vpc_security_group.common.id,
      yandex_vpc_security_group.private.id
    ]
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
