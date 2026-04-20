variable "aws_region" {
  description = "AWS region for resources"
  type        = string
}

variable "sagemaker_endpoint_name" {
  description = "SageMaker embedding endpoint name (from Terraform/2_sagemaker)"
  type        = string
}