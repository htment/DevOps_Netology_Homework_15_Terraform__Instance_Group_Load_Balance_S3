# target_group.tf

# Целевая группа для Network Load Balancer (уже есть)
resource "yandex_lb_target_group" "lamp_tg" {
  name = "lamp-tg"

  dynamic "target" {
    for_each = yandex_compute_instance_group.lamp.instances
    content {
      subnet_id = yandex_vpc_subnet.public.id
      address   = target.value.network_interface[0].ip_address
    }
  }
}

# Целевая группа для Application Load Balancer (добавляем)
resource "yandex_alb_target_group" "lamp_alb_tg" {
  name = "lamp-alb-tg"

  dynamic "target" {
    for_each = yandex_compute_instance_group.lamp.instances
    content {
      subnet_id = yandex_vpc_subnet.public.id
      ip_address = target.value.network_interface[0].ip_address
    }
  }
}