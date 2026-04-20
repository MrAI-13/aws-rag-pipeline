# Researcher service

FastAPI app that runs the RAG agent (Bedrock + OpenAI Agents SDK + Playwright MCP) and can call the ingest HTTP API to store documents in S3 Vectors.

## Quick start (local)

From this directory:

```bash
cp ../.env.example .env   # or symlink ../.env
uv sync
uv run playwright install chromium
uv run uvicorn server:app --host 0.0.0.0 --port 8000
```

Docker: see `Dockerfile`. Build context must be this folder (includes `pyproject.toml`, `uv.lock`, and `*.py`).

## Configuration

See root `../.env.example`. The ingest API URL and key are `INGEST_API_ENDPOINT` and `INGEST_API_KEY` in app code and Terraform.
