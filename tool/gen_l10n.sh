#!/bin/sh
# Regenerates lib/l10n/gen from lib/l10n/app_*.arb. Run after editing ARB files.
set -e
cd "$(dirname "$0")/.."
flutter gen-l10n
