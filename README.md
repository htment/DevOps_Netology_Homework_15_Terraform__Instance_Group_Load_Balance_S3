# Домашнее задание к занятию «Вычислительные мощности. Балансировщики нагрузки»  

### Подготовка к выполнению задания

1. Домашнее задание состоит из обязательной части, которую нужно выполнить на провайдере Yandex Cloud, и дополнительной части в AWS (выполняется по желанию). 
2. Все домашние задания в блоке 15 связаны друг с другом и в конце представляют пример законченной инфраструктуры.  
3. Все задания нужно выполнить с помощью Terraform. Результатом выполненного домашнего задания будет код в репозитории. 
4. Перед началом работы настройте доступ к облачным ресурсам из Terraform, используя материалы прошлых лекций и домашних заданий.

---
## Задание 1. Yandex Cloud 

**Что нужно сделать**

1. Создать бакет Object Storage и разместить в нём файл с картинкой:

 - Создать бакет в Object Storage с произвольным именем (например, _имя_студента_дата_).
 - Положить в бакет файл с картинкой.
 - Сделать файл доступным из интернета.
 
2. Создать группу ВМ в public подсети фиксированного размера с шаблоном LAMP и веб-страницей, содержащей ссылку на картинку из бакета:

 - Создать Instance Group с тремя ВМ и шаблоном LAMP. Для LAMP рекомендуется использовать `image_id = fd827b91d99psvq5fjit`.
 - Для создания стартовой веб-страницы рекомендуется использовать раздел `user_data` в [meta_data](https://cloud.yandex.ru/docs/compute/concepts/vm-metadata).
 - Разместить в стартовой веб-странице шаблонной ВМ ссылку на картинку из бакета.
 - Настроить проверку состояния ВМ.
 
3. Подключить группу к сетевому балансировщику:

 - Создать сетевой балансировщик.
 - Проверить работоспособность, удалив одну или несколько ВМ.
4. (дополнительно)* Создать Application Load Balancer с использованием Instance group и проверкой состояния.

Полезные документы:

- [Compute instance group](https://registry.terraform.io/providers/yandex-cloud/yandex/latest/docs/resources/compute_instance_group).
- [Network Load Balancer](https://registry.terraform.io/providers/yandex-cloud/yandex/latest/docs/resources/lb_network_load_balancer).
- [Группа ВМ с сетевым балансировщиком](https://cloud.yandex.ru/docs/compute/operations/instance-groups/create-with-balancer).


# Проект: Yandex Cloud с Object Storage, Instance Group и балансировщиками


![alt text](image-8.png)
Создать инфраструктуру в Yandex Cloud с помощью Terraform, включающую:

Бакет Object Storage с публичной картинкой.

Группу из 3 ВМ на образе LAMP, на каждой из которых развёрнута веб‑страница со ссылкой на картинку из бакета.

Network Load Balancer (NLB) с проверкой состояния.

(Дополнительно) Application Load Balancer (ALB) с проверкой состояния (через L7‑балансировку).

Проверить отказоустойчивость: после удаления одной из ВМ балансировщики перестают направлять трафик на неё.

```
DevOps_Terraform_yandex_cloud_Instance_Group_Load_Balancer/
├── .gitignore
├── README.md                     # этот файл
├── image.jpg                     # файл картинки (должен быть в корне)
├── user_data.sh                  # скрипт инициализации веб‑сервера
├── provider.tf                   # настройка провайдера Yandex Cloud
├── variables.tf                  # объявление переменных
├── personal.auto.tfvars          # файл с реальными значениями переменных (не добавлять в Git!)
├── vps.tf                        # сеть, подсети и группы безопасности
├── VMs.tf                        # NAT, публичная и приватная ВМ (существующие)
├── bucket.tf                     # бакет и загрузка картинки
├── service_account.tf            # сервисный аккаунт для Instance Group
├── instance_group.tf             # Instance Group с LAMP
├── target_group.tf               # отдельная целевая группа для балансировщиков
├── nlb.tf                        # Network Load Balancer
├── alb.tf                        # Application Load Balancer (опционально)
└── outputs.tf                    # выходные переменные
```

#  Настройка переменных
В файле ``variables.tf`` объявлены все переменные. В корне проекта создайте файл`` personal.auto.tfvars`` (он будет автоматически загружен Terraform) и заполните его:

```
# personal.auto.tfvars
cloud_id   = "ваш_cloud_id"
folder_id  = "ваш_folder_id"
default_zone = "ru-central1-a"
```
## Аутентификация в Yandex Cloud
```
provider "yandex" {
  cloud_id                 = var.cloud_id
  folder_id                = var.folder_id
  zone                     = var.default_zone
  service_account_key_file = file("~/.authorized_key.json")
}
```
Создайте сервисный аккаунт в консоли Yandex Cloud с ролью editor.
Сгенерируйте для него авторизованный ключ (формат JSON).
Сохраните файл как ~/.authorized_key.json (или укажите другой путь).

# ключевые файлы

![alt text](image.png)


```user_data.sh```

Он будет передан в metadata каждой ВМ через templatefile.
```
#!/bin/bash
set -e
cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html>
<head><title>LAMP with Yandex Object Storage</title></head>
<body>
<h1>Hello from Instance Group</h1>
<p>Hostname: $(hostname)</p>
<p><img src="${image_url}" alt="Image from bucket" width="400"></p>
</body>
</html>
EOF
systemctl enable httpd
systemctl start httpd
```


``bucket.tf`` – создание бакета и загрузка картинки
```
resource "yandex_storage_bucket" "this" {
  bucket = var.bucket_name
  acl    = "public-read"   # можно заменить на grant, чтобы убрать warning

  anonymous_access_flags {
    read = true
    list = false
  }

  max_size = 1048576
  default_storage_class = "COLD"
}

resource "yandex_storage_object" "image" {
  bucket       = yandex_storage_bucket.this.bucket
  key          = "image.jpg"
  source       = "${path.module}/image.jpg"
  content_type = "image/jpeg"
  acl          = "public-read"
}
```

``
service_account.tf ``– сервисный аккаунт для Instance Group

```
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
```

```instance_group.tf``` – группа ВМ
```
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
      mode = "IMAGE"
      initialize_params {
        image_id = var.lamp_image_id   # fd827b91d99psvq5fjit (LAMP)
        size     = 20
      }
    }

    network_interface {
      subnet_ids = [yandex_vpc_subnet.public.id]
      nat        = true
    }

    metadata = {
      user-data = local.user_data_rendered
    }
  }

  scale_policy {
    fixed_scale {
      size = var.instance_group_size   # 3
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
}
```

```nlb.tf ```– Network Load Balancer
```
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
    target_group_id = yandex_lb_target_group.lamp_tg.id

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
}resource "yandex_lb_network_load_balancer" "nlb" {
  name = "lamp-nlb"

  listener {
    name = "http-listener"
    port = 80
    external_address_spec {
      ip_version = "ipv4"
    }
  }

  attached_target_group {
    target_group_id = yandex_lb_target_group.lamp_tg.id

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
```


```alb.tf ```– Application Load Balancer 
```
resource "yandex_alb_backend_group" "backend" {
  name = "lamp-alb-backend"

  http_backend {
    name = "http-backend"
    weight = 1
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
    target_group_ids = [yandex_lb_target_group.lamp_tg.id]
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
  network_id = yandex_vpc_network.vpc_main.id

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
```


```outputs.tf ```– вывод информации


```
output "image_url" {
  value = "https://storage.yandexcloud.net/${yandex_storage_bucket.this.bucket}/${yandex_storage_object.image.key}"
}

output "nlb_ip" {
  value = flatten([for listener in yandex_lb_network_load_balancer.nlb.listener : [for spec in listener.external_address_spec : spec.address]])[0]
}

output "alb_ip" {
  value = flatten([
    for listener in yandex_alb_load_balancer.alb.listener :
    [
      for endpoint in listener.endpoint :
      [
        for addr in endpoint.address :
        addr.external_ipv4_address[0].address
      ]
    ]
  ])[0]
}
```



# Применяем
```
terraform init
```
![alt text](image-1.png)
```
terraform plan
```
![alt text](image-2.png)

```
terraform apply -auto-approve
```
![alt text](image-6.png)
![alt text](image-3.png)
* Посмотрим каритнку  в бакете 
https://storage.yandexcloud.net/hav-netology-test-bucket/image.jpg
![alt text](image-4.png)


* через nlb_ip
http://158.160.147.6/
![alt text](image-5.png)

* через alb 
![alt text](image-9.png)
![alt text](image-10.png)


## Удаление ресурсов
Чтобы не тратить средства, после проверки уничтожьте всё:

```
terraform destroy -auto-approve
```

# DevOps_Netology_Homework_15_Terraform__Instance_Group_Load_Balance_S3
