variable "aws_region" {
  description = "AWS region for resources"
  type        = string
}

variable "openai_api_key" {
  description = "OpenAI API key for the researcher agent"
  type        = string
  sensitive   = true
}

variable "ingest_api_endpoint" {
  description = "Ingest API URL from Terraform/3_ingestion (API Gateway /ingest)"
  type        = string
}

variable "ingest_api_key" {
  description = "API key for the ingest API"
  type        = string
  sensitive   = true
}

variable "scheduler_enabled" {
  description = "Enable automated research scheduler"
  type        = bool
  default     = false
}