provider "google" {
  project = "opsstation-474608"
  region  = "asia-northeast1"
  zone    = "asia-northeast1-a"
}

#####==============================================================================
##### vpc module call.
#####==============================================================================
module "vpc" {
  source                                    = "opsstation/vpc/gcp"
  version                                   = "1.0.1"
  name                                      = "vpc"
  environment                               = "OpsStation"
  label_order                               = ["name", "environment"]
  mtu                                       = 1460
  routing_mode                              = "REGIONAL"
  network_enabled                           = true
  network_firewall_policy_enforcement_order = "AFTER_CLASSIC_FIREWALL"
  delete_default_routes_on_create           = false
}
#####==============================================================================
##### subnet module call.
#####==============================================================================
module "subnet" {
  source        = "opsstation/subnet/gcp"
  version       = "1.0.1"
  name          = ["dev"]
  environment   = "test"
  region        = "asia-northeast1"
  network       = module.vpc.vpc_id
  ip_cidr_range = ["10.10.1.0/24"]
  log_config = {
    enable               = true
    aggregation_interval = "INTERVAL_5_MIN"
    flow_sampling        = 0.5
    metadata             = "INCLUDE_ALL_METADATA"
    metadata_fields      = []
    filter_expr          = null
  }
}

#####==============================================================================
##### firewall module call.
#####==============================================================================
module "firewall" {
  source      = "opsstation/firewall/gcp"
  version     = "1.0.1"
  name        = "firewall"
  environment = "OpsStation"
  network     = module.vpc.vpc_id
  ingress_rules = [
    {
      name          = "allow-tcp-http-ingress"
      description   = "Allow TCP, HTTP ingress traffic"
      disabled      = false
      direction     = "INGRESS"
      priority      = 1000
      source_ranges = ["0.0.0.0/0"]
      allow = [
        {
          protocol = "tcp"
          ports    = ["22", "80"]
        }
      ]
    }
  ]
}


#####==============================================================================
##### instance_template module call.
#####==============================================================================
module "simple_template" {
  source               = "opsstation/template-instance/gcp"
  version              = "1.0.1"
  name                 = "dev"
  environment          = "test"
  stack_type           = "IPV4_ONLY"
  region               = "asia-northeast1"
  source_image         = "ubuntu-2204-jammy-v20230908"
  source_image_family  = "ubuntu-2204-lts"
  source_image_project = "ubuntu-os-cloud"
  disk_size_gb         = "20"
  subnetwork           = module.subnet.subnet_self_link_public
  instance_template    = true
  service_account      = null
  enable_public_ip     = true

  metadata = {
    ssh-keys = <<EOF
          ubuntu:ssh-rsa AAAAB3Nza8ARNHyoB3Ck7f/ suresh@suresh
        EOF
  }
}

#####==============================================================================
##### instance_group module call.
#####==============================================================================
module "mig" {
  source                       = "../../../"
  hostname                     = "test"
  environment                  = "instance-group"
  max_replicas                 = 2
  region                       = var.region
  target_pools                 = var.target_pools
  distribution_policy_zones    = var.distribution_policy_zones
  update_policy                = var.update_policy
  named_ports                  = var.named_ports
  health_check                 = var.health_check
  autoscaling_enabled          = var.autoscaling_enabled
  autoscaling_cpu              = var.autoscaling_cpu
  autoscaling_metric           = var.autoscaling_metric
  autoscaling_lb               = var.autoscaling_lb
  autoscaling_scale_in_control = var.autoscaling_scale_in_control
  instance_template            = module.simple_template.self_link_unique
}