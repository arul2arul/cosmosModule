locals {
  # Flatten SQL containers
  sql_containers = merge([
    for db_name, db_config in var.sql_databases : {
      for container_name, container_config in db_config.containers :
      "${db_name}.${container_name}" => merge(container_config, {
        database_name = db_name
        name          = container_name
      })
    }
  ]...)

  # Flatten Gremlin graphs
  gremlin_graphs = merge([
    for db_name, db_config in var.gremlin_databases : {
      for graph_name, graph_config in db_config.graphs :
      "${db_name}.${graph_name}" => merge(graph_config, {
        database_name = db_name
        name          = graph_name
      })
    }
  ]...)
}
