module "resource_group" {
  source               = "../../moduels/azurerm_resource_group"
  child_resource_group = var.parent_resource_group
}

module "virtual_network" {
  depends_on            = [module.resource_group]
  source                = "../../moduels/azurerm_virtual_network"
  child_virtual_network = var.parent_virtual_network
}

module "subnet" {
  depends_on   = [module.virtual_network]
  source       = "../../moduels/azurerm_subnet"
  child_subnet = var.parent_subnet
}

module "linux_vm" {
  depends_on     = [module.subnet]
  source         = "../../moduels/linux_virtual_machine"
  child_linux_vm = var.parent_linux_vm
}
