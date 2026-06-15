include "root" {
  path = find_in_parent_folders()
}

dependency "vpc" {
  config_path = "../vpc"
  
  mock_outputs = {
    vpc_id          = "vpc-00000000"
    private_subnets = ["subnet-00000000", "subnet-00000001", "subnet-00000002"]
  }
}

terraform {
  source = "tfr://registry.terraform.io/terraform-aws-modules/efs/aws?version=1.6.0"
}

inputs = {
  name = "test-task-efs"

  # Створюємо точки монтування у наших приватних підмережах
  mount_targets = {
    "az1" = { subnet_id = dependency.vpc.outputs.private_subnets[0] }
    "az2" = { subnet_id = dependency.vpc.outputs.private_subnets[1] }
    "az3" = { subnet_id = dependency.vpc.outputs.private_subnets[2] }
  }

  # Створюємо Security Group для EFS
  security_group_description = "EFS security group"
  security_group_vpc_id      = dependency.vpc.outputs.vpc_id
  
  security_group_rules = {
    vpc = {
      # Дозволяємо нодам з усього кластера (CIDR нашої VPC) підключатися до EFS по протоколу NFS
      description = "NFS ingress from VPC"
      cidr_blocks = ["10.0.0.0/16"]
    }
  }
}