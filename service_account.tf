# service_account.tf
resource "yandex_iam_service_account" "ig_sa" {
  name = "ig-service-account"
}

resource "yandex_resourcemanager_folder_iam_member" "ig_sa_editor" {
  folder_id = var.folder_id
  role      = "editor"
  member    = "serviceAccount:${yandex_iam_service_account.ig_sa.id}"
}