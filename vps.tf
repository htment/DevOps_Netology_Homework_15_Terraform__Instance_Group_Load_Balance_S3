resource "yandex_vpc_network" "vpc_main" {
  name = "vpc_main"
  description = "vpc_main"
  #network_id = "${yandex_vpc_network.vpc.id}"
}

# Публичная подсеть
resource "yandex_vpc_subnet" "public" {
  name           = "public"
  zone           = var.default_zone
  network_id     = yandex_vpc_network.vpc_main.id
  v4_cidr_blocks = [var.public_subnet_cidr]
}


# Приватная подсеть
resource "yandex_vpc_subnet" "private" {
  name           = "private"
  zone           = var.default_zone
  network_id     = yandex_vpc_network.vpc_main.id
  v4_cidr_blocks = [var.private_subnet_cidr]
}


# ===== ГРУППЫ БЕЗОПАСНОСТИ =====
# Общая группа (для всех ВМ)
resource "yandex_vpc_security_group" "common" {
  name        = "common-sg"
  description = "Разрешён SSH и исходящий трафик"
  network_id  = yandex_vpc_network.vpc_main.id

  ingress {
    protocol       = "TCP"
    description    = "SSH access"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 22
  }

  ingress {
    protocol       = "TCP"
    description    = "HTTP from ALB health checks"
    v4_cidr_blocks = ["0.0.0.0/0"]
    port           = 80
  }

  ingress {
    protocol       = "TCP"
    description    = "HTTP from ALB subnet"
    v4_cidr_blocks = [var.public_subnet_cidr]
    port           = 80
  }

  egress {
    protocol       = "ANY"
    description    = "Allow all outbound"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}
# Дополнительная группа для приватной ВМ (SSH только из public подсети)
resource "yandex_vpc_security_group" "private" {
  name        = "private-sg"
  description = "SSH только из public подсети"
  network_id  = yandex_vpc_network.vpc_main.id

  ingress {
    protocol       = "TCP"
    description    = "SSH from public subnet"
    v4_cidr_blocks = [var.public_subnet_cidr]
    port           = 22
  }

  egress {
    protocol       = "ANY"
    description    = "Allow all outbound"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}



