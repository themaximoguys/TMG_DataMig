#!/usr/bin/env bash
# Developer bootstrap for a fresh clone. Offline: never contacts Maximo.
#
#   tools/bootstrap.sh        create .venv, install maxmig + dev extras, run unit tests
#
# Needs Python 3.10+. Credentials are NOT created here: copy env/.env.example yourself.
set -euo pipefail
cd "$(dirname "$0")/.."

step() { printf '\n== %s\n' "$1"; }

step "Python 3.10+"
python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 10) else "Python 3.10+ required, found " + sys.version.split()[0])'
python3 --version

step "Virtual environment (.venv)"
[ -d .venv ] || python3 -m venv .venv
if command -v uv > /dev/null 2>&1; then
  uv pip install -q --python .venv/bin/python -e ".[dev]"   # uv-made venvs have no pip
else
  ./.venv/bin/python -m pip --version > /dev/null 2>&1 || ./.venv/bin/python -m ensurepip -q
  ./.venv/bin/python -m pip install -q -e ".[dev]"
fi

step "Unit tests"
./.venv/bin/python -m pytest tests/unit -q

step "CLI entry point"
./.venv/bin/migrate --help > /dev/null && echo "ok  ./.venv/bin/migrate"

cat <<'MSG'

Bootstrap OK.
Next:
  1. cp env/.env.example env/.env.<prefix>   # fill in URL + API key; env/.env.* is git-ignored
  2. ./.venv/bin/migrate export --help         # see README.md for the full command list
MSG
