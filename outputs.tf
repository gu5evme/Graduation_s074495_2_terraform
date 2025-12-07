output "kube_external_cluster_cmd" {
  value = module.kube.external_cluster_cmd
  description = "Команда аутентификации в кластере Kubernetes при развертывании с публичным доступом"
}

output "kube_internal_cluster_cmd" {
  value = module.kube.internal_cluster_cmd
  description = "Команда аутентификации в кластере Kubernetes при развертывании без публичного доступа"
}

output "kube_external_v4_endpoint" {
  value = module.kube.external_v4_endpoint
  description = "Адрес кластера Kubernetes при развертывании с публичным доступом"
}

output "kube_internal_v4_endpoint" {
  value = module.kube.internal_v4_endpoint
  description = "Адрес кластера Kubernetes при развертывании без публичного доступа"
}

output "kube_ca_certificate" {
  value = module.kube.cluster_ca_certificate
  description = "Сертификат кластера Kubernetes"
}

output "postgresql_host_fqdn" {
  value = yandex_mdb_postgresql_cluster.this.host[0].fqdn
  description = "FQDN имя хоста PostgreSQL"
}
