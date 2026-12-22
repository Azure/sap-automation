# Copyright (c) Microsoft Corporation.
# Licensed under the MIT License.

#######################################4#######################################8
#                                                                              #
#              Bastion subnet - Check if locally provided                      #
#                                                                              #
#######################################4#######################################8

resource "azurerm_subnet" "bastion" {
  #checkov:skip=CKV2_AZURE_31: NSG not supported on AzureBastionSubnet
  count                                = var.bastion_deployment && !var.infrastructure.virtual_network.management.subnet_bastion.exists ? 1 : 0
  name                                 = "AzureBastionSubnet"
  resource_group_name                  = var.infrastructure.virtual_network.management.exists ? (
                                           data.azurerm_virtual_network.vnet_mgmt[0].resource_group_name) : (
                                           azurerm_virtual_network.vnet_mgmt[0].resource_group_name
                                         )
  virtual_network_name                 = var.infrastructure.virtual_network.management.exists ? (
                                           data.azurerm_virtual_network.vnet_mgmt[0].name) : (
                                           azurerm_virtual_network.vnet_mgmt[0].name
                                         )
  address_prefixes                     = [var.infrastructure.virtual_network.management.subnet_bastion.prefix]

  private_endpoint_network_policies    = var.use_private_endpoint ? "Enabled" : "Disabled"

  default_outbound_access_enabled      = var.options.default_outbound_access_enabled

  dynamic "service_endpoint" {
                                         for_each = local.service_endpoints
                                           content {
                                             service            = service_endpoint.value
                                           }
  }

                                  }

data "azurerm_subnet" "bastion" {
  count                                = var.bastion_deployment && var.infrastructure.virtual_network.management.subnet_bastion.exists ? 1 : 0
  name                                 = split("/", try(var.infrastructure.virtual_network.management.subnet_bastion.id, ""))[10]
  resource_group_name                  = split("/", try(var.infrastructure.virtual_network.management.subnet_bastion.id, ""))[4]
  virtual_network_name                 = split("/", try(var.infrastructure.virtual_network.management.subnet_bastion.id, ""))[8]
}

# Create a public IP address for the Azure Bastion
resource "azurerm_public_ip" "bastion" {
  count                                = var.bastion_deployment ? 1 : 0
  name                                 = format("%s%s%s%s",
                                           var.naming.resource_prefixes.bastion_pip,
                                           local.prefix,
                                           var.naming.separator,
                                           var.naming.resource_suffixes.bastion_pip
                                         )
  allocation_method                    = "Static"
  sku                                  = "Standard"
  location                             = var.infrastructure.virtual_network.management.exists ? (
                                           data.azurerm_virtual_network.vnet_mgmt[0].location) : (
                                           azurerm_virtual_network.vnet_mgmt[0].location
                                         )
  resource_group_name                  = var.infrastructure.virtual_network.management.exists ? (
                                           data.azurerm_virtual_network.vnet_mgmt[0].resource_group_name) : (
                                           azurerm_virtual_network.vnet_mgmt[0].resource_group_name
                                         )
  zones                                = lower(var.infrastructure.region) == "eastus2euap" ? [1,2,3,4] : [1,2,3]
  ip_tags                              = var.infrastructure.bastion_public_ip_tags
  lifecycle                            {
                                         create_before_destroy = true
                                       }
  tags                                 = var.infrastructure.tags
}

# Create the Bastion Host
resource "azurerm_bastion_host" "bastion" {
  count                                = var.bastion_deployment ? 1 : 0
  name                                 = format("%s%s%s%s",
                                          var.naming.resource_prefixes.bastion_host,
                                          local.prefix,
                                          var.naming.separator,
                                          var.naming.resource_suffixes.bastion_host
                                         )
  sku                                  = var.bastion_sku
  location                             = var.infrastructure.virtual_network.management.exists ? (
                                           data.azurerm_virtual_network.vnet_mgmt[0].location) : (
                                           azurerm_virtual_network.vnet_mgmt[0].location
                                         )
  resource_group_name                  = var.infrastructure.virtual_network.management.exists ? (
                                           data.azurerm_virtual_network.vnet_mgmt[0].resource_group_name) : (
                                           azurerm_virtual_network.vnet_mgmt[0].resource_group_name
                                         )


  ip_configuration                     {
                                         name                  = "configuration"
                                         subnet_id             = length(var.infrastructure.virtual_network.management.subnet_bastion.id) == 0 ? (
                                                                   azurerm_subnet.bastion[0].id) : (
                                                                   data.azurerm_subnet.bastion[0].id
                                                                 )
                                         public_ip_address_id = azurerm_public_ip.bastion[0].id
                                       }
  lifecycle                            {
                                         ignore_changes = [
                                                            sku,
                                                            file_copy_enabled,
                                                            ip_connect_enabled,
                                                            kerberos_enabled,
                                                            scale_units,
                                                            shareable_link_enabled,
                                                            tunneling_enabled,
                                                            session_recording_enabled
                                                          ]
                                       }
  tags                                 = var.infrastructure.tags
  zones                                = []
}
