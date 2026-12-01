terraform {
  required_version = ">= 1.9.1"

  required_providers {
    render = {
      source  = "render-oss/render"
      version = "~> 1.0"
    }
  }
}

variable "render_api_key" {
  type        = string
  description = "Render API Key"
  sensitive   = true
}

variable "render_owner_id" {
  type        = string
  description = "Render Owner or Organization ID"
}

provider "render" {
  api_key  = var.render_api_key
  owner_id = var.render_owner_id
}

resource "render_postgres" "db" {
  name    = "habittracker-pgdb-v2"
  plan    = "free"
  version = "18"
  region  = "frankfurt"
}

resource "render_web_service" "app" {
  name   = "habittracker-app"
  plan   = "free"
  region = "frankfurt"

  runtime_source = {
    image = {
      image_url = "ghcr.io/gurowamuki/aws_lab2_caaoca"
      tag       = "latest"
    }
  }

  env_vars = {
    # SQLAlchemy needs the postgresql+psycopg2: prefix
    DATABASE_URL = {
      value = replace(
        render_postgres.db.connection_info.internal_connection_string,
        "/^postgres(ql)?:/",
        "postgresql+psycopg2:"
      )
    }

    PORT = {
      value = "5000"
    }
  }
}

resource "render_env_group" "config" {
  name = "habittracker-config"

  env_vars = {
    APP_VERSION = {
      value = "2.0"
    }
  }
}

output "service_id" {
  description = "Render Web Service ID"
  value       = render_web_service.app.id
}

output "service_url" {
  description = "Public application URL"
  value       = render_web_service.app.url
}

output "database_internal_url" {
  description = "Internal PostgreSQL URL"
  value       = render_postgres.db.connection_info.internal_connection_string
  sensitive   = true
}

output "database_external_url" {
  description = "External PostgreSQL URL"
  value       = render_postgres.db.connection_info.external_connection_string
  sensitive   = true
}
