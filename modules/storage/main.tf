# 存储管理模块
# 用于管理Sealos平台上的持久化存储

resource "kubernetes_persistent_volume_claim" "volume" {
  for_each = {
    for vol in var.volumes : vol.name => vol
  }

  metadata {
    name      = each.value.name
    namespace = var.namespace
    labels = {
      managed = "terraform"
    }
  }

  spec {
    access_modes = [each.value.access_mode]
    storage_class_name = each.value.storage_class

    resources {
      requests = {
        storage = each.value.size
      }
    }
  }
}


