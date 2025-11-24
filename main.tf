terraform {
  required_version = ">= 1.5"
  backend "azurerm" {
    resource_group_name  = "<storage_account_rg>"
    storage_account_name = "<storage_account_name>"
    container_name       = "<container>"
    key                  = "private-dns.tfstate"
  }
}

provider "azurerm" {
  features {}
}

variable "dns_zone_name" {}
variable "resource_group_name" {}

# ----------------------
# Private DNS Zone
# ----------------------
resource "azurerm_private_dns_zone" "zone" {
  name                = var.dns_zone_name
  resource_group_name = var.resource_group_name
}

# ----------------------
# A Records
# ----------------------
resource "azurerm_private_dns_a_record" "a_records" {
  for_each            = var.a_records
  name                = each.key
  zone_name           = azurerm_private_dns_zone.zone.name
  resource_group_name = var.resource_group_name
  ttl                 = each.value.ttl
  records             = each.value.records
}

# ----------------------
# CNAME Records
# ----------------------
resource "azurerm_private_dns_cname_record" "cname_records" {
  for_each            = var.cname_records
  name                = each.key
  zone_name           = azurerm_private_dns_zone.zone.name
  resource_group_name = var.resource_group_name
  ttl                 = each.value.ttl
  record              = each.value.record
}

# ----------------------
# TXT Records
# ----------------------
resource "azurerm_private_dns_txt_record" "txt_records" {
  for_each            = var.txt_records
  name                = each.key
  zone_name           = azurerm_private_dns_zone.zone.name
  resource_group_name = var.resource_group_name
  ttl                 = each.value.ttl

  dynamic "record" {
    for_each = each.value.records
    content {
      value = record.value
    }
  }
}
