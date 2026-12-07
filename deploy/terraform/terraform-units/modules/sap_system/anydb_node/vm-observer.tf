# Copyright (c) Microsoft Corporation.
# Licensed under the MIT License.



#######################################4#######################################8
#                                                                              #
#                           Primary Network Interface                          #
#                                                                              #
#######################################4#######################################8
resource "azurerm_network_interface" "observer" {
  provider                             = azurerm.main
  count                                = local.deploy_observer ? local.db_zone_count : 0
  name                                 = format("%s%s%s%s%s",
                                           var.naming.resource_prefixes.nic,
                                           local.prefix,
                                           var.naming.separator,
                                           var.naming.virtualmachine_names.OBSERVER_VMNAME[count.index],
                                           var.use_admin_nic_suffix_for_observer ? local.resource_suffixes.admin_nic : local.resource_suffixes.nic
                                         )
  resource_group_name                  = var.resource_group[0].name
  location                             = var.resource_group[0].location
  accelerated_networking_enabled        = false
  tags                                 = var.tags

  ip_configuration {
                    name      = "IPConfig1"
                    subnet_id = var.db_subnet.id
                    private_ip_address = var.database.use_DHCP ? (
                      null) : (
                      try(local.observer.nic_ips[count.index],
                        cidrhost(
                          var.db_subnet.address_prefixes[0],
                          tonumber(count.index) + local.anydb_ip_offsets.observer_db_vm
                        )
                      )
                    )
                    private_ip_address_allocation = var.database.use_DHCP ? "Dynamic" : "Static"

                  }
}



#######################################4#######################################8
#                                                                              #
#                               Virtual Machine                                #
#                                                                              #
#######################################4#######################################8

resource "azurerm_linux_virtual_machine" "observer" {
  provider                             = azurerm.main
  count                                = local.deploy_observer  && upper(local.anydb_ostype) == "LINUX" ? local.db_zone_count : 0
  depends_on                           = [var.anchor_vm]
  resource_group_name                  = var.resource_group[0].name
  location                             = var.resource_group[0].location

  name                                 = format("%s%s%s%s%s",
                                           var.naming.resource_prefixes.vm,
                                           local.prefix,
                                           var.naming.separator,
                                           var.naming.virtualmachine_names.OBSERVER_VMNAME[count.index],
                                           local.resource_suffixes.vm
                                         )
  computer_name                         = var.naming.virtualmachine_names.OBSERVER_COMPUTERNAME[count.index]

  admin_username                        = var.sid_username
  admin_password                        = local.enable_auth_key ? null : var.sid_password
  disable_password_authentication       = !local.enable_auth_password

  zone                                 = local.zonal_deployment ? coalesce(try(var.observer_vm_zones[count.index], null), local.zones[count.index % max(local.db_zone_count, 1)]) : null

  network_interface_ids                = [
                                           azurerm_network_interface.observer[count.index].id
                                         ]
  size                                 = local.observer_vm_size
  source_image_id                      = local.observer_custom_image ? local.observer_custom_image_id : null

  custom_data                          = var.deployment == "new" ? var.cloudinit_growpart_config : null

  license_type                         = length(var.license_type) > 0 ? var.license_type : null
  # ToDo Add back later

  patch_mode                                             = var.infrastructure.patch_mode
  patch_assessment_mode                                  = var.infrastructure.patch_assessment_mode
  bypass_platform_safety_checks_on_user_schedule_enabled = var.infrastructure.patch_mode != "AutomaticByPlatform" ? false : true

  tags                                 = try(var.observer_vm_tags, merge(local.tags, var.tags))
  # Set the disc controller type, default SCSI
  disk_controller_type                 = var.infrastructure.disk_controller_type_database_tier

  encryption_at_host_enabled           = var.infrastructure.encryption_at_host_enabled

  dynamic "admin_ssh_key" {
                            for_each = range(var.deployment == "new" ? 1 : (local.enable_auth_password ? 0 : 1))
                            content {
                              username   = var.sid_username
                              public_key = var.sdu_public_key
                            }
                          }

  os_disk {
            name = format("%s%s%s%s%s",
              var.naming.resource_prefixes.osdisk,
              local.prefix,
              var.naming.separator,
              var.naming.virtualmachine_names.OBSERVER_VMNAME[count.index],
              local.resource_suffixes.osdisk
            )
            caching                = "ReadWrite"
            storage_account_type   = "Premium_LRS"
            disk_encryption_set_id = try(var.options.disk_encryption_set_id, null)
          }


  dynamic "source_image_reference" {
                                     for_each = range(local.observer_custom_image ? 0 : 1)
                                     content {
                                       publisher = local.observer_os.publisher
                                       offer     = local.observer_os.offer
                                       sku       = local.observer_os.sku
                                       version   = local.observer_os.version
                                     }
                                   }

  dynamic "plan" {
                   for_each = range(var.database.os.type == "marketplace_with_plan" ? 1 : 0)
                   content {
                             name      = local.observer_os.sku
                             publisher = local.observer_os.publisher
                             product   = local.observer_os.offer
                           }
                 }

  boot_diagnostics {
                     storage_account_uri = var.storage_bootdiag_endpoint
                   }

  dynamic "identity" {
                       for_each = range(local.use_system_assigned_identity || length(var.database.user_assigned_identity_id) > 0 ? 1 : 0)
                       content {
                             type = local.use_system_assigned_identity ? (
                                      length(var.database.user_assigned_identity_id) > 0 ? "SystemAssigned, UserAssigned" : "SystemAssigned"
                                  ) : "UserAssigned"
                             identity_ids = length(var.database.user_assigned_identity_id) > 0 ? [var.database.user_assigned_identity_id] : null
                          }
                     }


}

resource "azurerm_virtual_machine_extension" "aad_login_observer_lnx" {
  provider                             = azurerm.main
  count                                = local.deploy_observer && var.options.use_entra_login && upper(local.anydb_ostype) == "LINUX" ? local.db_zone_count : 0
  virtual_machine_id                   = azurerm_linux_virtual_machine.observer[count.index].id
  name                                 = "AADSSHLoginForLinux"
  publisher                            = "Microsoft.Azure.ActiveDirectory"
  type                                 = "AADSSHLoginForLinux"
  type_handler_version                 = "1.0"
}

resource "azurerm_virtual_machine_extension" "aad_login_observer_win" {
  provider                             = azurerm.main
  count                                = local.deploy_observer && var.options.use_entra_login && upper(local.anydb_ostype) == "WINDOWS" ? local.db_zone_count : 0
  virtual_machine_id                   = azurerm_windows_virtual_machine.observer[count.index].id
  name                                 = "AADLoginForWindows"
  publisher                            = "Microsoft.Azure.ActiveDirectory"
  type                                 = "AADLoginForWindows"
  type_handler_version                 = "2.2"
}

# Create the Windows Application VM(s)
resource "azurerm_windows_virtual_machine" "observer" {
  provider                             = azurerm.main
  count                                = local.deploy_observer  && upper(local.anydb_ostype) == "WINDOWS" ? local.db_zone_count : 0
  depends_on                           = [var.anchor_vm]
  resource_group_name                  = var.resource_group[0].name
  location                             = var.resource_group[0].location

  name                                 = format("%s%s%s%s%s",
                                           var.naming.resource_prefixes.vm,
                                           local.prefix,
                                           var.naming.separator,
                                           var.naming.virtualmachine_names.OBSERVER_VMNAME[count.index],
                                           local.resource_suffixes.vm
                                         )
  computer_name                         = var.naming.virtualmachine_names.OBSERVER_COMPUTERNAME[count.index]

  admin_username                        = var.sid_username
  admin_password                        = var.sid_password

  zone                                 = local.zonal_deployment ? local.zones[count.index % max(local.db_zone_count, 1)] : null

  network_interface_ids                = [
                                           azurerm_network_interface.observer[count.index].id
                                         ]
  size                                 = local.observer_vm_size
  source_image_id                      = local.observer_custom_image ? local.observer_custom_image_id : null

  custom_data                          = var.deployment == "new" ? var.cloudinit_growpart_config : null

  license_type                         = length(var.license_type) > 0 ? var.license_type : null
  # ToDo Add back later
# patch_mode                           = var.infrastructure.patch_mode

  tags                                 = merge(local.tags, var.tags)

  encryption_at_host_enabled           = var.infrastructure.encryption_at_host_enabled

  os_disk {
            name = format("%s%s%s%s%s",
              var.naming.resource_prefixes.osdisk,
              local.prefix,
              var.naming.separator,
              var.naming.virtualmachine_names.OBSERVER_VMNAME[count.index],
              local.resource_suffixes.osdisk
            )
            caching                = "ReadWrite"
            storage_account_type   = "Premium_LRS"
            disk_encryption_set_id = try(var.options.disk_encryption_set_id, null)
          }


  dynamic "source_image_reference" {
                                     for_each = range(local.observer_custom_image ? 0 : 1)
                                     content {
                                       publisher = local.observer_os.publisher
                                       offer     = local.observer_os.offer
                                       sku       = local.observer_os.sku
                                       version   = local.observer_os.version
                                     }
                                   }

  boot_diagnostics {
                     storage_account_uri = var.storage_bootdiag_endpoint
                   }

  dynamic "identity" {
                       for_each = range(local.use_system_assigned_identity || length(var.database.user_assigned_identity_id) > 0 ? 1 : 0)
                       content {
                             type = local.use_system_assigned_identity ? (
                                      length(var.database.user_assigned_identity_id) > 0 ? "SystemAssigned, UserAssigned" : "SystemAssigned"
                                  ) : "UserAssigned"
                             identity_ids = length(var.database.user_assigned_identity_id) > 0 ? [var.database.user_assigned_identity_id] : null
                          }
                     }

  lifecycle {
    ignore_changes = [
      source_image_id
    ]
  }
}
