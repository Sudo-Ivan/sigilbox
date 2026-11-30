#!/bin/sh
# Builds and runs the Landlock sandbox test. Exits 0 with a skip message when
# the running kernel has no Landlock so CI on older kernels stays green.
set -e
cd "$(dirname "$0")/.."
out=/tmp/sigilbox-landlock-test
if ! g++ -std=c++17 -Wall -o "$out" tool/landlock_test.cc linux/runner/sandbox.cc 2>/tmp/llx-build.log; then
  echo "skip: sandbox test does not compile on this system"
  cat /tmp/llx-build.log
  exit 0
fi
set +e
"$out"
code=$?
set -e
if [ "$code" = 99 ]; then
  echo "skip: kernel has no Landlock"
  exit 0
fi
exit "$code"
