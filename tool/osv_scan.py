#!/usr/bin/env python3
"""Query the OSV API for pub packages and write an OpenVEX document."""

import json
import os
import sys
import time
import urllib.error
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LOCK = ROOT / "pubspec.lock"
OUT = ROOT / "dist/sigilbox.openvex.json"


def packages(text: str) -> list[tuple[str, str]]:
    found = []
    name = None
    version = None
    for line in text.splitlines():
        if line.startswith("  ") and not line.startswith("    ") and line.endswith(":"):
            if name and version and name != "sdks":
                found.append((name, version))
            name = line.strip()[:-1]
            version = None
            continue
        stripped = line.strip()
        if stripped.startswith('version: "'):
            version = stripped.split('"', 2)[1]
    if name and version and name != "sdks":
        found.append((name, version))
    return found


def query(items: list[tuple[str, str]]) -> list[dict]:
    body = {
        "queries": [
            {"package": {"name": name, "ecosystem": "Pub"}, "version": version}
            for name, version in items
        ]
    }
    request = urllib.request.Request(
        "https://api.osv.dev/v1/querybatch",
        data=json.dumps(body).encode(),
        headers={"Content-Type": "application/json"},
    )
    payload = None
    for attempt in range(3):
        try:
            with urllib.request.urlopen(request, timeout=60) as response:
                payload = json.loads(response.read().decode())
            break
        except (urllib.error.URLError, TimeoutError) as error:
            print(f"osv query failed: {error}", file=sys.stderr)
            time.sleep(5 * (attempt + 1))
    if payload is None:
        print("osv query failed, writing an empty statement list", file=sys.stderr)
        return []
    found = []
    for result in payload.get("results", []):
        for vuln in result.get("vulns", []):
            found.append(vuln)
    return found


def main() -> None:
    vulns = query(packages(LOCK.read_text()))
    statements = []
    seen = set()
    for vuln in vulns:
        vuln_id = vuln.get("id")
        if not vuln_id or vuln_id in seen:
            continue
        seen.add(vuln_id)
        statements.append(
            {
                "vulnerability": {"name": vuln_id},
                "products": [{"@id": "pkg:pub/sigilbox"}],
                "status": "affected",
            }
        )
    document = {
        "@context": "https://openvex.dev/ns/v0.2.0",
        "@id": "https://github.com/Sudo-Ivan/sigilbox/releases",
        "author": "Sudo-Ivan",
        "role": "author",
        "timestamp": os.environ.get("SIGILBOX_VEX_TIME")
        or datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "version": 1,
        "statements": statements,
    }
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(document, indent=2) + "\n")
    print(f"{OUT} statements={len(statements)}")


if __name__ == "__main__":
    main()
