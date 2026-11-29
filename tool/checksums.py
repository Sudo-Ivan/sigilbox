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
    if not path.is_file() or path.name in {"signing-cert.txt", "mobsf-report.json"}:
        continue
    if path.suffix == ".json":
        continue
    digest = hashlib.sha256(path.read_bytes()).hexdigest()
    sums.append(f"{digest}  {path.name}")
    lines.append(f"- `{path.name}` `{digest}`")
(root / "SHA256SUMS").write_text("\n".join(sums) + "\n")
lines.extend(
    [
        "",
        "> [!WARNING]",
        "> Sigilbox is personal software. It is built using LLMs with human direction and supervision. Use it at your own risk.",
        "> Linting, static analysis, dynamic analysis, and tests are used to check the app. They are not an independent security review.",
    ]
)
sys.stdout.write("\n".join(lines) + "\n")
