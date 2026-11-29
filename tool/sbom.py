#!/usr/bin/env python3
"""Write a CycloneDX SBOM from pubspec.lock. Uses the Python standard library only."""

import json
import uuid
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LOCK = ROOT / "pubspec.lock"
OUT = ROOT / "dist/sigilbox.cdx.json"


def packages(text: str) -> list[dict[str, str]]:
    found = []
    name = None
    version = None
    sha = None
    for line in text.splitlines():
        if line.startswith("  ") and not line.startswith("    ") and line.endswith(":"):
            if name and version:
                found.append({"name": name, "version": version, "sha256": sha or ""})
            name = line.strip()[:-1]
            version = None
            sha = None
            continue
        stripped = line.strip()
        if stripped.startswith('version: "'):
            version = stripped.split('"', 2)[1]
        elif stripped.startswith("sha256:"):
            sha = stripped.split(":", 1)[1].strip().strip('"')
    if name and version:
        found.append({"name": name, "version": version, "sha256": sha or ""})
    return [item for item in found if item["name"] not in {"sdks"}]


def app_version() -> str:
    for line in (ROOT / "pubspec.yaml").read_text().splitlines():
        if line.startswith("version:"):
            return line.split(":", 1)[1].strip().split("+", 1)[0]
    return "0.0.0"


def main() -> None:
    components = []
    for package in packages(LOCK.read_text()):
        components.append(
            {
                "type": "library",
                "name": package["name"],
                "version": package["version"],
                "purl": f"pkg:pub/{package['name']}@{package['version']}",
                "hashes": [{"alg": "SHA-256", "content": package["sha256"]}]
                if package["sha256"]
                else [],
            }
        )
    version = app_version()
    serial = uuid.uuid5(uuid.NAMESPACE_URL, f"https://github.com/Sudo-Ivan/sigilbox/sbom/{version}")
    bom = {
        "bomFormat": "CycloneDX",
        "specVersion": "1.5",
        "serialNumber": f"urn:uuid:{serial}",
        "version": 1,
        "metadata": {
            "component": {
                "type": "application",
                "name": "sigilbox",
                "version": version,
            }
        },
        "components": components,
    }
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(bom, indent=2) + "\n")
    print(OUT)


if __name__ == "__main__":
    main()
