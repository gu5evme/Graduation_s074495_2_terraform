module "kube" {
  source = "github.com/terraform-yc-modules/terraform-yc-kubernetes.git?ref=1.1.3"

  cluster_name               = var.k8s_cluster_name
  cluster_version            = var.k8s_cluster_version
  network_id                 = yandex_vpc_network.this.id
  master_maintenance_windows = var.k8s_maint_window
  master_labels              = var.labels

  master_locations = [
    for az in var.az : {
      zone      = az
      subnet_id = yandex_vpc_subnet.this[az].id
    }
  ]

  node_groups = var.k8s_node_groups
}
