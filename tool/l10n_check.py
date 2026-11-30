#!/usr/bin/env python3
"""Checks that every app_*.arb matches app_en.arb in keys, placeholders,
and plural structure. Untranslated strings are a warning (G3 makes them
an error). Exit non-zero on key or placeholder mismatch."""
import json
import re
import sys
from pathlib import Path

root = Path(__file__).resolve().parent.parent
arb_dir = root / 'lib' / 'l10n'
allow_file = root / 'tool' / 'l10n_allow.txt'

allow = set()
if allow_file.exists():
    allow = {line.strip() for line in allow_file.read_text().splitlines()
             if line.strip() and not line.startswith('#')}

def load(path):
    data = json.loads(path.read_text())
    keys = {k: v for k, v in data.items() if not k.startswith('@') and not k.startswith('@@')}
    return keys

def placeholders(msg):
    names = set(re.findall(r'\{(\w+)[,}]', msg))
    plural = 'plural' in msg
    return names, plural

en = load(arb_dir / 'app_en.arb')
failures = []
warnings = []

for arb in sorted(arb_dir.glob('app_*.arb')):
    loc = arb.stem.split('_', 1)[1]
    if loc == 'en':
        continue
    keys = load(arb)
    missing = sorted(set(en) - set(keys))
    extra = sorted(set(keys) - set(en))
    if missing:
        failures.append(f'{loc}: missing keys: {", ".join(missing)}')
    if extra:
        failures.append(f'{loc}: extra keys: {", ".join(extra)}')
    for key in sorted(set(en) & set(keys)):
        en_ph, en_plural = placeholders(en[key])
        ph, plural = placeholders(keys[key])
        if en_ph != ph:
            failures.append(f'{loc}.{key}: placeholders {sorted(ph)} != en {sorted(en_ph)}')
        if en_plural != plural:
            failures.append(f'{loc}.{key}: plural structure differs from en')
        if keys[key] == en[key] and len(en[key]) > 12 and key not in allow:
            warnings.append(f'{loc}.{key}: untranslated')

for failure in failures:
    print('ERROR', failure)
for warning in warnings:
    print('WARN', warning)
print(f'{len(en)} keys, {len(failures)} mismatches, {len(warnings)} untranslated')
sys.exit(1 if failures else 0)
