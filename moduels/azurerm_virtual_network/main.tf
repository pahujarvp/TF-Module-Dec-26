resource "azurerm_virtual_network" "mVNET" {
  for_each            = var.child_virtual_network
  name                = each.value.name
  resource_group_name = each.value.rg_name
  location            = each.value.location
  address_space       = each.value.address_space
}
