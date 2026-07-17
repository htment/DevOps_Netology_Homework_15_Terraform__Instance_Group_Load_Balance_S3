
# alb.tf
resource "yandex_alb_backend_group" "backend" {
  name = "lamp-alb-backend"

  http_backend {
    name = "http-backend"
    weight = 1
    port = 80
    load_balancing_config {
      panic_threshold = 50
    }
    healthcheck {
      timeout  = "10s"
      interval = "30s"
      http_healthcheck {
        path = "/"
        
      }
    }
    target_group_ids = [yandex_alb_target_group.lamp_alb_tg.id]   # изменено
  }
}

resource "yandex_alb_http_router" "router" {
  name = "lamp-alb-router"
}

resource "yandex_alb_virtual_host" "host" {
  name           = "lamp-host"
  http_router_id = yandex_alb_http_router.router.id
  route {
    name = "default"
    http_route {
      http_route_action {
        backend_group_id = yandex_alb_backend_group.backend.id
        timeout          = "60s"
      }
    }
  }
}

resource "yandex_alb_load_balancer" "alb" {
  name = "lamp-alb"
  network_id = yandex_vpc_network.vpc_main.id   # существующая сеть

  allocation_policy {
    location {
      zone_id   = var.default_zone
      subnet_id = yandex_vpc_subnet.public.id
    }
  }

  listener {
    name = "http-listener"
    endpoint {
      address {
        external_ipv4_address {}
      }
      ports = [80]
    }
    http {
      handler {
        http_router_id = yandex_alb_http_router.router.id
      }
    }
  }
}