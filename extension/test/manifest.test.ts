import { describe, it, expect } from 'vitest';
import { readFileSync, existsSync } from 'node:fs';

function manifest(target: 'chrome' | 'firefox') {
  const base = JSON.parse(readFileSync('src/manifest.common.json', 'utf8'));
  const specific = JSON.parse(readFileSync(`src/manifest.${target}.json`, 'utf8'));
  return { ...base, ...specific };
}

describe('manifest', () => {
  for (const target of ['chrome', 'firefox'] as const) {
    it(`${target} declares the options page the popup opens`, () => {
      const m = manifest(target);
      expect(m.options_ui).toEqual({ page: 'options/options.html', open_in_tab: true });
      expect(existsSync('src/options/options.html')).toBe(true);
    });
  }

  it('the build copies the options page to the path the manifest names', () => {
    const build = readFileSync('build.mjs', 'utf8');
    expect(build).toContain("`${outdir}/options/options.html`");
  });
});
