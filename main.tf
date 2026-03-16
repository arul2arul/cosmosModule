resource "azurerm_resource_group" "this" {
  name     = "rg-${var.project_name}-${var.environment}"
  location = var.location
}

resource "azurerm_virtual_network" "this" {
  name                = "vnet-${var.project_name}"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
}

resource "azurerm_subnet" "this" {
  name                 = "snet-cosmos"
  resource_group_name  = azurerm_resource_group.this.name
  virtual_network_name = azurerm_virtual_network.this.name
  address_prefixes     = ["10.0.1.0/24"]
  
  private_endpoint_network_policies_enabled = true
}

resource "azurerm_private_dns_zone" "sql" {
  name                = "privatelink.documents.azure.com"
  resource_group_name = azurerm_resource_group.this.name
}

resource "azurerm_private_dns_zone" "gremlin" {
  name                = "privatelink.gremlin.cosmos.azure.com"
  resource_group_name = azurerm_resource_group.this.name
}

module "cosmosdb" {
  source = "./modules/cosmosdb"

  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  account_name        = "cosmos-${var.project_name}-${var.environment}"
  
  # For Gremlin, kind is often 'GlobalDocumentDB' with Gremlin capability 
  # OR 'Gremlin' in some provider versions. Here we use DocumentDB + Capability.
  kind = "GlobalDocumentDB"

  geo_locations = [
    {
      location          = var.location
      failover_priority = 0
    }
  ]

  capabilities = ["EnableGremlin"]

  sql_databases = {
    "app_db" = {
      throughput = 400
      containers = {
        "users" = {
          partition_key_path = "/id"
        }
        "orders" = {
          partition_key_path = "/user_id"
        }
      }
    }
  }

  gremlin_databases = {
    "graph_db" = {
      autoscale_settings = {
        max_throughput = 4000
      }
      graphs = {
        "social_network" = {
          partition_key_path = "/pk"
          index_policy = {
            indexing_mode  = "consistent"
            included_paths = ["/*"]
            excluded_paths = ["/\"_etag\"/?"]
          }
        }
      }
    }
  }

  private_endpoint_config = {
    subnet_id            = azurerm_subnet.this.id
    private_dns_zone_ids = [
      azurerm_private_dns_zone.sql.id,
      azurerm_private_dns_zone.gremlin.id
    ]
    subresource_names    = ["Sql", "Gremlin"]
  }

  tags = local.common_tags
}
