#!/usr/bin/env python3
"""Write SHA-256 sums and the Android signing certificate line for a release."""

import hashlib
import sys
from pathlib import Path

root = Path(sys.argv[1])
lines = ["", "## Verification", ""]
cert = root / "signing-cert.txt"
if cert.exists():
    value = cert.read_text().strip()
    lines.append(f"Android signing certificate SHA-256: `{value}`")
    lines.append("")
    lines.append(
        "Obtainium and App Verifier compare this certificate when they check an update."
    )
    lines.append("")
lines.append("File SHA-256:")
lines.append("")
sums = []
for path in sorted(root.iterdir()):
    if not path.is_file() or path.name in {
        "signing-cert.txt",
        "mobsf-report.json",
        "SHA256SUMS",
    }:
        continue
    digest = hashlib.sha256(path.read_bytes()).hexdigest()
    sums.append(f"{digest}  {path.name}")
    lines.append(f"- `{path.name}` `{digest}`")
(root / "SHA256SUMS").write_text("\n".join(sums) + "\n")
lines.extend(
    [
        "",
        "AI disclaimer: Sigilbox is written with large language models under human direction. A person reviews the changes and decides what ships. Linting, static analysis, MobSF scans, and tests check the result. They do not replace an independent security review, and the project has not had one.",
    ]
)
sys.stdout.write("\n".join(lines) + "\n")
