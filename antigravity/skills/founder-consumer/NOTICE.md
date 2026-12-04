# founder-consumer — third-party skill (curated group: strategy)

- Source: https://github.com/Jakeschincariol/founder-skill (commit `fd9385b0cfe1b96bebce3898fbd506d73eff5a9d`, folder `skills/founder-consumer`)
- License: MIT, Copyright (c) 2026 Jake Schincariol (`LICENSE` preserved)
- SHA-256 of upstream SKILL.md (LF): `2f13355139a47ba1079dd7b4a16f719a4dbbf684813bb8193e33bdf85b75e1d0`
- SHA-256 of upstream LICENSE (LF): `857c8d5276809c8196b3cd7cb3300324768bfc562b2b6281b06d6865058e186c`
- Part of the curated 4-skill `strategy` selection (`founder-board`, `founder-cfo`, `founder-consumer`, `founder-plan`); overlapping marketing/brand skills from upstream intentionally omitted.
- Local adaptation: delimited `BEGIN/END LOCAL GUARD` block added after frontmatter. Upstream body and Python helper scripts untouched.

## Antigravity V2 Adaptation (CLAUDE-MASTER-SETUP)
- Removido `argument-hint` do frontmatter (exclusivo Claude Code); flags opcionais (`--quick`, `--n`, `--seed`) vem do prompt do usuario. Respeite estritamente o limite de tokens da guarda local antes de lancar multiplos `invoke_subagent`.
