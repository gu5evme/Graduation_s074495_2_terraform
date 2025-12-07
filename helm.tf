resource "helm_release" "ingress_nginx" {
  name       = var.ingress_nginx.name
  repository = var.ingress_nginx.repository
  chart      = var.ingress_nginx.chart
  version    = var.ingress_nginx.version
  namespace  = var.ingress_nginx.namespace

  set = concat(
    var.ingress_nginx_values_set,
    [
      {
        name  = "controller.service.loadBalancerIP"
        value = data.yandex_vpc_address.this.external_ipv4_address[0].address
      }
    ]
  )

  create_namespace = true

  depends_on = [
    module.kube
  ]
}

resource "helm_release" "cert_manager" {
  name             = var.cert_manager.name
  repository       = var.cert_manager.repository
  chart            = var.cert_manager.chart
  version          = var.cert_manager.version
  namespace        = var.cert_manager.namespace
  set              = var.cert_manager_values_set
  create_namespace = true

  depends_on = [
    module.kube
  ]
}

resource "helm_release" "nginx_le_issuers" {
  name      = "nginx-le-cluster-issuers"
  chart     = "./charts/nginx-le-cluster-issuers"
  namespace = var.cert_manager.namespace
  set       = var.nginx_le_issuers_set
  create_namespace = true

  depends_on = [
    module.kube,
    helm_release.cert_manager
  ]
}
