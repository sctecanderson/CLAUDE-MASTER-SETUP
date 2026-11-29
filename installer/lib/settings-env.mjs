// Merge or remove keys in the "env" block of Claude Code settings.json.
// Usage: node settings-env.mjs <settings.json> set|unset <KEY=VALUE|KEY>...
// Preserves every other key (hooks, permissions, theme...). Never prints values.
import { readFileSync, writeFileSync, existsSync } from 'node:fs';

const [file, op, ...pairs] = process.argv.slice(2);
if (!file || !['set', 'unset'].includes(op)) {
  console.error('usage: settings-env.mjs <settings.json> set|unset KEY[=VALUE]...');
  process.exit(2);
}
const raw = existsSync(file) ? readFileSync(file, 'utf8').replace(/^﻿/, '') : '{}';
let data;
try { data = JSON.parse(raw || '{}'); } catch (e) { console.error(`invalid JSON in ${file}: ${e.message}`); process.exit(1); }
data.env ??= {};
let changed = 0;
for (const p of pairs) {
  const i = p.indexOf('=');
  const k = i < 0 ? p : p.slice(0, i);
  if (op === 'set') { const v = p.slice(i + 1); if (data.env[k] !== v) { data.env[k] = v; changed++; } }
  else if (k in data.env) { delete data.env[k]; changed++; }
}
if (op === 'unset' && Object.keys(data.env).length === 0) delete data.env;
if (changed) writeFileSync(file, JSON.stringify(data, null, 2) + '\n', 'utf8');
console.log(`settings env: ${changed} change(s) in ${file}`);
