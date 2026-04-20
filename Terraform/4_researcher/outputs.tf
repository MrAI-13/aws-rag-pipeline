output "ecr_repository_url" {
  description = "URL of the ECR repository"
  value       = aws_ecr_repository.researcher.repository_url
}

output "app_runner_service_url" {
  description = "URL of the App Runner service"
  value       = try("https://${aws_apprunner_service.researcher.service_url}", "Not created yet - run 'terraform apply' after deploying Docker image")
}

output "app_runner_service_id" {
  description = "ID of the App Runner service"
  value       = try(aws_apprunner_service.researcher.id, "Not created yet")
}

output "scheduler_status" {
  description = "Status of the automated scheduler"
  value       = var.scheduler_enabled ? "Enabled - rate(2 hours)" : "Disabled"
}

output "setup_instructions" {
  description = "Post-deploy notes"
  value = <<-EOT
    Researcher service URL: https://${aws_apprunner_service.researcher.service_url}

    Smoke test:
    curl -X POST "https://${aws_apprunner_service.researcher.service_url}/research" -H "Content-Type: application/json" -d '{}'

    Build and push the Docker image from the researcher/ directory (see repo README and deploy.py).
    ${var.scheduler_enabled ? "Scheduled runs: EventBridge invokes the researcher on the configured rate." : "To enable scheduling, set scheduler_enabled = true and apply again (after building scheduler/lambda_function.zip)."}
  EOT
}
