
# #VM subnet
# resource "azurerm_subnet" "vm_subnet" {
#   name                 = var.subnet_name 
#   resource_group_name  = var.resource_group_name
#   virtual_network_name = azurerm_virtual_network.vnet.name
#   address_prefixes     = var.linux_vm_subnet_address_prefix  #["10.0.0.0/24"]
#   default_outbound_access_enabled = false
#   depends_on = [ azurerm_virtual_network.vnet ]
# }


# Create Network Security Group and rule
resource "azurerm_network_security_group" "linux-vm-nsg" {
  name                = var.nsg_name
  location            = var.location
  resource_group_name = var.resource_group_name

  security_rule {
    name                       = "SSH"
    priority                   = 1001
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "*"
  }

    security_rule {
    name                       = "RDP"
    priority                   = 1002
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3389"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "*"
  }
  depends_on = [ azurerm_resource_group.rg ]
}


# Public IP address for NAT gateway
resource "azurerm_public_ip" "ng_public_ip" {
  name                = "public-ip-nat"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  depends_on = [ azapi_resource.vm_subnet ]
}

# NAT Gateway
resource "azurerm_nat_gateway" "linux_vm_ng" {
  name                = "linux-nat-gateway"
  location            = var.location
  resource_group_name = var.resource_group_name
  depends_on = [ azurerm_public_ip.ng_public_ip ]
}

# Associate NAT Gateway with Public IP
resource "azurerm_nat_gateway_public_ip_association" "nat_pip_association" {
  nat_gateway_id       = azurerm_nat_gateway.linux_vm_ng.id
  public_ip_address_id = azurerm_public_ip.ng_public_ip.id
}

# Associate NAT Gateway with Subnet
resource "azurerm_subnet_nat_gateway_association" "subnet_nat_association" {
  subnet_id      = azapi_resource.vm_subnet.id
  nat_gateway_id = azurerm_nat_gateway.linux_vm_ng.id
}

# Create Virtual Network
resource "azurerm_virtual_network" "vnet" {
  depends_on = [ azurerm_resource_group.rg ]
  name                = var.vnet_name 
  address_space       = var.vnet_address_space
  location            = var.location
  resource_group_name = var.resource_group_name
}

resource "azapi_resource" "vm_subnet" {
  type      = "Microsoft.Network/virtualNetworks/subnets@2024-10-01"
  name      = var.subnet_name
  parent_id = azurerm_virtual_network.vnet.id

  body = {
    properties = {
      addressPrefix = var.linux_vm_subnet_address_prefix[0]
      # Private Endpoint subnets must keep network policies disabled
      # (this is the Azure API property)
      networkSecurityGroup = {
        id = azurerm_network_security_group.linux-vm-nsg.id
      }
    }
  }
  depends_on = [azurerm_network_security_group.linux-vm-nsg]
}
