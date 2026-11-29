#!/usr/bin/env python3
"""Group commits since the previous tag into release note sections."""

import subprocess
import sys

SECTIONS = (
    ("Security", ("security", "sec")),
    ("Features", ("feat", "add")),
    ("Fixes", ("fix",)),
)


def commits(previous: str) -> list[str]:
    spec = "HEAD" if not previous else f"{previous}..HEAD"
    log = subprocess.check_output(
        ["git", "log", "--format=%s", spec],
        text=True,
    )
    return [line.strip() for line in log.splitlines() if line.strip()]


def bucket(subject: str) -> str:
    prefix = subject.split(":", 1)[0].lower().strip()
    prefix = prefix.split("(", 1)[0]
    for title, names in SECTIONS:
        if prefix in names:
            return title
    return "Other"


def main() -> None:
    previous = sys.argv[1] if len(sys.argv) > 1 else ""
    grouped = {title: [] for title, _ in SECTIONS}
    grouped["Other"] = []
    for subject in commits(previous):
        grouped[bucket(subject)].append(subject)
    lines = []
    if not previous:
        lines.extend(["First release of Sigilbox.", ""])
    for title in [name for name, _ in SECTIONS] + ["Other"]:
        items = grouped[title]
        if not items:
            continue
        lines.append(f"## {title}")
        lines.append("")
        for item in items:
            lines.append(f"- {item}")
        lines.append("")
    sys.stdout.write("\n".join(lines).rstrip() + "\n")


if __name__ == "__main__":
    main()
