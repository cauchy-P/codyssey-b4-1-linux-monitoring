#!/usr/bin/env python3
"""Compare actual key-path probe results to the file-path requirement."""
from pathlib import Path
import sys

log = (Path(__file__).resolve().parents[1] / "evidence/key-path-probe.log").read_text()
sections = log.split("--- key path: ")[1:]
file_cases = [part for part in sections if "/t_secret.key attempt" in part]
dir_cases = [part for part in sections if "/api_keys attempt" in part]
key_stage = "[2/5] Verifying Environment Variables     [OK]"
control_ok = len(dir_cases) == 2 and all(key_stage in part for part in dir_cases)
spec_ok = len(file_cases) == 2 and all(key_stage in part for part in file_cases)
print(f"{'PASS' if control_ok else 'FAIL'}: directory-path control accepted")
print(f"{'PASS' if spec_ok else 'FAIL'}: specified file path accepted")
sys.exit(0 if control_ok and spec_ok else 1)
