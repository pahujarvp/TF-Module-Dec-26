data "azurerm_resource_group" "mRG" {
  for_each = var.child_linux_vm
  name     = each.value.rg_name
}

data "azurerm_subnet" "mSUBNET" {
  for_each             = var.child_linux_vm
  name                 = each.value.subnet_name
  virtual_network_name = each.value.vnet_name
  resource_group_name  = data.azurerm_resource_group.mRG[each.key].name
}

resource "azurerm_public_ip" "mPIP" {
  for_each            = var.child_linux_vm
  name                = each.value.public_ip_name
  resource_group_name = data.azurerm_resource_group.mRG[each.key].name
  location            = data.azurerm_resource_group.mRG[each.key].location
  allocation_method   = lookup(each.value, "allocation_method", "Static")
  sku                 = lookup(each.value, "pip_sku", "Standard")
}

resource "azurerm_network_security_group" "mNSG" {
  for_each            = var.child_linux_vm
  name                = each.value.nsg_name
  location            = data.azurerm_resource_group.mRG[each.key].location
  resource_group_name = data.azurerm_resource_group.mRG[each.key].name

  dynamic "security_rule" {
    for_each = lookup(each.value, "security_rules", [])
    content {
      name                       = security_rule.value.name
      priority                   = security_rule.value.priority
      direction                  = security_rule.value.direction
      access                     = security_rule.value.access
      protocol                   = security_rule.value.protocol
      source_port_range          = security_rule.value.source_port_range
      destination_port_range     = security_rule.value.destination_port_range
      source_address_prefix      = security_rule.value.source_address_prefix
      destination_address_prefix = security_rule.value.destination_address_prefix
    }
  }
}

resource "azurerm_network_interface" "mNIC" {
  for_each            = var.child_linux_vm
  name                = each.value.nic_name
  location            = data.azurerm_resource_group.mRG[each.key].location
  resource_group_name = data.azurerm_resource_group.mRG[each.key].name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = data.azurerm_subnet.mSUBNET[each.key].id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.mPIP[each.key].id
  }
}

resource "azurerm_network_interface_security_group_association" "mNIC_NSG" {
  for_each                  = var.child_linux_vm
  network_interface_id      = azurerm_network_interface.mNIC[each.key].id
  network_security_group_id = azurerm_network_security_group.mNSG[each.key].id
}

resource "azurerm_linux_virtual_machine" "mVM" {
  for_each                        = var.child_linux_vm
  name                            = each.value.vm_name
  resource_group_name             = data.azurerm_resource_group.mRG[each.key].name
  location                        = data.azurerm_resource_group.mRG[each.key].location
  size                            = each.value.size
  admin_username                  = each.value.admin_username
  admin_password                  = each.value.admin_password
  disable_password_authentication = lookup(each.value, "disable_password_authentication", false)
  network_interface_ids = [
    azurerm_network_interface.mNIC[each.key].id,
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = lookup(each.value, "storage_account_type", "Standard_LRS")
  }

  source_image_reference {
    publisher = each.value.image_publisher
    offer     = each.value.image_offer
    sku       = each.value.image_sku
    version   = lookup(each.value, "image_version", "latest")
  }
}
