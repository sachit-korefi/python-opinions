# The 2025 Python Opinionated Playbook

this is a repo to document and test best practices for python.

---

### Initial Setup

```bash
# Clone and setup the project
git clone <your-repo>
cd <your-project>

# Complete project setup (Python 3.13 + all dependencies)
make initial-setup

# Sync dependencies (if already set up)
make install
```

The `make initial-setup` command will:
- Pin Python to 3.13
- Install FastAPI, SQLAlchemy, Alembic and other runtime dependencies
- Add development tools (ruff, pytest, hypothesis, pyright, pre-commit)
- Lock dependencies for reproducible builds

### Running the Application

```bash
# Start the FastAPI application (with hot reload)
make run

# Or with OpenTelemetry instrumentation
make run-otel
```

Your API will be available at `http://localhost:8005`

### Database Setup

```bash
# Generate a new migration
make migrations MSG="initial schema"

# Apply migrations to database
make migrate

# Check current migration status
make migration-status
```

### Code Quality & Testing

```bash
# Run all pre-commit checks (recommended before committing)
make run-precommit-checks

# Individual quality checks
make lint          # Check formatting and linting
make lint-fix      # Fix formatting and linting issues
make typecheck     # Run Pyright type checking
make test          # Run test suite
make test-coverage # Run tests with coverage report
```

### Development Workflow

```bash
# 1. Make your changes
# 2. Run quality checks
make run-precommit-checks

# 3. If database changes, generate migration
make migrations MSG="describe your changes"
make migrate

# 4. Commit and push
git add .
git commit -m "your message"
```


## 📋 Available Make Commands

Run `make help` or `make` to see all available commands with descriptions.

### Quick Reference
- `make initial-setup` - First-time project setup
- `make run` - Start development server
- `make run-precommit-checks` - Run all quality checks
- `make migrations MSG="description"` - Generate database migration
- `make migrate` - Apply database migrations
- `make test` - Run tests
- `make update` - Update all dependencies

---

## 📁 Project Structure

```
.
├── main.py              # FastAPI application entry point
├── pyproject.toml       # Project configuration and dependencies
├── uv.lock             # Locked dependency versions
├── Makefile            # Development commands
├── Dockerfile          # Container configuration
├── alembic.ini         # Database migration config
├── tests/              # Test suite
└── alembic/            # Database migrations
```