output "account_id" {
  description = "The ID of the Cosmos DB account"
  value       = azurerm_cosmosdb_account.this.id
}

output "account_name" {
  description = "The name of the Cosmos DB account"
  value       = azurerm_cosmosdb_account.this.name
}

output "account_endpoint" {
  description = "The endpoint of the Cosmos DB account"
  value       = azurerm_cosmosdb_account.this.endpoint
}

output "primary_key" {
  description = "The primary key of the Cosmos DB account"
  value       = azurerm_cosmosdb_account.this.primary_key
  sensitive   = true
}

output "sql_database_ids" {
  description = "The IDs of the SQL databases"
  value       = { for k, v in azurerm_cosmosdb_sql_database.this : k => v.id }
}

output "gremlin_database_ids" {
  description = "The IDs of the Gremlin databases"
  value       = { for k, v in azurerm_cosmosdb_gremlin_database.this : k => v.id }
}

output "private_endpoint_ids" {
  description = "The IDs of the private endpoints"
  value       = { for k, v in azurerm_private_endpoint.this : k => v.id }
}
