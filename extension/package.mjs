import { execSync } from 'node:child_process';
import { existsSync } from 'node:fs';

for (const target of ['chrome', 'firefox']) {
  if (!existsSync(`dist/${target}/manifest.json`)) {
    console.error(`dist/${target} missing, run pnpm run build first`);
    process.exit(1);
  }
  execSync(`cd dist/${target} && zip -q -r ../../sigilbox-bridge-${target}.zip . && cd ../..`);
  console.log(`sigilbox-bridge-${target}.zip`);
}
