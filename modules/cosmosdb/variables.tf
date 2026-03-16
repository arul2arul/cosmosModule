variable "resource_group_name" {
  description = "The name of the resource group"
  type        = string
}

variable "location" {
  description = "The Azure region where the resources will be created"
  type        = string
}

variable "account_name" {
  description = "The name of the Cosmos DB account"
  type        = string
}

variable "offer_type" {
  description = "The offer type for the Cosmos DB account"
  type        = string
  default     = "Standard"
}

variable "kind" {
  description = "The kind of Cosmos DB account (e.g., GlobalDocumentDB, MongoDB, Parse)"
  type        = string
  default     = "GlobalDocumentDB"
}

variable "consistency_policy" {
  description = "Consistency policy for the Cosmos DB account"
  type = object({
    consistency_level       = string
    max_interval_in_seconds = optional(number)
    max_staleness_prefix    = optional(number)
  })
  default = {
    consistency_level = "Session"
  }
}

variable "geo_locations" {
  description = "Geo-replication locations"
  type = list(object({
    location          = string
    failover_priority = number
    zone_redundant    = optional(bool, false)
  }))
}

variable "capabilities" {
  description = "Capabilities to enable for the Cosmos DB account"
  type        = list(string)
  default     = []
}

variable "sql_databases" {
  description = "Map of SQL databases and their containers"
  type = map(object({
    throughput     = optional(number)
    autoscale_settings = optional(object({
      max_throughput = number
    }))
    containers = map(object({
      partition_key_path = string
      throughput         = optional(number)
      autoscale_settings = optional(object({
        max_throughput = number
      }))
    }))
  }))
  default = {}
}

variable "gremlin_databases" {
  description = "Map of Gremlin databases and their graphs"
  type = map(object({
    throughput     = optional(number)
    autoscale_settings = optional(object({
      max_throughput = number
    }))
    graphs = map(object({
      partition_key_path = string
      throughput         = optional(number)
      autoscale_settings = optional(object({
        max_throughput = number
      }))
      index_policy = optional(object({
        indexing_mode = string
        included_paths = list(string)
        excluded_paths = list(string)
      }))
    }))
  }))
  default = {}
}

variable "private_endpoint_config" {
  description = "Configuration for private endpoints"
  type = object({
    subnet_id            = string
    private_dns_zone_ids = list(string)
    subresource_names    = list(string) # e.g. ["Sql", "Gremlin"]
  })
  default = null
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
