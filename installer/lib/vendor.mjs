// Third-party folder integrity and pinned download (no clone, no code execution).
//   node vendor.mjs hash  <dir>                                  -> prints tree hash
//   node vendor.mjs fetch <owner/repo> <commit> <upstreamDir> <destDir> [expectedHash]
// Tree hash = sha256 over sorted relative paths + "\0" + content; text files are hashed with
// CRLF->LF so a Git checkout with autocrlf gives the same result. Marker/OS files are ignored.
import { readFileSync, writeFileSync, mkdirSync, readdirSync, statSync, rmSync, renameSync, existsSync } from 'node:fs';
import { join, dirname, relative, sep } from 'node:path';
import { createHash } from 'node:crypto';

const TEXT = /\.(md|txt|py|sh|ps1|mjs|js|ts|tsx|json|yaml|yml|svg|geojson|html|css|toml|gitattributes|skillignore)$/i;
const IGNORE = new Set(['.cms-managed', '.DS_Store', 'Thumbs.db', '__pycache__']);

const norm = (rel, buf) => (TEXT.test(rel) ? Buffer.from(buf.toString('latin1').replace(/\r\n/g, '\n'), 'latin1') : buf);

function hashEntries(entries) { // entries: [{rel, buf}]
  const h = createHash('sha256');
  for (const e of entries.sort((a, b) => (a.rel < b.rel ? -1 : a.rel > b.rel ? 1 : 0))) h.update(e.rel + '\0').update(norm(e.rel, e.buf));
  return h.digest('hex');
}

function walk(dir, base = dir, out = []) {
  for (const name of readdirSync(dir)) {
    if (IGNORE.has(name)) continue;
    const p = join(dir, name);
    if (statSync(p).isDirectory()) walk(p, base, out);
    else out.push({ rel: relative(base, p).split(sep).join('/'), buf: readFileSync(p) });
  }
  return out;
}

async function get(url, asJson) {
  const res = await fetch(url, { headers: { 'User-Agent': 'claude-master-setup' } });
  if (!res.ok) throw new Error(`HTTP ${res.status} for ${url}`);
  return asJson ? res.json() : Buffer.from(await res.arrayBuffer());
}

const [cmd, ...a] = process.argv.slice(2);
try {
  if (cmd === 'hash') {
    if (!existsSync(a[0])) throw new Error(`missing dir ${a[0]}`);
    console.log(hashEntries(walk(a[0])));
  } else if (cmd === 'fetch') {
    const [repo, commit, upstream, dest, expected] = a;
    const tree = (await get(`https://api.github.com/repos/${repo}/git/trees/${commit}?recursive=1`, true)).tree;
    const prefix = upstream.replace(/\/?$/, '/');
    const files = tree.filter(x => x.type === 'blob' && x.path.startsWith(prefix));
    if (!files.length) throw new Error(`no files under ${upstream} at ${commit}`);
    const entries = [];
    for (const f of files) entries.push({ rel: f.path.slice(prefix.length), buf: await get(`https://raw.githubusercontent.com/${repo}/${commit}/${f.path}`) });
    const got = hashEntries(entries);
    if (expected && got !== expected) throw new Error(`tree hash mismatch for ${upstream}: ${got}`);
    const tmp = `${dest}.partial`;
    rmSync(tmp, { recursive: true, force: true });
    for (const e of entries) { const o = join(tmp, e.rel); mkdirSync(dirname(o), { recursive: true }); writeFileSync(o, e.buf); }
    rmSync(dest, { recursive: true, force: true });
    mkdirSync(dirname(dest), { recursive: true });
    renameSync(tmp, dest);
    console.log(`${upstream} -> ${dest} (${entries.length} files, ${got})`);
  } else {
    throw new Error('usage: vendor.mjs hash <dir> | fetch <repo> <commit> <upstreamDir> <destDir> [expectedHash]');
  }
} catch (e) { console.error(`vendor: ${e.message}`); process.exit(1); }
