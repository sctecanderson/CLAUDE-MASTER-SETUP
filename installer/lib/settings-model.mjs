// Default main-session model in Claude Code settings.json (top-level "model" key).
// Usage: node settings-model.mjs <settings.json> set <model> [--force]
//        node settings-model.mjs <settings.json> unset-if <model>
// set: writes the model only when the key is absent (a personal choice is kept unless --force).
// unset-if: removes the key only when it still holds the value this setup wrote (used by rollback).
// Preserves every other key. Exit 0 on success, 1 on invalid JSON, 2 on bad usage.
import { readFileSync, writeFileSync, existsSync } from 'node:fs';

const [file, op, model, flag] = process.argv.slice(2);
if (!file || !['set', 'unset-if'].includes(op) || !model) {
  console.error('usage: settings-model.mjs <settings.json> set|unset-if <model> [--force]');
  process.exit(2);
}
const raw = existsSync(file) ? readFileSync(file, 'utf8').replace(/^﻿/, '') : '{}';
let data;
try { data = JSON.parse(raw || '{}'); } catch (e) { console.error(`invalid JSON in ${file}: ${e.message}`); process.exit(1); }

let msg;
if (op === 'set') {
  if (data.model === model) msg = `model: already "${model}"`;
  else if (data.model !== undefined && flag !== '--force') msg = `model: kept personal "${data.model}" (use -Force to replace)`;
  else { data = { model, ...data, model }; writeFileSync(file, JSON.stringify(data, null, 2) + '\n', 'utf8'); msg = `model: set "${model}"`; }
} else if (data.model === model) {
  delete data.model; writeFileSync(file, JSON.stringify(data, null, 2) + '\n', 'utf8'); msg = `model: removed "${model}"`;
} else msg = `model: kept "${data.model ?? '(none)'}"`;
console.log(msg);
