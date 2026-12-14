#!/usr/bin/env bash
# D3-004: postgres-mcp-server at commit 00904ca
set -euo pipefail
cd "$(dirname "$0")"
python3 -m venv .venv 2>/dev/null || true
. .venv/bin/activate
[ -d src ] || git clone -q https://github.com/mukul975/postgres-mcp-server.git src
git -C src checkout -q 00904ca42bf8f18fce2e2108e641bc4854f056fb
pip install -q -r src/requirements.txt
pip install -q psycopg2-binary
echo "ready: . .venv/bin/activate && DATABASE_URL=postgresql://... python poc.py"
