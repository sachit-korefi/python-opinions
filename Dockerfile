FROM python:3.13-slim-bookworm AS base

WORKDIR /app

# Install uv once
RUN uv sync --frozen --no-dev --system

COPY pyproject.toml /app/
RUN uv lock && uv sync --frozen --no-dev

COPY . .

ENV PYTHONUNBUFFERED=1

# Run with gunicorn + uvicorn worker
CMD ["uv", "run", "uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000", "--reload"]