#!/usr/bin/env bash
set -euo pipefail

python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/python -m pytest -q
.venv/bin/python -m PyInstaller --onefile --name hello --distpath dist src/hello/main.py

output="$(dist/hello)"
test "$output" = "Hello, World!"
