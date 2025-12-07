variable "environment" {
  type        = string
  description = "Название окружения. Примеры: prod, test, dev и т.д. Переменная пока не используется"
  default = "prod"
}

variable "labels" {
  type        = map(string)
  description = "Теги"
  default = {
    "type"       = "infra"
    "created_by" = "gitlab_ci"
  }
}

variable "network_name" {
  type        = string
  description = "Название сети VPC для инфраструктуры приложения yelb"
  default     = "yelb"
}

variable "cidr_blocks" {
  type        = list(list(string))
  description = <<-EOF
    Список подсетей для создания в каждой зоне доступности. Должен быть равен количеству зон

    Пример:
    ```
    cidr_blocks = [
      ["10.1.0.0/24"],
      ["10.2.0.0/24"],
      ["10.3.0.0/24"]
    ]
    ```
  EOF
}

variable "az" {
  type        = list(string)
  description = "Зоны доступности"
  default = [
    "ru-central1-a",
    "ru-central1-b",
    "ru-central1-d"
  ]
}

variable "az_single" {
  type        = string
  description = "Зона доступности для развертывания одиночных эелементов"
  default     = "ru-central1-d"
}

variable "dns_zone_id" {
  type        = string
  description = "ID существующей публичной DNS зоны. Зона создана заранее чтобы не ждать обновления DNS"
}

variable "public_ip_address_id" {
  type        = string
  description = "ID существующего публичного IP адреса. IP выделен заранее чтобы не ждать обновления DNS"
}

variable "k8s_cluster_name" {
  type        = string
  description = "Название кластера Kubernetes"
  default     = "kube"
}

variable "k8s_cluster_version" {
  type        = string
  description = "Версия кластера Kubernetes"
  default     = "1.32"
}

variable "k8s_release_channel" {
  type        = string
  description = <<-EOF
    Канал получения обновлений Managed Service for Kubernetes:
    - **RAPID** — содержит последние версии Kubernetes. Частые обновления с новой функциональностью и улучшениями. Нельзя отключить автообновления.
    - **REGULAR** — содержит различные версии Kubernetes. Обновления порциями попадают через некоторое время после того, как были предоставлены на канале RAPID. Можно отключить автообновления.
    - **STABLE** — содержит стабильные версии Kubernetes. Происходят только обновления, касающиеся исправления ошибок или улучшения безопасности. Можно отключить автообновления.
  EOF
  default     = "STABLE"
}

variable "k8s_maint_window" {
  type        = list(map(string))
  description = "Параметры окна обслуживания для кластера Kubernetes"
  default = [{
    "day"        = "monday"
    "start_time" = "23:00"
    "duration"   = "3h"
  }]
}

variable "k8s_node_groups" {
  type        = any
  description = "Список объектов Node groups c характеристиками каждой. Описание доступно в [variables.tf модуля terraform-yc-kubernetes](https://github.com/terraform-yc-modules/terraform-yc-kubernetes/blob/master/variables.tf), переменная `node_groups`"
  default = {
    "yc-k8s-ng-01" = {
      description = "Kubernetes nodes group 01"
      fixed_scale = {
        size = 2
      }
      labels = {
        "type"       = "infra"
        "created_by" = "gitlab_ci"
      }
      node_labels = {
        role = "worker-01"
      }
      nat = true # Обходное решение, без этой настройки у worker-ов нет выхода в интернет
    }
  }
}

variable "cert_manager" {
  type = object({
    name       = optional(string, "cert-manager")
    repository = optional(string, "oci://quay.io/jetstack/charts")
    chart      = optional(string, "cert-manager")
    version    = optional(string, "v1.19.1")
    namespace  = optional(string, "cert-manager")
  })
  description = "Параметры установки чарта cert-manager"
  default     = {}
}

variable "cert_manager_values_set" {
  type = list(object({
    name  = string
    value = string
    type  = optional(string)
  }))
  description = "Values чарта cert-manager"
  default = [
    {
      name  = "crds.enabled"
      value = "true"
    },
    {
      name  = "ingressShim.defaultIssuerName"
      value = "letsencrypt"
    },
    {
      name  = "ingressShim.defaultIssuerKind"
      value = "ClusterIssuer"
    }
  ]
}

variable "ingress_nginx" {
  type = object({
    name       = optional(string, "ingress-nginx")
    repository = optional(string, "https://kubernetes.github.io/ingress-nginx")
    chart      = optional(string, "ingress-nginx")
    version    = optional(string, "4.14.0")
    namespace  = optional(string, "ingress-nginx")
  })
  description = "Параметры установки чарта ingress-nginx"
  default     = {}
}

variable "ingress_nginx_values_set" {
  type = list(object({
    name  = string
    value = string
    type  = optional(string)
  }))
  description = "Values чарта ingress-nginx"
  default     = null
}

variable "nginx_le_issuers_set" {
  type = list(object({
    name  = string
    value = string
    type  = optional(string)
  }))
  description = "Values чарта nginx-le-cluster-issuers"
  default     = null
}

variable "postgres" {
  type = object({
    name                = optional(string, "postgres")
    environment         = optional(string, "PRODUCTION")
    version             = optional(string, "17")
    resource_preset_id  = optional(string, "s3-c4-m16")
    disk_type_id        = optional(string, "network-ssd")
    disk_size_gb        = optional(number, 200)
    deletion_protection = optional(bool, false)
    db_name             = optional(string, "yelbdatabase")
    db_user             = optional(string, "yelb")
    maint = object({
      type = optional(string, "WEEKLY")
      day  = optional(string, "SAT")
      hour = optional(number, 2)
    })
  })
  description = "Параметры развертывания Yandex Managed Service for PostgreSQL"
  default = {
    maint = {}
  }
}

variable "postgres_user_pass" {
  type        = string
  description = "Пароль пользователя базы данных"
  sensitive   = true
}
