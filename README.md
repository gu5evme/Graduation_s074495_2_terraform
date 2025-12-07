<!-- BEGIN_TF_DOCS -->
# terraform

## О проекте

В этом репозитории размещен результат работы над дипломным проектом курса DevOps Upgrade. Дипломная работа состоит из трех репозиториев:

1. **bootstrap**
2. **terraform**
2. **yelb**

Это репозиторий номер 2, тут находится код развертывания инфраструктуры в облаке Yandex Cloud через Gitlab CI

Изначально было выдано приложение Yelb в виде исходных кодов фронтенда и бекенда, а также неработающих Dockerfiles. По заданию нужно было:
- Создать инфраструктуру для развертывания приложения в Yandex Cloud
- Развернуть приложение в Yandex Cloud с помощью CI/CD

В ходе работы над заданием в этом репозитории я сделал:

1. Составил Terraform код развертывания всей необходимой для работы приложения Yelb инфраструктуры
1. Обеспечил возможность создания и удаления инфраструктуры через Gitlab CI

## О репозитории

Репозиторий для развертывания инфраструктуры в облаке Yandex Cloud для приложения Yelb

Развертываемая инфраструктура:
- сеть с подсетями в 3х AZ
- Managed Service for PostgreSQL
- Managed Service for Kubernetes
- В кластер Kubernetes устанавливаются чарты:
  - Ingress NGINX
  - cert-manager
  - Let's Encrypt certificate cluster issuer (самописный чарт, расположен в этом репозитории)

Имена ClusterIssuers:
- letsencrypt-staging
- letsencrypt-prod

При развертывании инфраструктуры используются существующая DNS зона и публичный IP адрес в ней. Они создаются заранее через terraform, код в репозитории **bootstrap**. Это сделано для того чтобы не ждать обновления DNS

> [!TIP]
> DNS зона должна быть заранее делегирована в Yandex Cloud

После применения конфигурации выводятся переменные, с помошью которых можно инициализировать переменные CI в репозитории **yelb**:
- **K8S_API_URL** - kube_external_v4_endpoint
- **K8S_CA_CERT** - kube_ca_certificate
- **YELB_DB_SERVER_ENDPOINT** - postgresql_host_fqdn

Для аутентификации в созданном кластере Kubernetes нужно выполнить команду из переменной **kube_external_cluster_cmd**. После ее выполнения сохранится kubeconfig и вы сможете работать с кластером

> [!TIP]
> У вас должна быть установлена утилита `yc` и инициализировано подключение к облаку. Без этого подключение к кластеру не будет работать

Для возможности развертывания приложения через CI в кластере Kubernetes нужно создать сервисную УЗ

```bash
kubectl create serviceaccount ci-runner
kubectl create clusterrolebinding ci-runner-binding --clusterrole=cluster-admin --serviceaccount=default:ci-runner
kubectl apply -f - <<EOF
apiVersion: v1
kind: Secret
metadata:
  name: ci-runner-token
  annotations:
    kubernetes.io/service-account.name: ci-runner
type: kubernetes.io/service-account-token
EOF
kubectl get secret ci-runner-token -o jsonpath='{.data.token}' | base64 --decode
```

Полученный токен нужно сохранить в CI переменную **K8S_CI_TOKEN** типа "Masked and hidden" в репозитории **yelb**

Используются модули:

- [terraform-yc-kubernetes](https://github.com/terraform-yc-modules/terraform-yc-kubernetes)

## Переменные для CI

Чтобы применять конфигурацию из этого репозитория через Gitlab CI, нужно инициализровать переменные

### AWS_ACCESS_KEY_ID

Ключ для подключения к s3. Вы дожны были получить его когда применяли конфигурацию из репозитория **bootstrap**

Не забудте актуализировать реквизиты подключения и пути в `terraform/providers.tf`

### AWS_SECRET_ACCESS_KEY

Секретный ключ для подключения к s3. Вы дожны были получить его когда применяли конфигурацию из репозитория **bootstrap**

Не забудте актуализировать реквизиты подключения и пути в `terraform/providers.tf`

### YC_OAUTH_TOKEN

Процесс получения описан в документации [OAuth-токен](https://yandex.cloud/ru/docs/iam/concepts/authorization/oauth-token)

### YC_SERVICE_ACCOINT_ID

ID сервисного аккаунта в облаке. Вы дожны были получить его когда применяли конфигурацию из репозитория **bootstrap**

### YC_CLOUD_ID

ID вашего облака. Вы дожны были получить его когда применяли конфигурацию из репозитория **bootstrap**

### YC_FOLDER_ID

ID каталога в вашем облаке. Вы дожны были получить его когда применяли конфигурацию из репозитория **bootstrap**

### TF_VAR_postgres_user_pass

Пароль пользователя в Managed Service for PostgreSQL

## Docker образ для Terraform CI

Для развертывания инфраструктуры в Yandex Cloud с помощью Terraform потребуется специальный образ. В нем должны быть:

- Terraform
- yc - CLI утилита для работы с облаком
- git - для скачивания Terraform модулей Yandex Cloud

Как собирать этот образ описано в репозитории **bootstrap**. Готовый образ находится там же в container registry

## Required Inputs

The following input variables are required:

### <a name="input_cidr_blocks"></a> [cidr\_blocks](#input\_cidr\_blocks)

Description: Список подсетей для создания в каждой зоне доступности. Должен быть равен количеству зон

Пример:
```
cidr_blocks = [
  ["10.1.0.0/24"],
  ["10.2.0.0/24"],
  ["10.3.0.0/24"]
]
```

Type: `list(list(string))`

### <a name="input_dns_zone_id"></a> [dns\_zone\_id](#input\_dns\_zone\_id)

Description: ID существующей публичной DNS зоны. Зона создана заранее чтобы не ждать обновления DNS

Type: `string`

### <a name="input_public_ip_address_id"></a> [public\_ip\_address\_id](#input\_public\_ip\_address\_id)

Description: ID существующего публичного IP адреса. IP выделен заранее чтобы не ждать обновления DNS

Type: `string`

### <a name="input_postgres_user_pass"></a> [postgres\_user\_pass](#input\_postgres\_user\_pass)

Description: Пароль пользователя базы данных

Type: `string`

## Optional Inputs

The following input variables are optional (have default values):

### <a name="input_environment"></a> [environment](#input\_environment)

Description: Название окружения. Примеры: prod, test, dev и т.д. Переменная пока не используется

Type: `string`

Default: `"prod"`

### <a name="input_labels"></a> [labels](#input\_labels)

Description: Теги

Type: `map(string)`

Default:

```json
{
  "created_by": "gitlab_ci",
  "type": "infra"
}
```

### <a name="input_network_name"></a> [network\_name](#input\_network\_name)

Description: Название сети VPC для инфраструктуры приложения yelb

Type: `string`

Default: `"yelb"`

### <a name="input_az"></a> [az](#input\_az)

Description: Зоны доступности

Type: `list(string)`

Default:

```json
[
  "ru-central1-a",
  "ru-central1-b",
  "ru-central1-d"
]
```

### <a name="input_az_single"></a> [az\_single](#input\_az\_single)

Description: Зона доступности для развертывания одиночных эелементов

Type: `string`

Default: `"ru-central1-d"`

### <a name="input_k8s_cluster_name"></a> [k8s\_cluster\_name](#input\_k8s\_cluster\_name)

Description: Название кластера Kubernetes

Type: `string`

Default: `"kube"`

### <a name="input_k8s_cluster_version"></a> [k8s\_cluster\_version](#input\_k8s\_cluster\_version)

Description: Версия кластера Kubernetes

Type: `string`

Default: `"1.32"`

### <a name="input_k8s_release_channel"></a> [k8s\_release\_channel](#input\_k8s\_release\_channel)

Description: Канал получения обновлений Managed Service for Kubernetes:
- **RAPID** — содержит последние версии Kubernetes. Частые обновления с новой функциональностью и улучшениями. Нельзя отключить автообновления.
- **REGULAR** — содержит различные версии Kubernetes. Обновления порциями попадают через некоторое время после того, как были предоставлены на канале RAPID. Можно отключить автообновления.
- **STABLE** — содержит стабильные версии Kubernetes. Происходят только обновления, касающиеся исправления ошибок или улучшения безопасности. Можно отключить автообновления.

Type: `string`

Default: `"STABLE"`

### <a name="input_k8s_maint_window"></a> [k8s\_maint\_window](#input\_k8s\_maint\_window)

Description: Параметры окна обслуживания для кластера Kubernetes

Type: `list(map(string))`

Default:

```json
[
  {
    "day": "monday",
    "duration": "3h",
    "start_time": "23:00"
  }
]
```

### <a name="input_k8s_node_groups"></a> [k8s\_node\_groups](#input\_k8s\_node\_groups)

Description: Список объектов Node groups c характеристиками каждой. Описание доступно в [variables.tf модуля terraform-yc-kubernetes](https://github.com/terraform-yc-modules/terraform-yc-kubernetes/blob/master/variables.tf), переменная `node_groups`

Type: `any`

Default:

```json
{
  "yc-k8s-ng-01": {
    "description": "Kubernetes nodes group 01",
    "fixed_scale": {
      "size": 2
    },
    "labels": {
      "created_by": "gitlab_ci",
      "type": "infra"
    },
    "nat": true,
    "node_labels": {
      "role": "worker-01"
    }
  }
}
```

### <a name="input_cert_manager"></a> [cert\_manager](#input\_cert\_manager)

Description: Параметры установки чарта cert-manager

Type:

```hcl
object({
    name       = optional(string, "cert-manager")
    repository = optional(string, "oci://quay.io/jetstack/charts")
    chart      = optional(string, "cert-manager")
    version    = optional(string, "v1.19.1")
    namespace  = optional(string, "cert-manager")
  })
```

Default: `{}`

### <a name="input_cert_manager_values_set"></a> [cert\_manager\_values\_set](#input\_cert\_manager\_values\_set)

Description: Values чарта cert-manager

Type:

```hcl
list(object({
    name  = string
    value = string
    type  = optional(string)
  }))
```

Default:

```json
[
  {
    "name": "crds.enabled",
    "value": "true"
  },
  {
    "name": "ingressShim.defaultIssuerName",
    "value": "letsencrypt"
  },
  {
    "name": "ingressShim.defaultIssuerKind",
    "value": "ClusterIssuer"
  }
]
```

### <a name="input_ingress_nginx"></a> [ingress\_nginx](#input\_ingress\_nginx)

Description: Параметры установки чарта ingress-nginx

Type:

```hcl
object({
    name       = optional(string, "ingress-nginx")
    repository = optional(string, "https://kubernetes.github.io/ingress-nginx")
    chart      = optional(string, "ingress-nginx")
    version    = optional(string, "4.14.0")
    namespace  = optional(string, "ingress-nginx")
  })
```

Default: `{}`

### <a name="input_ingress_nginx_values_set"></a> [ingress\_nginx\_values\_set](#input\_ingress\_nginx\_values\_set)

Description: Values чарта ingress-nginx

Type:

```hcl
list(object({
    name  = string
    value = string
    type  = optional(string)
  }))
```

Default: `null`

### <a name="input_nginx_le_issuers_set"></a> [nginx\_le\_issuers\_set](#input\_nginx\_le\_issuers\_set)

Description: Values чарта nginx-le-cluster-issuers

Type:

```hcl
list(object({
    name  = string
    value = string
    type  = optional(string)
  }))
```

Default: `null`

### <a name="input_postgres"></a> [postgres](#input\_postgres)

Description: Параметры развертывания Yandex Managed Service for PostgreSQL

Type:

```hcl
object({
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
```

Default:

```json
{
  "maint": {}
}
```

## Outputs

The following outputs are exported:

### <a name="output_kube_external_cluster_cmd"></a> [kube\_external\_cluster\_cmd](#output\_kube\_external\_cluster\_cmd)

Description: Команда аутентификации в кластере Kubernetes при развертывании с публичным доступом

### <a name="output_kube_internal_cluster_cmd"></a> [kube\_internal\_cluster\_cmd](#output\_kube\_internal\_cluster\_cmd)

Description: Команда аутентификации в кластере Kubernetes при развертывании без публичного доступа

### <a name="output_kube_external_v4_endpoint"></a> [kube\_external\_v4\_endpoint](#output\_kube\_external\_v4\_endpoint)

Description: Адрес кластера Kubernetes при развертывании с публичным доступом

### <a name="output_kube_internal_v4_endpoint"></a> [kube\_internal\_v4\_endpoint](#output\_kube\_internal\_v4\_endpoint)

Description: Адрес кластера Kubernetes при развертывании без публичного доступа

### <a name="output_kube_ca_certificate"></a> [kube\_ca\_certificate](#output\_kube\_ca\_certificate)

Description: Сертификат кластера Kubernetes

### <a name="output_postgresql_host_fqdn"></a> [postgresql\_host\_fqdn](#output\_postgresql\_host\_fqdn)

Description: FQDN имя хоста PostgreSQL

## Полезные ссылки

Yandex cloud:

- [Начало работы с интерфейсом командной строки](https://yandex.cloud/ru/docs/cli/quickstart)
- [Начало работы с Terraform](https://yandex.cloud/ru/docs/terraform/quickstart)
- [Terraform Yandex Cloud modules](https://github.com/terraform-yc-modules)
- [Начало работы с Managed Service for Kubernetes](https://yandex.cloud/ru/docs/managed-kubernetes/quickstart)
- [Как начать работать с Managed Service for PostgreSQL](https://yandex.cloud/ru/docs/managed-postgresql/quickstart)
<!-- END_TF_DOCS -->
