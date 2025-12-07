data "yandex_dns_zone" "this" {
  dns_zone_id = var.dns_zone_id
}

data "yandex_vpc_address" "this" {
  address_id = var.public_ip_address_id
}

data "yandex_client_config" "client" {}
