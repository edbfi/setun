#!/usr/bin/env bash
set -euo pipefail
unset UV_PYTHON_PREFERENCE UV_NO_MANAGED_PYTHON VIRTUAL_ENV CONDA_PREFIX
export UV_MANAGED_PYTHON=1
uv sync --locked --project scripts
uv run --locked --project scripts ruff check --config scripts/ruff.toml scripts scripts/devsuite
uv run --locked --project scripts ruff format --check --config scripts/ruff.toml scripts scripts/devsuite
uv run --locked --project scripts python scripts/check-python.py
uv run --locked --project scripts python -m compileall -q scripts/lib/devsuite
uv run --locked --project scripts python -m unittest discover --start-directory scripts/lib/devsuite/tests --top-level-directory scripts/lib
