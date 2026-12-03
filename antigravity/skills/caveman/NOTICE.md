# caveman — third-party skill

- Source: https://github.com/JuliusBrussee/caveman (tag `v5.0.0`, file `skills/caveman/SKILL.md`)
- License: Apache-2.0 (also MIT). "Caveman" name/logo are trademarks of Julius Brussee.
- SHA-256 of vendored SKILL.md: `415d43518f2b1a9498c15a445d4657117b129ee5e81b19454ce348439cc6672b`
- Vendored unmodified. Only the skill is installed: no plugin, hooks, statusline, CLI, proxy, MCP or telemetry.
- Not auto-activated: invoke with `/caveman`; turn off with "stop caveman" / "normal mode".
- `/caveman ultra` and `/caveman wenyan` refer to `ultracave`/`megacave` skills, intentionally NOT installed (moderate intensity only).

## Antigravity Phase 1 Adaptation (CLAUDE-MASTER-SETUP)
- Origem local: `claude/skills/caveman/SKILL.md` (v5.0.0, upstream `JuliusBrussee/caveman`, Apache-2.0 / MIT).
- Corpo upstream preservado integralmente.
- Alterações restritas à camada Antigravity:
  1. `description` restringida para ativação estritamente manual (`MANUAL ONLY`), removendo gatilhos genéricos (`"be brief"`, `"less tokens"`) que poderiam acionar a skill automaticamente.
  2. Inserido bloco delimitado `BEGIN/END ANTIGRAVITY ADAPTATION` documentando ativação manual, ausência de hooks e aliases intencionalmente não instalados.
