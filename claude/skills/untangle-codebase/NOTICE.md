# untangle-codebase — third-party skill

- Source: https://github.com/caldoai/skills (commit `d5b68dace378219890d821adb3685538e2c69b04`, 2026-11-18, file `skills/untangle-codebase/SKILL.md`)
- License: MIT (`LICENSE` preserved, copied from the repository root)
- SHA-256 of upstream SKILL.md (LF): `b4eb6b5130c38ca04532601e99d2d174cf4faa4df520b5b7ba609e8707e55761`
- SHA-256 of upstream LICENSE: `cbe11503c54a6eeecf65772e66fbbca7a37750bff9812c742b11dca47ceb539c`
- Only this skill is installed (not `prune-tests`, not the plugin marketplace file).
- Frontmatter unchanged: `disable-model-invocation: true` kept; invoke manually with `/untangle-codebase`.
- Local adaptation: one delimited block (`BEGIN/END LOCAL GUARD`) inserted right after the frontmatter. It forces audit-and-report first, forbids changing files/tests/comments/code before explicit user approval of the implementation scope, and disables global refactor by default. Removing that block restores the upstream file byte for byte.
