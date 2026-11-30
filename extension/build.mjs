// Builds dist/chrome and dist/firefox: esbuild bundles plus the merged
// manifest, icons, popup/options html/css, and _locales.
import { build } from 'esbuild';
import { cpSync, mkdirSync, readFileSync, writeFileSync, rmSync } from 'node:fs';

const targets = process.argv[2] ? [process.argv[2]] : ['chrome', 'firefox'];

const entries = {
  'background': 'src/background.ts',
  'content/fill': 'src/content/fill.ts',
  'content/suggest': 'src/content/suggest.ts',
  'popup/popup': 'src/popup/popup.ts',
  'options/options': 'src/options/options.ts',
};

for (const target of targets) {
  const outdir = `dist/${target}`;
  rmSync(outdir, { recursive: true, force: true });
  mkdirSync(outdir, { recursive: true });
  for (const [out, entry] of Object.entries(entries)) {
    const isServiceWorker = target === 'chrome' && out === 'background';
    await build({
      entryPoints: [entry],
      outfile: `${outdir}/${out}.js`,
      bundle: true,
      format: isServiceWorker ? 'iife' : 'esm',
      target: 'es2022',
      platform: 'browser',
      sourcemap: false,
      minify: false,
      logLevel: 'warning',
    });
  }
  const base = JSON.parse(readFileSync('src/manifest.common.json', 'utf8'));
  const specific = JSON.parse(readFileSync(`src/manifest.${target}.json`, 'utf8'));
  writeFileSync(`${outdir}/manifest.json`, JSON.stringify({ ...base, ...specific }, null, 2) + '\n');
  cpSync('src/icons', `${outdir}/icons`, { recursive: true });
  cpSync('src/popup/popup.html', `${outdir}/popup/popup.html`);
  cpSync('src/popup/popup.css', `${outdir}/popup/popup.css`);
  cpSync('src/options/options.html', `${outdir}/options/options.html`);
  mkdirSync(`${outdir}/options`, { recursive: true });
  cpSync('src/popup/popup.css', `${outdir}/options/options.css`);
  cpSync('_locales', `${outdir}/_locales`, { recursive: true });
  console.log(`built ${outdir}`);
}

// Node interop bundle for the Dart interop test.
mkdirSync('dist/node', { recursive: true });
await build({
  entryPoints: ['test/interop/interop.ts'],
  outfile: 'dist/node/interop.mjs',
  bundle: true,
  format: 'esm',
  target: 'node22',
  platform: 'node',
  external: ['ws'],
  logLevel: 'warning',
});
console.log('built dist/node/interop.mjs');
