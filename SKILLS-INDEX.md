# SKILLS-INDEX

Todas as skills ficam em `%USERPROFILE%\.claude\skills\<nome>` e são ativadas pela **descoberta nativa** do Claude Code. O modelo lê só o `description` de cada uma e carrega o corpo quando a tarefa combina; também dá para chamar com `/<nome>`. Não há roteador nem agente extra. Instalação e verificação: `installer\install.ps1` / `installer\doctor.ps1` (hash da pasta inteira conferido para tudo de terceiros).

Legenda de origem: **A** = anthropics/skills@`e4bb5d9` (Apache-2.0) · **V** = vercel-labs/agent-skills@`5a37a63` · **R** = remotion-dev/skills@`a3f4098` · **M** = coreyhaines31/marketingskills@`2bf95ed` (MIT) · **C** = JuliusBrussee/caveman@v5.0.0 · **L** = própria (local) · **H** = blader/humanizer v4.0.0 (MIT, zip fornecido) · **U** = caldoai/skills@`d5b68da` (MIT) · **N** = blader/napkin@`27fa60a` v6.0.0 (MIT) · **P** = DietrichGebert/ponytail@`ebd8654` (MIT) · **F** = Jakeschincariol/founder-skill@`fd9385b` (MIT).

## Núcleo (grupo `core`)
| Skill | Versão | Fonte | Finalidade | Ativação |
|---|---|---|---|---|
| `token-discipline` | 1 | L | Modos ECO / BALANCED (padrão) / QUALITY | `/token-discipline eco\|balanced\|quality\|status`, "modo eco" |
| `caveman` | 5.0.0 | C | Respostas curtas (nível moderado) | só manual: `/caveman`; "stop caveman" desliga |
| `humanizer` | 4.0.0 | H (MIT; adaptação local: manual + guarda de texto comercial) | Remove marcas de texto "de IA" sem mudar o conteúdo | só manual: `/humanizer`. Em texto comercial preserva argumentos de venda, CTAs, ofertas, preços, dados técnicos, SEO e marca |
| `napkin` | 6.0.0 | N (MIT; só `SKILL.md`, sem hooks + guarda de segurança/fronteira) | Runbook vivo por repositório (`.claude/napkin.md`) para gotchas recorrentes, correções e diretivas operacionais (máx. 10 itens/categoria) | automática por projeto (nunca grava segredos nem cria arquivo em auditorias read-only) |
| `ponytail` | upstream | P (MIT; só `SKILL.md`, sem plugin/hooks/statusline + `MANUAL ONLY`) | Modo "lazy senior dev" (menor mudança completa, YAGNI, stdlib primeiro, sem cortar segurança/validação/testes) | só manual (opcional): `/ponytail [lite\|full\|ultra\|off]`; "stop ponytail" desliga |

## Web e design (grupo `web`)
| Skill | Versão | Fonte | Finalidade | Ativação |
|---|---|---|---|---|
| `frontend-design` | upstream | A | Direção estética de UI, tipografia, evitar visual genérico | criar ou remodelar interfaces |
| `webapp-testing` | upstream | A | Testar apps locais com Playwright (Python): screenshots, logs | testar/depurar frontend local. **Requer** Playwright em venv do projeto |
| `canvas-design` | upstream | A | Arte estática em PNG/PDF (pôsteres, peças) com fontes OFL incluídas | "crie um pôster/peça/arte" |
| `vercel-react-best-practices` | 1.0.0 | V (MIT) | Performance em React/Next.js (regras por categoria) | escrever/revisar código React/Next |
| `web-design-guidelines` | 1.1.0 | V (MIT declarada no README; sem arquivo LICENSE: baixada na instalação, não versionada) | Revisão de UI contra as Web Interface Guidelines (regras embutidas em `references/command.md`, fixadas no commit `434b7f9` de vercel-labs/web-interface-guidelines; sem rede) | "revise minha UI", "acessibilidade", "audite o design" |
| `web-motion-design` | 1 | L | GSAP/ScrollTrigger, Motion, CSS/View Transitions, Three.js/R3F, parallax, reduced-motion | criar ou revisar animação web |
| `ecommerce-premium` | 1 | L | Catálogo, hover, galeria, ficha técnica, variações, GLB/3D, checkout, SEO, CRO | lojas, PDP, checkout |
| `untangle-codebase` | upstream | U (MIT; adaptação local: guarda de segurança) | Auditoria de acoplamento do código e plano de refatoração | só manual: `/untangle-codebase [área]`. Começa por auditoria e relatório; nada é alterado sem aprovação explícita do escopo; sem refatoração global por padrão |
| `ponytail-review` | upstream | P (MIT; só `SKILL.md`, somente leitura) | Revisão de qualidade e simplicidade de diffs/commits/PRs (bug, risco, escala, teste ausente, performance, lean/YAGNI); não altera código | "revise esse diff", "code review", `/ponytail-review` |

## Vídeo (grupo `video`)
| Skill | Versão | Fonte | Finalidade | Ativação |
|---|---|---|---|---|
| `remotion-best-practices` | 4.0.547 | R (**opcional, desabilitada**: sem termos de uso declarados; habilitar só com autorização) | Roteador oficial de práticas Remotion (animação, legendas, áudio, render, mapas, 3D) | código Remotion |
| `video-marketing-studio` | 1 | L | Briefing → roteiro → storyboard → templates parametrizados → render; FFmpeg; proxies e contact sheets | produzir/editar/renderizar vídeo |

## Marketing (grupo `marketing`)
| Skill | Versão | Fonte | Finalidade | Ativação |
|---|---|---|---|---|
| `product-marketing` | 2.2.3 | M | Contexto de produto/ICP/posicionamento em `.agents/product-marketing.md` (lido pelas demais) | início de projeto de marketing, posicionamento |
| `copywriting` | 2.3.6 | M | Copy de páginas: home, landing, pricing, features | escrever/reescrever copy de página |
| `ad-creative` | 2.13.5 | M | Criativos de anúncio: headlines, textos, variações (Google, Meta, LinkedIn, TikTok) | criar/avaliar anúncios |
| `video` | 2.4.7 | M | Escolher a abordagem de vídeo (gravação, avatar, IA, programático) | "que tipo de vídeo fazer", estratégia |
| `social` | 2.6.1 | M | Conteúdo orgânico, roteiros curtos, calendários | posts, Reels/Shorts orgânicos |
| `cro` | 2.0.6 | M | Conversão de landing/pricing/forms | "por que a página não converte" |
| `seo-audit` | 2.2.10 | M | Auditoria SEO técnica e on-page, Core Web Vitals, SEO local | diagnóstico de SEO |

## Estratégia (grupo opcional `strategy` — habilitado no perfil `home`, opcional no `work`)
| Skill | Versão | Fonte | Finalidade | Ativação |
|---|---|---|---|---|
| `founder-board` | upstream | F (MIT; curada + guarda de isolamento) | Board de 3 lentes (Offers, Monopoly, Product) para pressionar e pontuar ideias de negócio | "testar minha ideia de negócio", `/founder-board` |
| `founder-cfo` | upstream | F (MIT; curada + `unit_economics.py` stdlib) | Unit economics, margem real, ponto de equilíbrio, mês a mês do ano 1 e sensibilidade | "fazer os números", "unit economics", `/founder-cfo` |
| `founder-consumer` | upstream | F (MIT; curada + `panel.py` stdlib + guarda `--quick`) | Painel simulado de compradores (padrão local `--quick` = 20 personas; `--n 100` só com confirmação explícita de tokens) | "validar demanda", "simular compradores", `/founder-consumer` |
| `founder-plan` | upstream | F (MIT; curada + `compile.py` stdlib) | Compila os artefatos de `founder/` em plano de negócio + resumo executivo + veredito calculado | "escrever plano de negócio", `/founder-plan` |

## Removidas
| Skill | Motivo |
|---|---|
| `brand-guidelines` (Anthropic) | aplica só a marca da Anthropic; cada projeto usa seu próprio `docs/BRAND.md` (fase 06) |

## Fornecidas por outro meio (não duplicadas)
| Skill | Origem | Motivo |
|---|---|---|
| `skill-creator` | sincronizada pela conta claude.ai (`anthropic-skills:skill-creator`) | já disponível; cópia local criaria duplicata |

## Dependências por projeto (nunca globais)
`gsap`, `motion`, `three`, `@react-three/fiber`, `@react-three/drei`, `@google/model-viewer`, `remotion` + `@remotion/cli` (validado 4.0.547 no Node 26.13.1), `playwright` (Python, venv). FFmpeg é global (winget, escopo de usuário).

## Memória de projeto
Templates em `templates/project-memory/` (`CLAUDE.md`, `PROJECT-MAP.md`, `CHECKPOINT.md`, `DECISIONS.md`, `BRAND.md`, `DESIGN.md` neutro subordinado a `BRAND.md`, `ASSETS-INDEX.md`). Runbook vivo complementar: `.claude/napkin.md` (skill `napkin`). Para aplicar num projeto, nunca sobrescreve nada: `installer\new-project-memory.ps1 -Path <projeto> [-DryRun]`.

## Plugins (grupo `video`, perfis home e work)
| Plugin | Versão | Fonte | Finalidade | Ativação |
|---|---|---|---|---|
| `watch` (skill `/watch`) | 0.3.2 | bradautomates/claude-video@`03ceb42` (MIT), vendorizado em `claude/plugins/claude-video` e instalado de marketplace local fixado (atualização só via `update.ps1` após revisão) | Analisar vídeos (arquivo ou URL): frames com timestamp + legendas. Referências visuais, animações de sites, transições, anúncios, motion | só em tarefas de análise de vídeo. Padrão `--max-frames 30 --resolution 512`; resolução maior só para ler texto |

Configuração (`%USERPROFILE%\.config\watch\.env`, gerida por `claude/plugins/watch.env`): engine `local`, detail `efficient`, transcrição `none` (só legendas existentes; sem fallback para API), sem cookies de navegador, sem chaves. WhisperX não instalado. Dependências: FFmpeg, yt-dlp e Deno (YouTube) via winget por usuário. Integrado em `web-motion-design` (§6), `video-marketing-studio` (§6) e no CLAUDE.md global (vale também para marketing e `remotion-best-practices`, que não foi editada porque é de terceiros e tem hash conferido). Limitação: legenda embutida em arquivo local não é lida; extrair com `ffmpeg -map 0:s:0 subs.srt`.
