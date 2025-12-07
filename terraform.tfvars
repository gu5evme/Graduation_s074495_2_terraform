dns_zone_id = "dnsctsc67j6rk5n16flt"
public_ip_address_id = "e9bsoicslm9um6dcis9m"

cidr_blocks = [
  ["10.1.0.0/24"],
  ["10.2.0.0/24"],
  ["10.3.0.0/24"]
]

ingress_nginx_values_set = [
  {
    name = "controller.config.strict-validate-path-type"
    value = "true"
  },
  {
    name = "controller.replicaCount"
    value = "2"
  }
]

nginx_le_issuers_set = [
  {
    name = "letsencrypt.staging.email"
    value = "letsencrypt@074495.ru"
  },
  {
    name = "letsencrypt.prod.email"
    value = "letsencrypt@074495.ru"
  }
]
