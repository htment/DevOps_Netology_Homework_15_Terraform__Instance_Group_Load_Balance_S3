# ===== ВЫХОДНЫЕ ДАННЫЕ =====
output "nat_instance_public_ip" {
  value = yandex_compute_instance.nat.network_interface.0.nat_ip_address
}

output "public_vm_public_ip" {
  value = yandex_compute_instance.public_vm.network_interface.0.nat_ip_address
}

output "private_vm_internal_ip" {
  value = yandex_compute_instance.private_vm.network_interface.0.ip_address
}

output "ssh_to_public_vm" {
  value = "ssh user@${yandex_compute_instance.public_vm.network_interface.0.nat_ip_address}"
}

output "ssh_to_private_vm_via_nat" {
  value = "ssh -J user@${yandex_compute_instance.nat.network_interface.0.nat_ip_address} user@${yandex_compute_instance.private_vm.network_interface.0.ip_address}"
}

# Новые выходные данные для задания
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