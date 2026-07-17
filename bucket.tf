# bucket.tf
resource "yandex_storage_bucket" "this" {
  bucket = var.bucket_name
  acl    = "public-read"
  
  anonymous_access_flags {
    read = true
    list = false
  }

  max_size = 5242880 
  default_storage_class = "COLD"
}

resource "yandex_storage_object" "image" {
  bucket       = yandex_storage_bucket.this.bucket
  key          = "image.jpg"
  source       = "${path.module}/image.jpg"        # файл должен существовать
  content_type = "image/jpeg"
  acl          = "public-read"
}
