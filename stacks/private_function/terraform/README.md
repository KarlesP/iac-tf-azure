# Azure Function App with Private Endpoint Deployment

This project contains a Terraform configuration for deploying an Azure Function App with **FC1 Flex Consumption** plan, Python 3.11 runtime, private HTTP endpoint, and complete network isolation using Private Endpoints. The infrastructure uses /27 subnets and includes cost optimization flags to disable expensive services.

## Project Structure

The project consists of the following files:

- **main.tf**: Contains the main Terraform configuration, including the `terraform` block and the `provider "azurerm"` block.
- **variables.tf**: Defines the input variables used throughout the configuration.
- **outputs.tf**: Specifies the outputs of the Terraform configuration.
- **providers.tf**: Configures the Azure provider.
- **resource-group.tf**: Creates the Azure resource group.
- **storage-account.tf**: Defines three Azure Storage Accounts (function runtime, content, diagnostics).
- **app-service-plan.tf**: Creates the Azure App Service Plan with FC1 (Flex Consumption) SKU for the Function App.
- **function-app.tf**: Defines the Azure Linux Function App resource with Python 3.11 runtime.
- **virtual-network.tf**: Creates the Azure Virtual Network with four /27 subnets (function, private-endpoint, jumpbox, bastion).
- **private-endpoint.tf**: Defines the Private Endpoint for the Function App and VNet integration.
- **private-dns-zone.tf**: Creates the Private DNS Zone for the Function App.
- **storage-private-dns-zones.tf**: Creates Private DNS Zones for storage services (blob, file, queue, table).
- **storage-private-endpoints.tf**: Defines Private Endpoints for all storage accounts.
- **nat-gateway.tf**: Creates NAT Gateway for outbound connectivity (optional - can be disabled).
- **log-analytics.tf**: Creates Log Analytics workspace for monitoring (optional - can be disabled).
- **jumpbox-vm.tf**: Creates Windows 10 jumpbox VM for testing (optional - can be disabled).
- **vm-bastion-nsgs.tf**: Creates Network Security Groups for VM and Bastion subnets.
- **network-security-groups.tf**: Creates NSGs for function and private endpoint subnets.
- **terraform.tfvars**: Contains the variable values used in the Terraform configuration.
- **README.md**: This documentation file.

## Getting Started

To get started with this project, follow these steps:

1. **Clone the Repository**: Clone this repository to your local machine.
2. **Navigate to the Project Directory**: Change into the project directory.
3. **Initialize Terraform**: Run the following command to initialize the Terraform configuration:
   ```
   terraform init
   ```
4. **Review the Configuration**: Optionally, review the configuration files to understand the resources being created.
5. **Apply the Configuration**: Run the following command to apply the Terraform configuration:
   ```
   terraform apply
   ```
   Review the proposed changes and confirm to proceed with the deployment.

## Variables

The following variables can be customized in the `terraform.tfvars` file:

### Core Infrastructure
- `subscription_id`: Your Azure subscription ID.
- `location`: The Azure region where resources will be deployed (default: swedencentral).
- `resource_group_name`: The name of the resource group.
- `function_app_name`: The name of the Function App.
- `service_plan_name`: The name of the App Service Plan.
- `storage_account_name`: The name of the Storage Account.
- `vnet_name`: The name of the Virtual Network.
- `vnet_address_space`: Virtual Network address space (default: 10.0.0.0/24).
- `function_subnet_prefix`: Function subnet prefix (default: 10.0.0.0/27).
- `private_endpoint_subnet_prefix`: Private endpoint subnet prefix (default: 10.0.0.32/27).
- `vm_admin_password`: Admin password for the jumpbox VM (if enabled).

### Function App Configuration
- `function_language`: Programming language (default: python).
- `function_language_version`: Language version (default: 3.11).
- `function_memory_size_mb`: Memory allocation in MB (default: 4096).
- `function_trigger_type`: Primary trigger type (default: HTTP).
- `function_plan_sku`: Service plan SKU (default: FC1 - Flex Consumption).

### Cost Optimization Flags
- `enable_bastion`: Enable Azure Bastion (~$140/month) - default: false.
- `enable_jumpbox_vm`: Enable Windows 10 jumpbox VM (~$70/month) - default: false.
- `enable_nat_gateway`: Enable NAT Gateway (~$35/month) - default: false.
- `enable_log_analytics`: Enable Log Analytics workspace (~$2.30/GB) - default: false.

## Outputs

After the deployment, the following outputs will be available:

- `function_app_name`: The name of the deployed Function App
- `function_app_default_hostname`: Default hostname for the Function App
- `private_endpoint_ip`: Private IP address of the Function App endpoint
- `virtual_network_id`: Resource ID of the Virtual Network
- `function_subnet_id`: Resource ID of the Function subnet
- `private_endpoint_subnet_id`: Resource ID of the Private Endpoint subnet
- `storage_account_names`: Names of the three storage accounts (function, content, diagnostics)
- `nat_gateway_public_ip_prefix`: NAT Gateway IP prefix (if enabled)
- `bastion_public_ip`: Bastion public IP address (if enabled)
- `log_analytics_workspace_id`: Log Analytics workspace ID (if enabled)

## Notes

### Prerequisites
- Ensure that you have the necessary permissions to create resources in your Azure subscription.
- Azure CLI authenticated with appropriate credentials.
- Terraform >= 1.5.0 installed.

### Architecture
- **Public Access**: Disabled - Function App is only accessible via the private endpoint.
- **Network Isolation**: Complete VNet integration with private endpoints for all storage services.
- **Runtime**: Python 3.11 on Linux with 4096MB memory allocation.
- **Hosting Plan**: FC1 (Flex Consumption) - serverless with VNet integration support.

### Cost Optimization
By default, expensive services are **disabled** in `terraform.tfvars`:
- Azure Bastion (~$140/month)
- Jumpbox VM (~$70/month)
- NAT Gateway (~$35/month)
- Log Analytics (~$2.30/GB)

Set these to `true` if you need these services for testing or production requirements.

### Important Considerations
- FC1 (Flex Consumption) is a newer hosting plan with different networking capabilities compared to Elastic Premium (EP1).
- Private endpoint DNS resolution requires proper DNS configuration.
- Subnets must have Network Security Groups attached due to Azure Policy requirements.

## Optimization Features

### Security & Best Practices
- ✅ **Azure Key Vault**: Centralized secrets management for sensitive data
- ✅ **Managed Identity**: System-assigned identity removes need for connection strings
- ✅ **TLS 1.2 Minimum**: Enforced across all services
- ✅ **Private Endpoints**: Complete network isolation for Function App and storage
- ✅ **Network ACLs**: Storage accounts restricted to VNet access only

### Monitoring & Observability
- ✅ **Application Insights**: Lightweight telemetry with configurable retention
- ✅ **Diagnostic Settings**: Function and storage logs sent to diagnostics storage
- ✅ **Health Check Endpoint**: `/api/health` for monitoring and auto-healing
- ✅ **Metric Alerts**: Ready for custom alert configuration

### Cost Optimization
- ✅ **Storage Lifecycle Policies**: Auto-tier old logs to cool/archive storage
- ✅ **Retention Policies**: 7-day blob retention, 30-day log retention
- ✅ **Optional Services**: Bastion, VM, NAT Gateway, Log Analytics can be disabled
- ✅ **Resource Tagging**: Complete tagging strategy for cost tracking

### High Availability
- ✅ **Deployment Slots**: Staging slot for zero-downtime deployments (optional)
- ✅ **Auto-scaling**: FC1 plan supports automatic scaling
- ✅ **Zone Redundancy**: Can be enabled for production workloads

### Infrastructure as Code
- ✅ **Remote State Support**: Backend configuration for team collaboration
- ✅ **Terraform Workspaces**: Multi-environment support (dev/staging/prod)
- ✅ **Resource Lifecycle**: Protection against accidental deletion
- ✅ **Comprehensive Tagging**: Environment, Project, CostCenter, Owner tags

## Quick Start with Optimizations

```bash
# 1. Review and customize terraform.tfvars
# 2. Enable features you need:
#    - enable_key_vault = true
#    - enable_managed_identity = true
#    - enable_application_insights = true
#    - enable_deployment_slots = false (enable for prod)

# 3. Initialize Terraform
terraform init

# 4. Plan deployment
terraform plan -out=tfplan

# 5. Apply configuration
terraform apply tfplan

# 6. (Optional) Configure remote state
# Follow instructions in backend.tf
```

## Advanced Configuration

### Enable Remote State
Uncomment the backend configuration in `backend.tf` and run:
```bash
terraform init -migrate-state
```

### Deploy to Staging Slot
```bash
# Deploy code to staging
# ... your deployment process ...

# Swap staging to production
az functionapp deployment slot swap \
  --resource-group rg-func-private-demo \
  --name func-private-http-demo \
  --slot staging
```

### Access Secrets from Function Code
When managed identity and Key Vault are enabled, reference secrets:
```python
from azure.identity import DefaultAzureCredential
from azure.keyvault.secrets import SecretClient

credential = DefaultAzureCredential()
client = SecretClient(vault_url="https://kv-func-private-http-demo.vault.azure.net/", credential=credential)
secret = client.get_secret("storage-account-primary-key")
```

For further details, refer to the individual `.tf` files for specific resource configurations.