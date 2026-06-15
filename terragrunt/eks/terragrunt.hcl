include "root" {
  path = find_in_parent_folders()
}

dependency "vpc" {
  config_path = "../vpc"
  
  mock_outputs = {
    vpc_id          = "vpc-00000000"
    private_subnets = ["subnet-00000000", "subnet-00000001", "subnet-00000002"]
    public_subnets  = ["subnet-00000003", "subnet-00000004", "subnet-00000005"]
  }
}

terraform {
  source = "tfr://registry.terraform.io/terraform-aws-modules/eks/aws?version=21.0.0"
}

inputs = {
  name               = "test-task-eks-v2"
  kubernetes_version = "1.35"

  vpc_id     = dependency.vpc.outputs.vpc_id
  subnet_ids = dependency.vpc.outputs.private_subnets

  endpoint_public_access  = true
  endpoint_private_access = true

  addons = {
    coredns = { most_recent = true }
    kube-proxy = { most_recent = true }
    vpc-cni = { 
      most_recent    = true
      before_compute = true 
    }
  } # <--- ОСЬ ВОНА, ЗАКРИЛИ БЛОК ADDONS

  eks_managed_node_groups = {
    victory_workers = {
      subnet_ids   = dependency.vpc.outputs.public_subnets
      ami_type     = "AL2023_x86_64_STANDARD"
      
      min_size     = 1
      max_size     = 2
      desired_size = 2
      instance_types = ["t3.small"]

      iam_role_attach_cni_policy = true
    }
  }

  enable_cluster_creator_admin_permissions = true
}