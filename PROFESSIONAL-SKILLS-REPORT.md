# PROFESSIONAL-SKILLS-REPORT — Fase 04

- **Data:** 2026-11-29 · **Modo:** BALANCED · **Claude Code:** 2.1.332 · **Node:** 26.13.1 · **Perfil aplicado:** `home`
- **Escopo respeitado:** nenhum repositório clonado (API de árvores do GitHub + downloads de arquivos fixados por commit), nenhum projeto do usuário aberto ou modificado, nada publicado, nenhum serviço pago, nenhuma biblioteca de web/vídeo instalada globalmente, nenhum modelo de IA local.

## 1. Resultado
**19 skills instaladas:** 2 de núcleo (fase 03) + 4 Anthropic + 2 Vercel + 1 Remotion + 7 de marketing + 3 próprias. Todas apareceram na descoberta nativa do Claude Code logo após a cópia. Lista completa, versões, fontes e ativação: `SKILLS-INDEX.md`.

| Pedido | Nome oficial confirmado | Decisão |
|---|---|---|
| frontend-design, webapp-testing, canvas-design, brand-guidelines | iguais (`anthropics/skills/skills/*`) | instaladas |
| skill-creator | `skill-creator` | **não instalada**: já vem sincronizada pela conta claude.ai (`anthropic-skills:skill-creator`); seria duplicata |
| vercel-react-best-practices | pasta `react-best-practices`, frontmatter `name: vercel-react-best-practices` | instalada com o nome do frontmatter |
| web-design-guidelines | `web-design-guidelines` (vercel-labs/agent-skills) | instalada. O repositório `web-interface-guidelines` não tem skill própria: é a fonte das regras, já embutidas na skill |
| remotion-best-practices | igual (roteador oficial com sub-referências) | instalada. As outras 13 skills do repositório Remotion não foram instaladas |
| Copywriting / posicionamento / ad creative / video / social / page CRO / SEO / landing pages | `copywriting`, `product-marketing`, `ad-creative`, `video`, `social`, `cro`, `seo-audit` | instaladas (7 de 53). Landing pages são cobertas por `cro` + `copywriting`; não existe skill `landing-page` |
| web-motion-design | sem equivalente nos repositórios | **criada** |
| video-marketing-studio | `video` (marketing) cobre estratégia; `remotion-best-practices` cobre a API. Faltava a produção | **criada**, complementar e com referências cruzadas |
| ecommerce-premium | sem equivalente | **criada**, com regra de isolamento de marca (dados de cada cliente só no próprio projeto) |

## 2. Auditoria das skills de terceiros
- Download fixado por commit (`installer/lib/fetch-skills.mjs`). O SHA-256 de cada `SKILL.md` foi registrado no `manifest.json` e é conferido pelo instalador e pelo doctor.
- Varredura de comandos: nenhum `curl | sh`, `iex` ou instalador remoto. Há só links de documentação e comandos `npx remotion` locais ao projeto.
- `webapp-testing` contém scripts Python (Playwright) que só rodam quando a skill é usada; o Playwright não está instalado (dependência por venv do projeto).
- `ad-creative` e `video` mencionam ferramentas pagas ou de terceiros (Veo, Sora, HeyGen, ElevenLabs, Supermetrics, MCP gateways). Nada foi instalado. O `video-marketing-studio` instrui a não presumir acesso a geradores de IA.
- `canvas-design` traz 54 fontes TTF (OFL) — 5,4 MB do total de 7,7 MB das skills.

## 3. Remotion — compatibilidade e licença
- **Compatibilidade testada** num diretório descartável do scratchpad (apagado depois, ~250 MB): `remotion@4.0.547` + `@remotion/cli` no Node 26.13.1 → `npx remotion versions` ok, still PNG renderizado e clipe H.264 640×360 de 10 frames conferido com `ffprobe`. Sem instalação global.
- **Licença (remotion.dev/docs/license/pricing):** grátis para pessoas físicas e empresas de **até 3 pessoas**, com uso comercial ilimitado. Acima disso é obrigatória a **Company License** ("Creators" US$ 25/mês por assento; "Automators" por render, mínimo US$ 100/mês). ⚠️ **No PC do trabalho, confirme o porte da empresa antes de usar Remotion comercialmente.** O FFmpeg continua disponível como alternativa sem esse custo.

## 4. Memória operacional
`templates/project-memory/`: `CLAUDE.md` (21 linhas, com uma tabela "ler sob demanda" — nada importado com `@`), `PROJECT-MAP.md`, `CHECKPOINT.md` (sobrescrito, não acumula), `DECISIONS.md`, `BRAND.md`, `ASSETS-INDEX.md` — 100 linhas no total. O `BRAND.md` integra com o `.agents/product-marketing.md` usado pelas skills de marketing. Aplicação: `installer\new-project-memory.ps1 -Path <projeto> -DryRun` (nunca sobrescreve). Não foi executado em nenhum projeto.

## 5. Portabilidade
- `manifest.json` v0.4.0: grupos de skills (`core`, `web`, `video`, `marketing`), hashes, commits e licenças das fontes, dependências que são só de projeto, `userAlternative` para pacotes de máquina.
- **Perfil `work` corrigido:** agora inclui FFmpeg, Remotion (por projeto), todas as skills de web, vídeo e marketing. Sem admin: Git usa instalador por usuário e o Node usa `Schniz.fnm` (`fnm install --lts`). Verifiquei no winget: o Node MSI não tem instalador por usuário; Git e fnm têm.
- `install.ps1`: novos `-PlanAll` (dry-run como se a máquina estivesse vazia) e `-Force`. Ele **não sobrescreve skills que não foram instaladas por ele** (marcador `.cms-managed` ou conteúdo idêntico).
- `rollback.ps1`: lê as skills do manifest. Remove só as que são do setup e preserva skills do usuário, mesmo com índices de backup antigos.
- `doctor.ps1`: confere se o nome no frontmatter bate com o nome da pasta, o hash e se há conflito com as skills sincronizadas da conta.
- `CLAUDE.md` global: ganhou a seção "Projetos e marcas" (BRAND.md por projeto, memória sob demanda, dependências locais, aviso do `brand-guidelines`) e tem 2,7 KB.

## 6. Validação (só testes essenciais)
| Teste | Resultado |
|---|---|
| Descoberta nativa das 17 skills novas | ✅ todas listadas pela sessão |
| `install.ps1 -DryRun -PlanAll` — home | ✅ 6 pacotes winget + 19 skills |
| `install.ps1 -DryRun -PlanAll` — work | ✅ Git `--scope user`, fnm + `fnm install --lts`, FFmpeg, RTK, ripgrep, 19 skills |
| Instalação real + `doctor.ps1` | ✅ 0 falhas (hashes, frontmatter, hook RTK único, telemetria off, sem conflitos ou proxy) |
| RTK após as mudanças | ✅ hook reescrevendo ao vivo (`git status` compacto), sem permissão automática |
| Backup + rollback real (para o backup pré-instalação) + reinstalação | ✅ 17 skills removidas, configurações restauradas, **skill do usuário preservada**; reinstalado com 0 falhas |
| Compatibilidade de dependências | ✅ Remotion 4.0.547 no Node 26; FFmpeg 9.1; scripts `.ps1` em ASCII (PowerShell 5.1) |
| Varredura de segredos no repositório | ✅ nenhuma chave ou token. Removi o nome da máquina e o caminho pessoal do `ENVIRONMENT-REPORT.md`. Os únicos e-mails encontrados são créditos públicos de autores de fontes OFL |

## 7. Pendências e riscos
- **Licenças:** `remotion-dev/skills` e o `web-design-guidelines` da Vercel não declaram licença. Para uso pessoal está ok. **Antes de publicar o repositório (mesmo privado)**, decidir se essas pastas continuam no Git ou se passam a ser baixadas na instalação (o `fetch-skills.mjs` já suporta isso).
- `brand-guidelines` é a marca da Anthropic. Se não for útil, remova com `Remove-Item -Recurse $env:USERPROFILE\.claude\skills\brand-guidelines` e tire do `manifest.json`.
- `webapp-testing` só funciona com Playwright num venv do projeto (`pip install playwright; python -m playwright install chromium`).
- No perfil `work`, o fnm exige adicionar `fnm env ... | Invoke-Expression` ao `$PROFILE` manualmente. O instalador não altera perfis de shell.
- O perfil `work` foi validado só em dry-run (sem acesso ao PC do trabalho).
- 19 skills acrescentam suas descrições ao contexto de cada sessão (custo pequeno e fixo; o corpo só carrega sob demanda).

## 8. Rollback
```powershell
# Desfaz só a fase 04 (volta ao estado após a fase 03):
powershell -ExecutionPolicy Bypass -File installer\rollback.ps1 -Backup "$env:USERPROFILE\.claude-backups\20261129-171935-pre-install-home"
# Estado original anterior à fase 03:
powershell -ExecutionPolicy Bypass -File installer\rollback.ps1 -Backup "$env:USERPROFILE\.claude-backups\20261129-165644-original-pre-phase03"
```
Use `-DryRun` para ver o que será feito. Skills que não foram instaladas pelo setup nunca são apagadas.
