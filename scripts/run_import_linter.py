#!/usr/bin/env python3
"""Run import-linter with backend PYTHONPATH (cross-platform)."""
from __future__ import annotations

import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
BACKEND = ROOT / "backend"


def main() -> int:
    env = os.environ.copy()
    apps = BACKEND / "apps"
    env["PYTHONPATH"] = str(apps)
    result = subprocess.run(
        ["lint-imports"],
        cwd=BACKEND,
        env=env,
        check=False,
    )
    return result.returncode


if __name__ == "__main__":
    sys.exit(main())
