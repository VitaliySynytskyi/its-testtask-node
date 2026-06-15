# terragrunt/ecr/terragrunt.hcl

# Підключаємо базові налаштування провайдера (наш root)
include "root" {
  path = find_in_parent_folders()
}

# Використовуємо офіційний модуль ECR
terraform {
  source = "tfr://registry.terraform.io/terraform-aws-modules/ecr/aws?version=2.2.1"
}

inputs = {
  # Назва репозиторію має збігатися з тією, яку ми вказали в Ansible playbook
  repository_name = "node-app"

  # Дозволяємо перезаписувати теги (дуже зручно під час розробки та тестування)
  repository_image_tag_mutability = "MUTABLE"

  # DevSecOps практика: автоматичне сканування образів на відомі вразливості при кожному пуші
  repository_image_scan_on_push = true

  # Lifecycle Policy: автоматично видаляємо старі образи, залишаючи лише 10 останніх.
  # Це допомагає не роздувати сховище і суттєво економить кошти на AWS.
  repository_lifecycle_policy = jsonencode({
    rules = [
      {
        rulePriority = 1,
        description  = "Keep last 10 images",
        selection = {
          tagStatus     = "any",
          countType     = "imageCountMoreThan",
          countNumber   = 10
        },
        action = {
          type = "expire"
        }
      }
    ]
  })
}