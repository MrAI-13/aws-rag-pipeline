# AWS RAG pipeline

End-to-end pipeline for **embedding**, **vector storage on S3 Vectors**, an **HTTP ingest API** (API Gateway + Lambda), and a **researcher** service (App Runner) that generates analysis and can push documents into the vector store.

## Components

| Path | Purpose |
|------|---------|
| `Terraform/2_sagemaker` | Serverless SageMaker endpoint for text embeddings |
| `Terraform/3_ingestion` | S3 Vectors bucket, ingest Lambda, API Gateway + API key |
| `Terraform/4_researcher` | ECR repository, App Runner service, optional EventBridge scheduler Lambda |
| `ingest` | Lambda handlers and `package.py` to build `lambda_function.zip` |
| `scheduler` | Lambda that calls the researcher on a schedule |
| `researcher` | FastAPI app and Docker image (Bedrock, OpenAI Agents SDK, Playwright MCP) |

Terraform expects these deployment artifacts:

- `ingest/lambda_function.zip` — run `uv sync` then `uv run python package.py` in `ingest/`
- `scheduler/lambda_function.zip` — run `python3 package_lambda.py` in `scheduler/`

## Prerequisites

- AWS account and AWS CLI credentials
- [Terraform](https://www.terraform.io/) `>= 1.5`
- [uv](https://github.com/astral-sh/uv) (Python 3.12+) for `ingest` and `researcher`
- Docker (local runs and ECR image builds)

## Configuration

Copy `.env.example` to `.env` at the repo root. Do not commit `.env` or real secrets.

| Variable | Used by |
|----------|---------|
| `OPENAI_API_KEY` | Researcher (Agents SDK tracing) |
| `INGEST_API_ENDPOINT`, `INGEST_API_KEY` | Researcher → ingest HTTP API (set these in `.env` and in `Terraform/4_researcher` tfvars) |
| `VECTOR_BUCKET`, `SAGEMAKER_ENDPOINT` | Local/tests against ingest stack |

## Deploy order

1. **`Terraform/2_sagemaker`** — note the SageMaker endpoint name (see `terraform.tfvars.example` in `3_ingestion`).
2. **`Terraform/3_ingestion`** — copy `terraform.tfvars.example` to `terraform.tfvars`, set `sagemaker_endpoint_name`, build the ingest zip, then apply:
   ```bash
   cd ingest && uv sync && uv run python package.py
   cd ../Terraform/3_ingestion && terraform init && terraform apply
   ```
3. **Researcher image** — build and push to ECR (see `researcher/deploy.py` or your own CI).
4. **`Terraform/4_researcher`** — copy `terraform.tfvars.example` to `terraform.tfvars`, set `ingest_api_endpoint`, `ingest_api_key`, and `openai_api_key`. If the scheduler is enabled, build the scheduler zip first:
   ```bash
   cd scheduler && python3 package_lambda.py
   cd ../Terraform/4_researcher && terraform init && terraform apply
   ```

## Run researcher locally

```bash
cd researcher
cp ../.env.example .env   # edit values
uv sync
uv run playwright install chromium
uv run uvicorn server:app --host 0.0.0.0 --port 8000
```

## Security

- Keep `terraform.tfvars`, `.env`, and `*.tfstate` out of version control.
- Rotate API keys if they were ever exposed.

## AWS resource rename

Terraform and App Runner now use the `rag-*` name prefix. If you already deployed an older stack with different names, a fresh apply in a new account or deliberate `terraform state`/resource migration is safer than blindly applying over production.
