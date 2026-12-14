data "azurerm_virtual_network" "mVNET" {
  for_each            = var.child_subnet
  name                = each.value.vnet_name
  resource_group_name = each.value.rg_name
}

resource "azurerm_subnet" "mSUBNET" {
  for_each             = var.child_subnet
  name                 = each.value.name
  resource_group_name  = data.azurerm_virtual_network.mVNET[each.key].resource_group_name
  virtual_network_name = data.azurerm_virtual_network.mVNET[each.key].name
  address_prefixes     = each.value.address_prefixes
}
