.PHONY: bootstrap run test coverage lint format typecheck check migrate revision

PYTHON ?= python3.13
VENV ?= .venv
BIN := $(VENV)/bin

bootstrap:
	$(PYTHON) -m venv $(VENV)
	$(BIN)/python -m pip install --upgrade pip
	$(BIN)/python -m pip install -e ".[dev]"

run:
	$(BIN)/uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

test:
	$(BIN)/pytest

coverage:
	$(BIN)/pytest --cov-report=html

lint:
	$(BIN)/ruff check .

format:
	$(BIN)/ruff format .
	$(BIN)/ruff check --fix .

typecheck:
	$(BIN)/mypy app tests

check: lint typecheck test

migrate:
	$(BIN)/alembic upgrade head

revision:
	@test -n "$(message)" || (echo "Usage: make revision message='describe change'" && exit 1)
	$(BIN)/alembic revision --autogenerate -m "$(message)"
