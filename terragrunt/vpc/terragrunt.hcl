# 1. Підключаємо головний конфіг (щоб не дублювати налаштування провайдера AWS)
include "root" {
  path = find_in_parent_folders()
}

# 2. Вказуємо джерело (офіційний модуль AWS VPC з Terraform Registry)
terraform {
  source = "tfr://registry.terraform.io/terraform-aws-modules/vpc/aws?version=5.1.2"
}

# 3. Передаємо параметри для нашої мережі
inputs = {
  name = "test-task-vpc-v2"
  cidr = "10.0.0.0/16" # Загальний діапазон IP-адрес для всієї VPC

  # Розподіляємо мережу на 3 зони доступності (Availability Zones) для надійності
  azs             = ["eu-central-1a", "eu-central-1b", "eu-central-1c"]
  private_subnets = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  public_subnets  = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]

  # Вмикаємо NAT Gateway, щоб ресурси з приватних мереж могли виходити в інтернет 
  # (наприклад, щоб воркер-ноди могли скачати Docker-образ)
  enable_nat_gateway = true
  # Використовуємо один NAT для всіх зон, щоб зекономити кошти (це ж тестове завдання)
  single_nat_gateway = true
  enable_dns_hostnames = true

  # КРИТИЧНО ВАЖЛИВО ДЛЯ EKS: 
  # Ці теги підказують Kubernetes, де саме йому створювати Load Balancers
  public_subnet_tags = {
    "kubernetes.io/role/elb" = 1
  }

  private_subnet_tags = {
    "kubernetes.io/role/internal-elb" = 1
  }
  map_public_ip_on_launch = true
}