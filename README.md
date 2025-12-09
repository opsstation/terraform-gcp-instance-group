# 🏗️ Terraform-google-instance-group
# Terraform Google Cloud Template-instance-group Module

[![OpsStation](https://img.shields.io/badge/Made%20by-OpsStation-blue?style=flat-square&logo=terraform)](https://www.opsstation.com)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Terraform](https://img.shields.io/badge/Terraform-1.13%2B-purple.svg?logo=terraform)](#)
[![CI](https://github.com/OpsStation/terraform-gcp-instance-group/actions/workflows/ci.yml/badge.svg)](https://github.com/OpsStation/terraform-gcp-instance-group/actions/workflows/ci.yml)
[![Latest Release](https://img.shields.io/github/release/opsstation/terraform-gcp-instance-group.svg)](https://github.com/opsstation/terraform-gcp-instance-group/releases/latest)

> 🌩️ **A production-grade, reusable GCP instance-group module by [OpsStation](https://www.opsstation.com)**
> Designed for reliability, performance, and security — following GCP networking best practices.
---

## 🏢 About OpsStation

**OpsStation** delivers **Cloud & DevOps excellence** for modern teams:
- 🚀 **Infrastructure Automation** with Terraform, Ansible & Kubernetes
- 💰 **Cost Optimization** via scaling & right-sizing
- 🛡️ **Security & Compliance** baked into CI/CD pipelines
- ⚙️ **Fully Managed Operations** across GCP, Azure, and AWS

> 💡 Need enterprise-grade DevOps automation?
> 👉 Visit [**www.opsstation.com**](https://www.opsstation.com) or email **hello@opsstation.com**

---
🌟 Features

✅ Creates a Regional Managed Instance Group (MIG) using google_compute_region_instance_group_manager

✅ Supports stateful disks, stateful internal IPs, and stateful external IPs

✅ Fully supports named ports, target pools, and custom instance templates

✅ Automatic health checks aggregation (HTTP / HTTPS / TCP) via a local variable

✅ Provides auto-healing policies tied to dynamically created health checks

✅ Supports regional autoscaling with CPU, custom metrics, load balancing, and schedule-based scaling

✅ Adds scale-in controls with fixed or percentage-based replica limits

✅ Includes distribution policies with zone auto-detection for HA deployments

✅ Allows configurable update policies (rolling, proactive, SURGE, replacement types, etc.)

✅ Built-in timeouts, create_before_destroy, and ignore_changes lifecycle safety

✅ Supports **custom labels** using [OpsStation multicloud module](https://registry.terraform.io/modules/opsstation/labels/multicloud/latest)

✅ Production-ready, flexible, and reusable across multiple workloads and regions
---

## ⚙️ Usage Examples

### autoscaler
```hcl
module "vpc" {
  source              = "opsstation/instance-group/gcp"
  version             = "1.0.1"
  region              = var.region
  hostname            = "test"
  environment         = "mig-autoscaler"
  autoscaling_enabled = var.autoscaling_enabled
  min_replicas        = var.min_replicas
  autoscaling_cpu     = var.autoscaling_cpu
  instance_template   = module.simple_template.self_link_unique
}

```
###  Complete 
```hcl
module "instance-group" {
  source                       = "opsstation/instance-group/gcp"
  version                      = "1.0.1"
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

```
###  healthcheck 
```hcl
module "instance-group" {
  source              = "opsstation/instance-group/gcp"
  version             = "1.0.1"
  instance_template   = module.simple_template.self_link_unique
  region              = "asia-northeast1"
  autoscaling_enabled = true
  min_replicas        = 2
  hostname            = "test"
  environment         = "instance-group"

  autoscaling_cpu = [
    {
      target            = 0.4
      predictive_method = null
    },
  ]

  health_check = {
    type                = "https"
    initial_delay_sec   = 120
    check_interval_sec  = 5
    healthy_threshold   = 2
    timeout_sec         = 5
    unhealthy_threshold = 2
    response            = ""
    proxy_header        = "NONE"
    port                = 80
    request             = ""
    request_path        = "/"
    host                = "localhost"
    enable_logging      = false
  }
}

```
###  simple 
```hcl
module "instance-group" {
  source              = "opsstation/instance-group/gcp"
  version             = "1.0.1"
  region              = "asia-northeast1"
  target_size         = 2
  hostname            = "dev"
  environment         = "mig-simple"
  instance_template   = module.simple_template.self_link_unique
  autoscaling_enabled = false

  autoscaling_cpu = [
    {
      target            = 0.7
      predictive_method = null
    },
  ]
}

```
### ☁️ ⚙️ Outputs (GCP MIG Module)

| Name                      | Description                                                                      |
| ------------------------- | -------------------------------------------------------------------------------- |
| `id`                      | The unique ID of the regional Managed Instance Group.                            |
| `fingerprint`             | The fingerprint used for optimistic locking on the MIG.                          |
| `self_link`               | The full self-link URL of the Managed Instance Group.                            |
| `instance_group`          | The URL of the underlying instance group created by the MIG.                     |
| `instance_group_manager`  | The full object of the `google_compute_region_instance_group_manager` resource.  |
| `health_check_self_links` | List of self-links for all health checks attached to the Managed Instance Group. |


---
### ☁️ Tag Normalization Rules (GCP)

| Cloud | Case      | Allowed Characters | Example                            |
|--------|-----------|------------------|------------------------------------|
| **GCP** | TitleCase | Any              | `Name`, `Environment`, `CostCenter` |

---

### 💙 Maintained by [OpsStation](https://www.opsstation.com)
> OpsStation — Simplifying Cloud, Securing Scale.