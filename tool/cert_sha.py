#!/usr/bin/env python3
"""Print the SHA-256 of the APK signing certificate."""

import os
import subprocess
import sys
from pathlib import Path

apk = Path(sys.argv[1])


def sdk_roots() -> list[Path]:
    roots = []
    for key in ("ANDROID_HOME", "ANDROID_SDK_ROOT"):
        value = os.environ.get(key)
        if value:
            roots.append(Path(value))
    roots.append(Path.home() / "Android/Sdk")
    roots.append(Path("/usr/local/lib/android/sdk"))
    local = Path("android/local.properties")
    if local.exists():
        for line in local.read_text().splitlines():
            if line.startswith("sdk.dir="):
                roots.append(Path(line.split("=", 1)[1].strip()))
    return roots


def apksigner() -> str:
    found = []
    for root in sdk_roots():
        found.extend(root.joinpath("build-tools").glob("*/apksigner"))
    if found:
        return str(sorted(found)[-1])
    sys.exit("apksigner was not found")


text = subprocess.check_output(
    [apksigner(), "verify", "--print-certs", str(apk)],
    text=True,
)
for line in text.splitlines():
    if "SHA-256" in line and "digest" in line:
        print(line.split()[-1])
        sys.exit(0)
sys.exit("signing certificate SHA-256 was not found")
