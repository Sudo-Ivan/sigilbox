#!/usr/bin/env python3
"""Checks that every app_*.arb matches app_en.arb in keys, placeholders,
and plural structure. Plural category coverage is enforced per language
against CLDR. Untranslated strings are an error for languages in
TRANSLATED_LANGS, a warning otherwise."""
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
    names = set(re.findall(r'\{([a-zA-Z0-9_]+)[,}]', msg))
    plural = 'plural' in msg
    return names, plural


# CLDR plural categories required per language (minimal sets).
PLURAL_NEEDS = {
    'es': {'one', 'other'},
    'fr': {'one', 'other'},
    'de': {'one', 'other'},
    'it': {'one', 'other'},
    'pt': {'one', 'other'},
    'tr': {'other'},
    'ru': {'one', 'few', 'many', 'other'},
    'ar': {'zero', 'one', 'two', 'few', 'many', 'other'},
    'ja': {'other'},
    'ko': {'other'},
    'zh': {'other'},
    'en': {'one', 'other'},
}

# languages with complete translations: identical-to-English is an error
TRANSLATED_LANGS = {'es', 'fr', 'de', 'pt', 'it', 'tr', 'zh', 'ja', 'ko', 'ru', 'ar'}


def plural_categories(msg):
    """Categories used in plural/select ICU blocks within msg."""
    cats = set()
    for block in re.findall(r'\{\w+,\s*plural,[^}]*\}', msg):
        cats.update(re.findall(r'(zero|one|two|few|many|other)\s*\{', block + ' '))
    # nested braces make the regex imperfect; also scan the whole message
    if 'plural' in msg:
        cats.update(re.findall(r'[=]?(zero|one|two|few|many|other)\s*\{', msg))
    return cats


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
        if plural and loc in TRANSLATED_LANGS:
            need = PLURAL_NEEDS.get(loc, {'other'})
            have = plural_categories(keys[key])
            missing_cats = need - have
            if missing_cats:
                failures.append(
                    f'{loc}.{key}: missing plural categories: {", ".join(sorted(missing_cats))}')
        if keys[key] == en[key] and len(en[key]) > 12 and key not in allow:
            line = f'{loc}.{key}: untranslated'
            if loc in TRANSLATED_LANGS:
                failures.append(line)
            else:
                warnings.append(line)

for failure in failures:
    print('ERROR', failure)
for warning in warnings:
    print('WARN', warning)
print(f'{len(en)} keys, {len(failures)} mismatches, {len(warnings)} untranslated')
sys.exit(1 if failures else 0)
