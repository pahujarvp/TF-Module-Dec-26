resource "azurerm_resource_group" "mRG" {
    for_each = var.child_resource_group
  name     = each.value.name
  location = each.value.location
}