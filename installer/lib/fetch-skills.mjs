// Vendor selected skill folders from GitHub at a pinned commit (no clone, no code execution).
// Usage: node fetch-skills.mjs <tree.json> <owner/repo> <sha> <destRoot> <skill>...
// tree.json = output of GET /repos/{owner}/{repo}/git/trees/{sha}?recursive=1
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { createHash } from 'node:crypto';

const [treeFile, repo, sha, destRoot, ...skills] = process.argv.slice(2);
const tree = JSON.parse(readFileSync(treeFile, 'utf8')).tree;
for (const s of skills) {
  const prefix = `skills/${s}/`;
  const files = tree.filter(x => x.type === 'blob' && x.path.startsWith(prefix));
  if (!files.length) { console.error(`missing: ${s}`); process.exitCode = 1; continue; }
  const h = createHash('sha256');
  for (const f of files.sort((a, b) => a.path.localeCompare(b.path))) {
    const res = await fetch(`https://raw.githubusercontent.com/${repo}/${sha}/${f.path}`);
    if (!res.ok) throw new Error(`${res.status} ${f.path}`);
    const buf = Buffer.from(await res.arrayBuffer());
    const out = join(destRoot, s, f.path.slice(prefix.length));
    mkdirSync(dirname(out), { recursive: true });
    writeFileSync(out, buf);
    h.update(f.path.slice(prefix.length) + '\0').update(buf);
  }
  console.log(`${s}\t${files.length} files\ttreehash ${h.digest('hex')}`);
}
