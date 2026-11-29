#!/usr/bin/env python3
"""Print the SHA-256 of the APK signing certificate."""

import os
import subprocess
import sys
from pathlib import Path

apk = Path(sys.argv[1])
home = Path(os.environ.get("ANDROID_HOME") or Path.home() / "Android/Sdk")
tools = sorted(home.joinpath("build-tools").glob("*/apksigner"))
if not tools:
    sys.exit("apksigner was not found")
text = subprocess.check_output(
    [str(tools[-1]), "verify", "--print-certs", str(apk)],
    text=True,
)
for line in text.splitlines():
    if "SHA-256" in line and "digest" in line:
        print(line.split()[-1])
        sys.exit(0)
sys.exit("signing certificate SHA-256 was not found")
