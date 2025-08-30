@echo "  dev-setup        Complete development setup (setup + pre-commit)"# Modern Python FastAPI Makefile using uv
.DEFAULT_GOAL := help

# Bootstrap and setup
initial-setup:
	@echo "Setting up new project..."
	uv python pin 3.13
	uv add fastapi uvicorn sqlalchemy alembic pydantic pydantic-settings \
		structlog opentelemetry-sdk opentelemetry-instrumentation tenacity
	uv add --dev ruff pytest hypothesis pyright pre-commit
	uv lock
	@echo "✓ Project setup complete!"

# Install/sync dependencies (uv-native approach)
install:
	@echo "Syncing dependencies..."
	uv sync

# Install with frozen lock (CI-friendly)
install-frozen:
	@echo "Installing with frozen lock..."
	uv lock --frozen && uv sync --frozen

# Run precommit checks manually
run-precommit-checks:
	@echo "Running precommit checks..."
	uvx ruff format .
	uvx ruff check --fix .
	uvx pyright --project . --warnings
	uv run pytest tests/ -q

# Linting with ruff (replaces flake8 + black)
lint:
	@echo "Linting and formatting code..."
	uvx ruff format .
	uvx ruff check .

# Fix linting issues
lint-fix:
	@echo "Fixing linting issues..."
	uvx ruff format .
	uvx ruff check --fix .

# Type checking with pyright
typecheck:
	@echo "Running type checks..."
	uvx pyright --project . --warnings

# Run tests
test:
	@echo "Running tests..."
	clear
	uv run pytest tests/

# Run tests with coverage
test-coverage:
	@echo "Running tests with coverage..."
	uv run pytest tests/ --cov=. --cov-report=html

# Run application
run:
	@echo "Starting the application..."
	clear
	uv run uvicorn main:app --reload --port 8005

# Run with OpenTelemetry instrumentation
run-otel:
	@echo "Starting application with OpenTelemetry..."
	clear
	uvx opentelemetry-instrument \
		uv run uvicorn main:app --host 0.0.0.0 --port 8005 --reload

# Database migrations
migrations:
	@echo "Auto-generating migrations for DB Schema..."
	uv run alembic -c alembic.ini -n db_schema_name revision --autogenerate -m "$(MSG)"

migrate:
	@echo "Migrating changes to DB Schema..."
	uv run alembic -c alembic.ini -n db_schema_name upgrade head

# Database rollback
rollback:
	@echo "Rolling back last migration..."
	uv run alembic -c alembic.ini -n db_schema_name downgrade -1

# Check migration status
migration-status:
	@echo "Checking migration status..."
	uv run alembic -c alembic.ini -n db_schema_name current

# Development workflow

# CI checks (frozen lock + tests)
ci-check:
	@echo "Running CI checks..."
	uv lock --frozen
	uv run pytest tests/ -q
	uvx ruff check .
	uvx pyright --project . --warnings

# Comprehensive local checks
check: lint-fix typecheck test
	@echo "✓ All checks passed!"

# Clean up cache and build artifacts
clean:
	@echo "Cleaning up..."
	find . -type d -name "__pycache__" -delete
	find . -type f -name "*.pyc" -delete
	find . -type d -name "*.egg-info" -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name ".pytest_cache" -exec rm -rf {} + 2>/dev/null || true
	find . -type d -name ".ruff_cache" -exec rm -rf {} + 2>/dev/null || true
	rm -rf htmlcov/ .coverage 2>/dev/null || true

# Update dependencies
update:
	@echo "Updating dependencies..."
	uv lock --upgrade
	uv sync

# Show outdated packages
outdated:
	@echo "Checking for outdated packages..."
	uv tree --outdated

# Show project info
info:
	@echo "Project Information:"
	@echo "Python version: $$(uv python --version)"
	@echo "UV version: $$(uv --version)"
	@echo "Dependencies:"
	@uv tree

# Help
help:
	@echo "🚀 FastAPI Project Makefile"
	@echo ""
	@echo "📦 Setup & Installation:"
	@echo "  initial-setup     Set up Python 3.13 and install all dependencies"
	@echo "  install          Sync dependencies from lock file"
	@echo "  install-frozen   Install with frozen lock (CI-friendly)"
	@echo ""
	@echo "🔧 Development:"
	@echo "  run              Start FastAPI application (port 8005)"
	@echo "  run-otel         Start with OpenTelemetry instrumentation"
	@echo "  test             Run test suite"
	@echo "  test-coverage    Run tests with coverage report"
	@echo ""
	@echo "🔍 Code Quality:"
	@echo "  lint             Check formatting and linting (read-only)"
	@echo "  lint-fix         Fix formatting and linting issues"
	@echo "  typecheck        Run Pyright type checking"
	@echo "  run-precommit-checks  Run all precommit checks manually"
	@echo ""
	@echo "🗃️ Database:"
	@echo "  migrations       Generate new migration (use MSG='description')"
	@echo "  migrate          Apply pending migrations"
	@echo "  migration-status Show current migration status"
	@echo ""
	@echo "🧹 Maintenance:"
	@echo "  update           Update all dependencies"
	@echo "  outdated         Show outdated packages"
	@echo "  info             Show project information"
	@echo ""
	@echo "💡 Examples:"
	@echo "  make initial-setup          # First-time setup"
	@echo "  make migrations MSG='add users table'  # Create migration"
	@echo "  make run-precommit-checks   # Before committing"