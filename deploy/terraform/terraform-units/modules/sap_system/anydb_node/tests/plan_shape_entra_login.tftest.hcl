# Copyright (c) Microsoft Corporation.
# Licensed under the MIT License.

mock_provider "azurerm" {}
mock_provider "azurerm" {
  alias           = "main"
  override_during = plan

  mock_resource "azurerm_network_interface" {
    defaults = {
      id                   = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/networkInterfaces/nic-test"
      private_ip_address   = "10.0.0.6"
      private_ip_addresses = ["10.0.0.6"]
    }
  }
  mock_resource "azurerm_managed_disk" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Compute/disks/disk-test"
    }
  }
}
mock_provider "azurerm" {
  alias = "deployer"
}
mock_provider "azurerm" {
  alias = "dnsmanagement"
}
mock_provider "azurerm" {
  alias = "privatelinkdnsmanagement"
}
mock_provider "time" {}

override_resource {
  target          = azurerm_linux_virtual_machine.dbserver[0]
  override_during = plan
  values          = { id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Compute/virtualMachines/linux-db0" }
}
override_resource {
  target          = azurerm_linux_virtual_machine.dbserver[1]
  override_during = plan
  values          = { id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Compute/virtualMachines/linux-db1" }
}
override_resource {
  target          = azurerm_linux_virtual_machine.dbserver[2]
  override_during = plan
  values          = { id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Compute/virtualMachines/linux-db2" }
}
override_resource {
  target          = azurerm_linux_virtual_machine.observer[0]
  override_during = plan
  values          = { id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Compute/virtualMachines/linux-observer0" }
}
override_resource {
  target          = azurerm_linux_virtual_machine.observer[1]
  override_during = plan
  values          = { id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Compute/virtualMachines/linux-observer1" }
}
override_resource {
  target          = azurerm_windows_virtual_machine.dbserver[0]
  override_during = plan
  values          = { id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Compute/virtualMachines/windows-db0" }
}
override_resource {
  target          = azurerm_windows_virtual_machine.dbserver[1]
  override_during = plan
  values          = { id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Compute/virtualMachines/windows-db1" }
}
override_resource {
  target          = azurerm_windows_virtual_machine.dbserver[2]
  override_during = plan
  values          = { id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Compute/virtualMachines/windows-db2" }
}
override_resource {
  target          = azurerm_windows_virtual_machine.observer[0]
  override_during = plan
  values          = { id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Compute/virtualMachines/windows-observer0" }
}
override_resource {
  target          = azurerm_windows_virtual_machine.observer[1]
  override_during = plan
  values          = { id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Compute/virtualMachines/windows-observer1" }
}

variables {
  admin_subnet                              = { id = "" }
  anchor_vm                                 = []
  cloudinit_growpart_config                  = ""
  custom_disk_sizes_filename                = ""
  database_server_count                     = 3
  database_vm_admin_nic_ips                  = []
  database_vm_db_nic_ips                     = []
  database_vm_db_nic_secondary_ips           = []
  db_asg_id                                 = ""
  db_subnet = {
    id               = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/virtualNetworks/vnet-test/subnets/db"
    address_prefixes = ["10.0.0.0/24"]
  }
  database = {
    platform                   = "ORACLE"
    sid                        = "ORA"
    db_sizing_key               = "512"
    high_availability          = true
    database_vm_sku            = "Standard_D4s_v3"
    database_cluster_type      = "SBD"
    database_cluster_disk_type = "Premium_ZRS"
    database_cluster_disk_size = 128
    database_cluster_disk_lun   = 50
    fence_kdump_disk_size       = 0
    use_DHCP                   = true
    use_avset                  = false
    use_ppg                    = false
    zones                      = ["1", "2"]
    user_assigned_identity_id   = ""
    authentication             = { type = "password" }
    os = {
      os_type         = "linux"
      type            = "marketplace"
      source_image_id = ""
      publisher       = "Oracle"
      offer           = "Oracle-Linux"
      sku             = "ol8_6-gen2"
      version         = "latest"
    }
  }
  deploy_application_security_groups        = false
  deployment                                = "existing"
  fencing_role_name                         = ""
  infrastructure = {
    region                             = "westeurope"
    patch_mode                         = "ImageDefault"
    patch_assessment_mode              = "ImageDefault"
    disk_controller_type_database_tier = "SCSI"
    encryption_at_host_enabled         = false
    deploy_monitoring_extension        = false
    deploy_defender_extension          = false
  }
  landscape_tfstate                         = {}
  license_type                              = ""
  naming = {
    prefix               = { SDU = "test" }
    separator            = "-"
    storageaccount_names = { SDU = {} }
    resource_prefixes = {
      vm                    = ""
      nic                   = ""
      db_nic                = ""
      osdisk                = ""
      disk                  = ""
      db_alb                = ""
      db_alb_feip           = ""
      db_clst_feip          = ""
      database_cluster_disk = ""
    }
    resource_suffixes = {
      vm                    = ""
      nic                   = "-nic"
      db_nic                = "-dbnic"
      osdisk                = "-osdisk"
      db_alb                = "-lb"
      db_alb_feip           = "-feip"
      db_clst_feip          = "-cluster"
      database_cluster_disk = "-shared"
    }
    virtualmachine_names = {
      ANYDB_VMNAME          = ["db0", "db1", "db2"]
      ANYDB_COMPUTERNAME     = ["db0", "db1", "db2"]
      OBSERVER_VMNAME       = ["observer0", "observer1"]
      OBSERVER_COMPUTERNAME = ["observer0", "observer1"]
    }
  }
  observer_vm_tags                          = {}
  options                                   = { use_entra_login = true, resource_offset = 0, legacy_nic_order = false }
  order_deployment                          = []
  ppg                                       = []
  resource_group                            = [{ name = "rg-test", location = "westeurope" }]
  sap_sid                                   = "TST"
  sdu_public_key                            = ""
  sid_keyvault_user_id                       = ""
  sid_password                              = "Mock-only-Password123!"
  sid_username                              = "sapadmin"
  storage_bootdiag_endpoint                  = null
  terraform_template_version                = "3.0"
  use_admin_nic_suffix_for_observer          = false
  use_admin_nic_for_asg                       = false
  use_loadbalancers_for_standalone_deployments = false
  use_msi_for_clusters                       = false
  use_observer                              = true
  observer_vm_size                          = "Standard_D4s_v3"
  observer_vm_zones                          = []
  dns_settings                              = { register_virtual_network_to_dns = false }
  use_scalesets_for_deployment               = false
  scale_set_id                              = ""
  tags                                      = {}
}

run "linux_entra_extensions_match_vm_counts" {
  command = plan

  assert {
    condition     = length(azurerm_linux_virtual_machine.dbserver) == 3 && length(azurerm_virtual_machine_extension.aad_login_db_lnx) == 3 && length(azurerm_virtual_machine_extension.aad_login_db_win) == 0 && length(azurerm_windows_virtual_machine.dbserver) == 0
    error_message = "Linux database deployment must create one Linux Entra extension per database VM and no Windows VMs or Entra extensions."
  }
  assert {
    condition     = length(azurerm_linux_virtual_machine.observer) == 2 && length(azurerm_virtual_machine_extension.aad_login_observer_lnx) == 2 && length(azurerm_virtual_machine_extension.aad_login_observer_win) == 0 && length(azurerm_windows_virtual_machine.observer) == 0
    error_message = "Linux observers must use the zone count (two), not the database server count (three), with no Windows VMs or Entra extensions."
  }
  assert {
    condition     = alltrue([for i, extension in azurerm_virtual_machine_extension.aad_login_db_lnx : extension.virtual_machine_id == azurerm_linux_virtual_machine.dbserver[i].id]) && alltrue([for i, extension in azurerm_virtual_machine_extension.aad_login_observer_lnx : extension.virtual_machine_id == azurerm_linux_virtual_machine.observer[i].id])
    error_message = "Linux Entra extensions must target their corresponding database or observer VM."
  }
}

// Oracle enables observers; override its OS to exercise the Windows branch without provisioning.
run "windows_entra_extensions_match_vm_counts" {
  command = plan

  variables {
    database = merge(var.database, {
      os = merge(var.database.os, {
        os_type   = "windows"
        publisher = "MicrosoftWindowsServer"
        offer     = "WindowsServer"
        sku       = "2022-datacenter"
      })
    })
  }

  assert {
    condition     = length(azurerm_windows_virtual_machine.dbserver) == 3 && length(azurerm_virtual_machine_extension.aad_login_db_win) == 3 && length(azurerm_virtual_machine_extension.aad_login_db_lnx) == 0 && length(azurerm_linux_virtual_machine.dbserver) == 0
    error_message = "Windows database deployment must create one Windows Entra extension per database VM and no Linux VMs or Entra extensions."
  }
  assert {
    condition     = length(azurerm_windows_virtual_machine.observer) == 2 && length(azurerm_virtual_machine_extension.aad_login_observer_win) == 2 && length(azurerm_virtual_machine_extension.aad_login_observer_lnx) == 0 && length(azurerm_linux_virtual_machine.observer) == 0
    error_message = "Windows observers must use the zone count (two), not the database server count (three), with no Linux VMs or Entra extensions."
  }
  assert {
    condition     = alltrue([for i, extension in azurerm_virtual_machine_extension.aad_login_db_win : extension.virtual_machine_id == azurerm_windows_virtual_machine.dbserver[i].id]) && alltrue([for i, extension in azurerm_virtual_machine_extension.aad_login_observer_win : extension.virtual_machine_id == azurerm_windows_virtual_machine.observer[i].id])
    error_message = "Windows Entra extensions must target their corresponding database or observer VM."
  }
}

run "linux_entra_disabled_preserves_vms" {
  command = plan

  variables {
    options = merge(var.options, { use_entra_login = false })
  }

  assert {
    condition     = length(azurerm_linux_virtual_machine.dbserver) == 3 && length(azurerm_linux_virtual_machine.observer) == 2
    error_message = "Disabling Entra login must not disable Linux database or observer VMs."
  }
  assert {
    condition     = length(azurerm_virtual_machine_extension.aad_login_db_lnx) == 0 && length(azurerm_virtual_machine_extension.aad_login_db_win) == 0 && length(azurerm_virtual_machine_extension.aad_login_observer_lnx) == 0 && length(azurerm_virtual_machine_extension.aad_login_observer_win) == 0
    error_message = "Disabling Entra login must suppress all database and observer Entra extensions."
  }
}

run "windows_entra_disabled_preserves_vms" {
  command = plan

  variables {
    options  = merge(var.options, { use_entra_login = false })
    database = merge(var.database, {
      os = merge(var.database.os, {
        os_type   = "WINDOWS"
        publisher = "MicrosoftWindowsServer"
        offer     = "WindowsServer"
        sku       = "2022-datacenter"
      })
    })
  }

  assert {
    condition     = length(azurerm_windows_virtual_machine.dbserver) == 3 && length(azurerm_windows_virtual_machine.observer) == 2
    error_message = "Disabling Entra login must not disable Windows database or observer VMs."
  }
  assert {
    condition     = length(azurerm_virtual_machine_extension.aad_login_db_lnx) == 0 && length(azurerm_virtual_machine_extension.aad_login_db_win) == 0 && length(azurerm_virtual_machine_extension.aad_login_observer_lnx) == 0 && length(azurerm_virtual_machine_extension.aad_login_observer_win) == 0
    error_message = "Disabling Entra login must suppress all database and observer Entra extensions."
  }
}

run "linux_observer_disabled_preserves_database_extensions" {
  command = plan

  variables {
    use_observer = false
  }

  assert {
    condition     = length(azurerm_virtual_machine_extension.aad_login_db_lnx) == 3 && length(azurerm_linux_virtual_machine.dbserver) == 3
    error_message = "Disabling the observer must not disable database VMs or their Entra extensions."
  }
  assert {
    condition     = length(azurerm_linux_virtual_machine.observer) == 0 && length(azurerm_windows_virtual_machine.observer) == 0 && length(azurerm_virtual_machine_extension.aad_login_observer_lnx) == 0 && length(azurerm_virtual_machine_extension.aad_login_observer_win) == 0
    error_message = "Disabling the observer must suppress both observer VM types and their Entra extensions even when Entra login is enabled."
  }
}

run "windows_observer_disabled_preserves_database_extensions" {
  command = plan

  variables {
    use_observer = false
    database = merge(var.database, {
      os = merge(var.database.os, {
        os_type   = "WINDOWS"
        publisher = "MicrosoftWindowsServer"
        offer     = "WindowsServer"
        sku       = "2022-datacenter"
      })
    })
  }

  assert {
    condition     = length(azurerm_virtual_machine_extension.aad_login_db_win) == 3 && length(azurerm_windows_virtual_machine.dbserver) == 3
    error_message = "Disabling the observer must not disable database VMs or their Entra extensions."
  }
  assert {
    condition     = length(azurerm_linux_virtual_machine.observer) == 0 && length(azurerm_windows_virtual_machine.observer) == 0 && length(azurerm_virtual_machine_extension.aad_login_observer_lnx) == 0 && length(azurerm_virtual_machine_extension.aad_login_observer_win) == 0
    error_message = "Disabling the observer must suppress both observer VM types and their Entra extensions even when Entra login is enabled."
  }
}

run "linux_database_deployment_disabled" {
  command = plan

  variables {
    database = merge(var.database, { platform = "NONE" })
  }

  assert {
    condition     = length(azurerm_linux_virtual_machine.dbserver) == 0 && length(azurerm_windows_virtual_machine.dbserver) == 0 && length(azurerm_virtual_machine_extension.aad_login_db_lnx) == 0 && length(azurerm_virtual_machine_extension.aad_login_db_win) == 0
    error_message = "A platform outside AnyDB must suppress database VMs and both Entra extension types even with a nonzero server count and Entra login enabled."
  }
  assert {
    condition     = length(azurerm_linux_virtual_machine.observer) == 0 && length(azurerm_windows_virtual_machine.observer) == 0 && length(azurerm_virtual_machine_extension.aad_login_observer_lnx) == 0 && length(azurerm_virtual_machine_extension.aad_login_observer_win) == 0
    error_message = "A non-Oracle platform must suppress observer VMs and both Entra extension types even when use_observer is true."
  }
}

run "windows_database_deployment_disabled" {
  command = plan

  variables {
    database = merge(var.database, {
      platform = "NONE"
      os       = merge(var.database.os, { os_type = "WINDOWS" })
    })
  }

  assert {
    condition     = length(azurerm_linux_virtual_machine.dbserver) == 0 && length(azurerm_windows_virtual_machine.dbserver) == 0 && length(azurerm_virtual_machine_extension.aad_login_db_lnx) == 0 && length(azurerm_virtual_machine_extension.aad_login_db_win) == 0
    error_message = "A disabled Windows AnyDB deployment must not create database VMs or Entra extensions."
  }
  assert {
    condition     = length(azurerm_linux_virtual_machine.observer) == 0 && length(azurerm_windows_virtual_machine.observer) == 0 && length(azurerm_virtual_machine_extension.aad_login_observer_lnx) == 0 && length(azurerm_virtual_machine_extension.aad_login_observer_win) == 0
    error_message = "A non-Oracle platform must not create Windows observer VMs or Entra extensions."
  }
}
