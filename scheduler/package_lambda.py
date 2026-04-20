#!/usr/bin/env python3
"""Build scheduler/lambda_function.zip (stdlib-only handler)."""
import zipfile
from pathlib import Path

root = Path(__file__).resolve().parent
out = root / "lambda_function.zip"
src = root / "lambda_function.py"

with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as zf:
    zf.write(src, arcname="lambda_function.py")

print(f"Created {out}")
