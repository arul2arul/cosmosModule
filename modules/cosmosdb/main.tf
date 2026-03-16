resource "azurerm_cosmosdb_account" "this" {
  name                = var.account_name
  location            = var.location
  resource_group_name = var.resource_group_name
  offer_type          = var.offer_type
  kind                = var.kind

  consistency_policy {
    consistency_level       = var.consistency_policy.consistency_level
    max_interval_in_seconds = var.consistency_policy.max_interval_in_seconds
    max_staleness_prefix    = var.consistency_policy.max_staleness_prefix
  }

  dynamic "geo_location" {
    for_each = var.geo_locations
    content {
      location          = geo_location.value.location
      failover_priority = geo_location.value.failover_priority
      zone_redundant    = geo_location.value.zone_redundant
    }
  }

  dynamic "capabilities" {
    for_each = var.capabilities
    content {
      name = capabilities.value
    }
  }

  tags = var.tags
}

# SQL Databases
resource "azurerm_cosmosdb_sql_database" "this" {
  for_each            = var.sql_databases
  name                = each.key
  resource_group_name = var.resource_group_name
  account_name        = azurerm_cosmosdb_account.this.name
  throughput          = each.value.throughput

  dynamic "autoscale_settings" {
    for_each = each.value.autoscale_settings != null ? [each.value.autoscale_settings] : []
    content {
      max_throughput = autoscale_settings.value.max_throughput
    }
  }
}

# SQL Containers
resource "azurerm_cosmosdb_sql_container" "this" {
  for_each            = local.sql_containers
  name                = each.value.name
  resource_group_name = var.resource_group_name
  account_name        = azurerm_cosmosdb_account.this.name
  database_name       = azurerm_cosmosdb_sql_database.this[each.value.database_name].name
  partition_key_path  = each.value.partition_key_path
  throughput          = each.value.throughput

  dynamic "autoscale_settings" {
    for_each = each.value.autoscale_settings != null ? [each.value.autoscale_settings] : []
    content {
      max_throughput = autoscale_settings.value.max_throughput
    }
  }
}

# Gremlin Databases
resource "azurerm_cosmosdb_gremlin_database" "this" {
  for_each            = var.gremlin_databases
  name                = each.key
  resource_group_name = var.resource_group_name
  account_name        = azurerm_cosmosdb_account.this.name
  throughput          = each.value.throughput

  dynamic "autoscale_settings" {
    for_each = each.value.autoscale_settings != null ? [each.value.autoscale_settings] : []
    content {
      max_throughput = autoscale_settings.value.max_throughput
    }
  }
}

# Gremlin Graphs
resource "azurerm_cosmosdb_gremlin_graph" "this" {
  for_each            = local.gremlin_graphs
  name                = each.value.name
  resource_group_name = var.resource_group_name
  account_name        = azurerm_cosmosdb_account.this.name
  database_name       = azurerm_cosmosdb_gremlin_database.this[each.value.database_name].name
  partition_key_path  = each.value.partition_key_path
  throughput          = each.value.throughput

  dynamic "autoscale_settings" {
    for_each = each.value.autoscale_settings != null ? [each.value.autoscale_settings] : []
    content {
      max_throughput = autoscale_settings.value.max_throughput
    }
  }

  dynamic "index_policy" {
    for_each = each.value.index_policy != null ? [each.value.index_policy] : []
    content {
      indexing_mode  = index_policy.value.indexing_mode
      included_paths = index_policy.value.included_paths
      excluded_paths = index_policy.value.excluded_paths
    }
  }
}

# Private Endpoint
resource "azurerm_private_endpoint" "this" {
  for_each            = var.private_endpoint_config != null ? toset(var.private_endpoint_config.subresource_names) : []
  name                = "${var.account_name}-pe-${lower(each.value)}"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoint_config.subnet_id

  private_service_connection {
    name                           = "${var.account_name}-psc-${lower(each.value)}"
    private_connection_resource_id = azurerm_cosmosdb_account.this.id
    is_manual_connection           = false
    subresource_names              = [each.value]
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = var.private_endpoint_config.private_dns_zone_ids
  }

  tags = var.tags
}
