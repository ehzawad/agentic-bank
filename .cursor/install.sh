#!/usr/bin/env bash
# Idempotent Cloud Agent install for the B2B chatbot.
# Prepares the Python backend (uv venv + deps) and the React/Vite frontend.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

# uv is installed with --user; make sure its bin dir is on PATH.
export PATH="$HOME/.local/bin:$PATH"

# 1. Ensure uv (the project's documented package manager) is available.
if ! command -v uv >/dev/null 2>&1; then
  echo "==> Installing uv"
  python3 -m pip install --user uv
fi
uv --version

# 2. Backend: create/refresh the virtualenv and install pinned deps (incl. dev).
echo "==> Installing backend dependencies"
if [ ! -x ".venv/bin/python" ]; then
  uv venv .venv
fi
# shellcheck disable=SC1091
source .venv/bin/activate
uv pip install -e ".[dev]"

# 3. Frontend: install locked npm dependencies.
echo "==> Installing frontend dependencies"
cd frontend
npm ci

echo "==> Install complete"
