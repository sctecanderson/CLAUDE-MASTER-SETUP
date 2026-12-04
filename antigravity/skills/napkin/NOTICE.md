# napkin — third-party skill

- Source: https://github.com/blader/napkin (commit `27fa60a895de4383b26a539136bc983155cb979c`, version 6.0.0)
- License: MIT, Copyright (c) 2026 blader (`LICENSE` preserved)
- SHA-256 of upstream SKILL.md (LF): `3a4cae73a78a6bb97e9456ee28da3e1e60f414848e71ba24941d31f229ab9602`
- SHA-256 of upstream LICENSE (LF): `311df79b86fcebfe76d3267fb4f786888b6263aa028488b1aa1e9bea3cb95836`
- Installed as SKILL.md + LICENSE only (no extra hooks, no daemon, no Claude-Mem).
- Local adaptation: delimited `BEGIN/END LOCAL GUARD` block enforcing read-only safety, no secrets/cross-client leakage, and clear boundary with `docs/CHECKPOINT.md`, `docs/DECISIONS.md`, and `docs/BRAND.md`. Upstream body untouched.

## Antigravity V2 Adaptation (CLAUDE-MASTER-SETUP)
- Added delimited `BEGIN/END ANTIGRAVITY ADAPTATION` block noting `.claude/napkin.md` / `.agents/napkin.md` interoperability and no-hooks operation.
