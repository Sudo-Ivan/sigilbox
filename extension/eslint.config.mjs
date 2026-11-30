import globals from 'globals';
import js from '@eslint/js';
import ts from 'typescript-eslint';

export default ts.config(
  { files: ['**/*.mjs'], languageOptions: { globals: { ...globals.node } } },
  js.configs.recommended,
  ...ts.configs.strict,
  {
    ignores: ['dist/**', 'node_modules/**', 'src/crypto/wordlist.ts'],
  },
  {
    rules: {
      '@typescript-eslint/no-explicit-any': 'off',
      '@typescript-eslint/no-non-null-assertion': 'off',
      '@typescript-eslint/no-unused-vars': ['error', { argsIgnorePattern: '^_' }],
      'no-empty': ['error', { allowEmptyCatch: true }],
    },
  },
);
