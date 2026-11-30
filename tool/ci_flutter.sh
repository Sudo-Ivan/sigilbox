#!/bin/sh
set -eu

cache="${RUNNER_TOOL_CACHE:-$HOME}"
root="$cache/flutter-sdk"
path_entry="$root/bin"
if command -v cygpath >/dev/null 2>&1; then
  root="$(cygpath -u "$cache")/flutter-sdk"
  path_entry="$(cygpath -w "$root/bin")"
fi
version="${FLUTTER_VERSION:-3.50.1}"
if [ ! -e "$root/bin/flutter" ]; then
  git clone --depth 1 --branch "$version" https://github.com/flutter/flutter.git "$root"
else
  git -C "$root" fetch --depth 1 origin "refs/tags/$version:refs/tags/$version"
  git -C "$root" checkout --detach "$version"
fi
git -C "$root" rev-parse HEAD
if [ -n "${GITHUB_PATH:-}" ]; then
  printf '%s\n' "$path_entry" >> "$GITHUB_PATH"
fi
export PATH="$root/bin:$PATH"
flutter --version
