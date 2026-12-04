# Third-party notices

Conteúdo de terceiros **versionado** neste repositório, sem modificações (exceto as duas skills marcadas "com adaptação local", cujo bloco extra é delimitado e reversível) e conferido por hash (`manifest.json` → `treeSha256`):

| Componente | Origem (commit) | Licença | Arquivos de licença / créditos |
|---|---|---|---|
| `frontend-design`, `webapp-testing`, `canvas-design` | anthropics/skills (`e4bb5d9`) | Apache-2.0 | `LICENSE.txt` em cada pasta |
| Fontes do `canvas-design` | autores listados em cada `*-OFL.txt` | SIL Open Font License 1.1 | `claude/skills/canvas-design/canvas-fonts/*-OFL.txt` |
| `vercel-react-best-practices` | vercel-labs/agent-skills (`5a37a63`) | MIT (declarada no frontmatter do `SKILL.md`; o repositório não tem LICENSE) | frontmatter `license: MIT` |
| `copywriting`, `product-marketing`, `ad-creative`, `video`, `social`, `cro`, `seo-audit` | coreyhaines31/marketingskills (`2bf95ed`) | MIT | LICENSE do repositório de origem |
| `caveman` (só o SKILL.md) | JuliusBrussee/caveman (`v5.0.0`) | Apache-2.0 / MIT. "Caveman" é marca de Julius Brussee | `claude/skills/caveman/NOTICE.md` |
| `untangle-codebase` | caldoai/skills (`d5b68da`) | MIT | `claude/skills/untangle-codebase/LICENSE` e `NOTICE.md`. **Com adaptação local** (bloco de guarda delimitado; o resto é o original) |
| `humanizer` (só SKILL.md e LICENSE) | blader/humanizer v4.0.0, via `humanizer-main.zip` fornecido | MIT © 2025 Siqi Chen | `claude/skills/humanizer/LICENSE` e `NOTICE.md`. **Com adaptação local** (`disable-model-invocation: true` e bloco de guarda delimitado; o corpo é o original) |
| Plugin `watch` | bradautomates/claude-video (`03ceb42`, v0.3.2) | MIT © 2026 Bradley Bonanno | `claude/plugins/claude-video/LICENSE` |
| `napkin` (só SKILL.md e LICENSE) | blader/napkin (`27fa60a`, v6.0.0) | MIT © 2026 blader | `claude/skills/napkin/LICENSE` e `NOTICE.md`. **Com adaptação local** (bloco `LOCAL GUARD` delimitado, sem hooks; corpo original intacto) |
| `ponytail-review` e `ponytail` (só SKILL.md e LICENSE) | DietrichGebert/ponytail (`ebd8654`) | MIT © 2026 DietrichGebert | `LICENSE` e `NOTICE.md` em cada pasta. Sem plugin, hooks Node.js ou statusline. `ponytail` com adaptação local (`disable-model-invocation: true`, `MANUAL ONLY` + bloco `LOCAL GUARD`) |
| Template neutro `templates/project-memory/DESIGN.md` | Inspirado no formato `DESIGN.md` (Google Stitch / `VoltAgent/awesome-design-md`@`dd50aa8`) | MIT (estrutura de referência) | Template 100% neutro; nenhuma marca, logo ou token de terceiros redistribuído; subordinado a `docs/BRAND.md` |
| `founder-board`, `founder-cfo`, `founder-consumer`, `founder-plan` | Jakeschincariol/founder-skill (`fd9385b`) | MIT © 2026 Jake Schincariol | `LICENSE` e `NOTICE.md` em cada pasta (seleção curada de 4 skills; scripts Python stdlib preservados; bloco `LOCAL GUARD` delimitado) |

**Não versionados** (o instalador baixa do commit fixado e confere o hash):

| Componente | Origem (commit) | Situação |
|---|---|---|
| `web-design-guidelines` | vercel-labs/agent-skills (`5a37a63`) | MIT declarada no README do repositório (sem arquivo LICENSE); instalada por padrão |
| `remotion-best-practices` | remotion-dev/skills (`a3f4098`) | sem licença nem termos declarados: **opcional, desabilitada por padrão**, só com autorização do usuário |

**Ferramentas instaladas pelo winget** (não redistribuídas aqui): Claude Code (Anthropic), Git, Node.js, Python, FFmpeg (build gyan.dev), yt-dlp, Deno, RTK (Apache-2.0 + rtk-engine BUSL-1.1), ripgrep. Cada uma mantém sua licença.

**Remotion (por projeto, não instalado globalmente):** gratuito para pessoas físicas e empresas de até 3 pessoas. Empresas maiores precisam de Company License (Creators: US$ 25/mês por assento; Automators: por render, mínimo de US$ 100/mês). Fonte: remotion.dev/docs/license/pricing (consultado em 2026-11-29).
