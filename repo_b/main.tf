resource "azurerm_resource_group" "this" {
  name     = "rg-consumer-test"
  location = "East US"
}

module "cosmos_consumer" {
  # Pointing to Repo A's module
  source = "../modules/cosmosdb"

  resource_group_name = azurerm_resource_group.this.name
  location            = azurerm_resource_group.this.location
  account_name        = "test-cosmos-account" # Resource names usually use hyphens
  
  kind = "GlobalDocumentDB" # SQL API

  geo_locations = [
    {
      location          = "East US"
      failover_priority = 0
    }
  ]

  sql_databases = {
    "test_sql" = {
      throughput = 1000
      containers = {
        "test_container" = {
          partition_key_path = "/partitionKey"
        }
      }
    }
  }

  tags = {
    Project     = "Consumer-B"
    Environment = "Dev"
  }
}

output "cosmos_endpoint" {
  value = module.cosmos_consumer.account_endpoint
}
