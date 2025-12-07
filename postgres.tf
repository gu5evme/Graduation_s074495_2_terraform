resource "yandex_vpc_security_group" "this" {
  name       = "pgsql-sg-${var.postgres.name}"
  network_id = yandex_vpc_network.this.id

  ingress {
    description    = "PostgreSQL"
    port           = 6432
    protocol       = "TCP"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_mdb_postgresql_cluster" "this" {
  name                = var.postgres.name
  environment         = var.postgres.environment
  network_id          = yandex_vpc_network.this.id
  security_group_ids  = [yandex_vpc_security_group.this.id]
  deletion_protection = var.postgres.deletion_protection

  config {
    version = var.postgres.version
    resources {
      resource_preset_id = var.postgres.resource_preset_id
      disk_type_id       = var.postgres.disk_type_id
      disk_size          = var.postgres.disk_size_gb
    }
  }

  maintenance_window {
    type = var.postgres.maint.type
    day  = var.postgres.maint.day
    hour = var.postgres.maint.hour
  }

  host {
    zone      = var.az_single
    name      = "${var.postgres.name}-host-1"
    subnet_id = yandex_vpc_subnet.this[var.az_single].id
  }
}

resource "yandex_mdb_postgresql_database" "this" {
  cluster_id = yandex_mdb_postgresql_cluster.this.id
  name       = var.postgres.db_name
  owner      = yandex_mdb_postgresql_user.this.name
}

resource "yandex_mdb_postgresql_user" "this" {
  cluster_id = yandex_mdb_postgresql_cluster.this.id
  name       = var.postgres.db_user
  password   = var.postgres_user_pass
}
