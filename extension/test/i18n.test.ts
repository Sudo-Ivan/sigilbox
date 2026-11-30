import { describe, it, expect } from 'vitest';
import { readFileSync, readdirSync } from 'node:fs';

const locales = readdirSync(new URL('../_locales', import.meta.url));
const en = JSON.parse(readFileSync(new URL('../_locales/en/messages.json', import.meta.url), 'utf8'));

describe('locales', () => {
  it('has all twelve locales', () => {
    for (const lang of ['en', 'es', 'fr', 'de', 'pt_BR', 'it', 'ru', 'zh_CN', 'ja', 'ko', 'ar', 'tr']) {
      expect(locales).toContain(lang);
    }
  });
  for (const lang of readdirSync(new URL('../_locales', import.meta.url))) {
    it(`${lang} has exactly the en keys and no empty messages`, () => {
      const data = JSON.parse(readFileSync(new URL(`../_locales/${lang}/messages.json`, import.meta.url), 'utf8'));
      expect(Object.keys(data).sort()).toEqual(Object.keys(en).sort());
      for (const [key, value] of Object.entries(data) as [string, { message: string }][]) {
        expect(value.message.length, `${lang}/${key}`).toBeGreaterThan(0);
      }
    });
  }
  // Messages that may stay identical to English (brand and proper names).
  const identicalAllowlist = new Set(['extName']);
  for (const lang of readdirSync(new URL('../_locales', import.meta.url))) {
    if (lang === 'en') continue;
    it(`${lang} has no untranslated messages identical to English`, () => {
      const data = JSON.parse(readFileSync(new URL(`../_locales/${lang}/messages.json`, import.meta.url), 'utf8'));
      for (const [key, value] of Object.entries(data) as [string, { message: string }][]) {
        if (identicalAllowlist.has(key)) continue;
        const enMessage = (en as Record<string, { message: string }>)[key]?.message;
        if (enMessage && enMessage.length > 12) {
          expect(value.message, `${lang}/${key}`).not.toBe(enMessage);
        }
      }
    });
  }
});
