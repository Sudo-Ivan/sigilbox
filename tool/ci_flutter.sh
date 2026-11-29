#!/bin/sh
set -eu

root="${RUNNER_TOOL_CACHE:-$HOME}/flutter-sdk"
if [ ! -x "$root/bin/flutter" ]; then
  git clone --depth 1 --branch stable https://github.com/flutter/flutter.git "$root"
else
  git -C "$root" fetch --depth 1 origin stable
  git -C "$root" checkout --detach FETCH_HEAD
fi
git -C "$root" rev-parse HEAD
if [ -n "${GITHUB_PATH:-}" ]; then
  echo "$root/bin" >> "$GITHUB_PATH"
fi
export PATH="$root/bin:$PATH"
flutter --version
