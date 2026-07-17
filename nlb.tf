# nlb.tf
resource "yandex_lb_network_load_balancer" "nlb" {
  name = "lamp-nlb"

  listener {
    name = "http-listener"
    port = 80
    external_address_spec {
      ip_version = "ipv4"
    }
  }

  attached_target_group {
    target_group_id = yandex_lb_target_group.lamp_tg.id   # изменено

    healthcheck {
      name = "http-check"
      http_options {
        port = 80
        path = "/"
      }
      interval = 30
      timeout  = 10
    }
  }
}