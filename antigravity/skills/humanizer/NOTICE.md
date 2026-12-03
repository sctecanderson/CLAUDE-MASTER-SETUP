# humanizer — third-party skill

- Source: `humanizer-main.zip` supplied by the owner (upstream: https://github.com/blader/humanizer, per its `package.json`); zip SHA-256 `70e71afdb642038349194021303858a96120ca5bd877a70347feba8353042856`. The zip is a `main` snapshot, not a tag; the skill declares `metadata.version: "4.0.0"` (CHANGELOG has an "Unreleased" section after 4.0.0).
- License: MIT, Copyright (c) 2025 Siqi Chen (`LICENSE` preserved)
- SHA-256 of upstream SKILL.md: `3013910ef5433dab12f0d2b86d9cf9e3421a253ef986518a68ef07aa29629bdc`
- SHA-256 of upstream LICENSE: `4ac4810254ab36d45419141aeb8e69bf50652cfafe5b2dab947d06d44e5cbf96`
- Only `SKILL.md` and `LICENSE` are installed (not README, CHANGELOG, AGENTS.md, package.json, `agents/openai.yaml`, `scripts/validate-package.py`).
- Local adaptations (body of the skill untouched):
  1. Frontmatter: added `disable-model-invocation: true` so it runs only when invoked manually with `/humanizer`.
  2. One delimited block (`BEGIN/END LOCAL GUARD`) after the frontmatter: when humanizing commercial text, keep selling arguments, CTAs, offers, prices, technical information, SEO keywords and brand identity; never change facts or commercial promises.
  Removing both restores the upstream SKILL.md byte for byte.

## Antigravity Phase 1 Adaptation (CLAUDE-MASTER-SETUP)
- Origem local: `claude/skills/humanizer/SKILL.md` (v4.0.0, upstream `blader/humanizer`, MIT).
- `LICENSE`, bloco `BEGIN/END LOCAL GUARD` comercial e corpo upstream preservados integralmente.
- Alterações restritas à camada Antigravity:
  1. Removido `disable-model-invocation: true` do frontmatter (campo exclusivo do Claude Code, ignorado no Antigravity) e reforçada restrição explícita `MANUAL ONLY` na `description`.
  2. Inserido bloco delimitado `BEGIN/END ANTIGRAVITY ADAPTATION` abaixo do `LOCAL GUARD`.
