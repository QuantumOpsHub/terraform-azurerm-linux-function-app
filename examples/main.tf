#---------------
# Random String
#---------------
module "random_string" {
  source  = "git::https://github.com/QuantumOpsHub/QuantumOpsHub-terraform-azure-modules.git//randomString?ref=main"
  length  = 4
  lower   = true
  numeric = true
  special = false
  upper   = false
}

#----------------
# Resource Group
#----------------
locals {
  resource_suffix = "hub-dev-cus"
  resource_short  = "func-linux"
}

module "resource_group" {
  source = "git::https://github.com/QuantumOpsHub/QuantumOpsHub-terraform-azure-modules.git//resourceGroup?ref=main"

  name     = "rg-${local.resource_short}-${local.resource_suffix}-${module.random_string.result}"
  location = "centralus"
  tags = {
    source         = "manual"
    safe-to-delete = "yes"
  }
}

#------------------------
# User Assigned Identity
#------------------------
module "user_assigned_identity" {
  source = "git::https://github.com/QuantumOpsHub/QuantumOpsHub-terraform-azure-modules.git//userAssignedIdentity?ref=main"

  name                = "id-${local.resource_short}-${local.resource_suffix}-${module.random_string.result}"
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
  tags                = module.resource_group.tags
}

#-----------------
# Storage Account
#-----------------
module "storage_account" {
  source = "git::https://github.com/QuantumOpsHub/QuantumOpsHub-terraform-azure-modules.git//storageAccount?ref=main"

  name                     = replace("st-${local.resource_short}-${local.resource_suffix}-${module.random_string.result}", "/[[:^alnum:]]/", "")
  resource_group_name      = module.resource_group.name
  location                 = module.resource_group.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  is_hns_enabled           = false
  nfsv3_enabled            = true
  identity = {
    type = "SystemAssigned"
  }
  blob_properties = {
    cors_rule = {
      allowed_headers    = ["*"]
      allowed_methods    = ["GET"]
      allowed_origins    = ["https://*.lightmetrics.co", "https://*.detroitconnect.com", "http://localhost:4300"]
      exposed_headers    = ["x-ms-meta-*"]
      max_age_in_seconds = "200"
    }
    versioning_enabled = true
  }
  queue_properties = {
    cors_rule = {
      allowed_headers    = ["*"]
      allowed_methods    = ["GET", "OPTIONS"]
      allowed_origins    = ["https://myhost.com"]
      exposed_headers    = ["*"]
      max_age_in_seconds = "200"
    }
  }
  share_properties = {
    cors_rule = {
      allowed_headers    = ["*"]
      allowed_methods    = ["GET"]
      allowed_origins    = ["https://myhost.com"]
      exposed_headers    = ["x-ms-meta-*"]
      max_age_in_seconds = "200"
    }
  }
  network_rules = {
    default_action      = "Allow" # @todo set back to Deny
    bypass              = ["AzureServices", "Metrics"]
    ip_rules            = []
    subnet_details      = {}
    private_link_access = {}
  }
  tags = module.resource_group.tags
}

#--------------
# Service Plan
#--------------
module "service_plan" {
  source = "git::https://github.com/QuantumOpsHub/QuantumOpsHub-terraform-azure-modules.git//servicePlan?ref=main"

  name                = "asp-${local.resource_short}-${local.resource_suffix}-${module.random_string.result}"
  location            = module.resource_group.location
  resource_group_name = module.resource_group.name
  os_type             = "Linux"
  sku_name            = "P1v2"
  tags                = module.resource_group.tags
}

#--------------------
# Linux Function App
#--------------------
data "azurerm_client_config" "current" {}

module "node_app" {
  source = "git::https://github.com/QuantumOpsHub/QuantumOpsHub-terraform-azure-modules.git//linuxFunctionApp?ref=main"

  name                = "${local.resource_short}-node-${local.resource_suffix}-${module.random_string.result}"
  resource_group_name = module.resource_group.name
  location            = module.resource_group.location
  service_plan_id     = module.service_plan.id
  site_config = {
    always_on = true
    application_stack = {
      node_version = "18"
    }
    cors                              = {}
    ftps_state                        = "Disabled"
    health_check_path                 = "/remoteEntry.js"
    health_check_eviction_time_in_min = 5
    http2_enabled                     = true
    ip_restriction = {
      all_traffic = {
        action     = "Allow"
        ip_address = "0.0.0.0/0"
      }
    }
    load_balancing_mode = "WeightedRoundRobin"
    minimum_tls_version = "1.2"
    scm_ip_restriction = {
      all_traffic = {
        action     = "Allow"
        ip_address = "0.0.0.0/0"
      }
    }
  }
  app_settings = {
    FUNCTIONS_WORKER_RUNTIME    = "node"
    FUNCTIONS_EXTENSION_VERSION = "~4"
  }
  storage_account_name       = module.storage_account.name
  storage_account_access_key = module.storage_account.primary_access_key
  tags                       = module.resource_group.tags
}

module "java_app" {
  source = "git::https://github.com/QuantumOpsHub/QuantumOpsHub-terraform-azure-modules.git//linuxFunctionApp?ref=main"

  name                = "${local.resource_short}-java-${local.resource_suffix}-${module.random_string.result}"
  resource_group_name = module.resource_group.name
  location            = module.resource_group.location
  service_plan_id     = module.service_plan.id
  site_config = {
    always_on = true
    application_stack = {
      java_version = "17"
    }
    cors                              = {}
    ftps_state                        = "Disabled"
    health_check_path                 = "/remoteEntry.js"
    health_check_eviction_time_in_min = 5
    http2_enabled                     = true
    ip_restriction = {
      all_traffic = {
        action     = "Allow"
        ip_address = "0.0.0.0/0"
      }
    }
    load_balancing_mode = "WeightedRoundRobin"
    minimum_tls_version = "1.2"
    scm_ip_restriction = {
      all_traffic = {
        action     = "Allow"
        ip_address = "0.0.0.0/0"
      }
    }
  }
  app_settings = {
    FUNCTIONS_WORKER_RUNTIME    = "java"
    FUNCTIONS_EXTENSION_VERSION = "~4"
  }
  storage_account_name       = module.storage_account.name
  storage_account_access_key = module.storage_account.primary_access_key
  tags                       = module.resource_group.tags
}