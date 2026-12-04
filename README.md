# CLAUDE-MASTER-SETUP

Ambiente portátil do Claude Code para Windows (PowerShell 5.1+), com perfis **home** e **work**. Ele traz economia de tokens (RTK + regras), 26 skills no perfil `home` (22 no `work` + grupo opcional `strategy` com 4 skills, além de 1 opcional desabilitada), o plugin Watch para análise de vídeo, templates de memória por projeto e integração isolada para Google Antigravity (`antigravity/`). O repositório não contém credenciais, históricos nem caminhos pessoais. Comandos do dia a dia: `QUICK-START.md`.

## 1. Instalar em outro computador
1. Pré-requisito: **winget** (App Installer da Microsoft Store). Se não tiver Git, instale com `winget install --id Git.Git --scope user`.
2. Copie ou clone esta pasta para, por exemplo, `%USERPROFILE%\CLAUDE-MASTER-SETUP`.
3. Revise o plano e depois instale:
```powershell
cd $env:USERPROFILE\CLAUDE-MASTER-SETUP
powershell -ExecutionPolicy Bypass -File installer\install.ps1 -Profile work -DryRun   # plano, nada é gravado
powershell -ExecutionPolicy Bypass -File installer\install.ps1 -Profile work           # ou -Profile home
```
- **home:** admin disponível. **work:** sem admin, então o Git e o Claude Code são instalados por usuário e o Node via `fnm`, com a pasta adicionada ao PATH do usuário.
- O que já existe no PATH não é reinstalado: o instalador só confere a versão mínima.
- Antes de gravar qualquer coisa, ele faz backup em `%USERPROFILE%\.claude-backups\<data>`.
- Não sobrescreve skills nem a configuração do Watch criadas por você, a menos que você use `-Force`.
- `web-design-guidelines` (MIT declarada no README da Vercel) é **baixada na instalação** no commit fixado, com hash conferido. `remotion-best-practices` não tem termos de uso declarados: fica **opcional e desabilitada**. Para habilitar após autorizar: `install.ps1 -IncludeOptional remotion-best-practices` ou `"optionalSkills": ["remotion-best-practices"]` no perfil.
- Se faltar uma dependência obrigatória (ou a versão for antiga), a instalação para com **exit 2** antes de alterar qualquer configuração.
- Ao terminar, **reinicie o Claude Code**.

## 2. Atualizar
```powershell
powershell -ExecutionPolicy Bypass -File installer\update.ps1 -Profile home            # reaplica as configs do repositório
powershell -ExecutionPolicy Bypass -File installer\update.ps1 -Profile home -Packages  # + winget upgrade dos pacotes do manifest
```
O plugin Watch **não se atualiza sozinho**: ele vem do marketplace local `claude/plugins/claude-video`, fixado no commit auditado. Para mudar de versão, siga o procedimento no cabeçalho do `update.ps1` (baixar, revisar o diff, atualizar o hash no manifest).

## 3. Diagnóstico, backup e rollback
```powershell
powershell -ExecutionPolicy Bypass -File installer\doctor.ps1 -Profile home        # somente leitura; exit = nº de falhas
powershell -ExecutionPolicy Bypass -File installer\backup.ps1                       # backup manual
powershell -ExecutionPolicy Bypass -File installer\rollback.ps1 -DryRun             # mostra o que voltaria (último backup)
powershell -ExecutionPolicy Bypass -File installer\rollback.ps1 -Backup "<pasta>"   # restaura; -UninstallRtk remove o binário
```
O rollback é cirúrgico: cria um backup do estado atual e desfaz só o que o setup adicionou (hook RTK, variável de env, plugin e marketplace, bloco gerenciado do CLAUDE.md, skills e subagentes gerenciados, modelo padrão gravado pelo setup). Ele não sobrescreve o `settings.json` nem o `CLAUDE.md` inteiros e não toca em credenciais, outros marketplaces, filtros do RTK ou configuração pessoal do Watch.

## 4. Skills (ativação automática)
O Claude Code escolhe a skill pela descrição. Também dá para chamar com `/nome`. Lista completa em `SKILLS-INDEX.md`:
- **Núcleo:** `token-discipline`, `napkin` (runbook `.claude/napkin.md`), além das manuais `caveman` (`/caveman`), `humanizer` (`/humanizer`; em texto comercial preserva ofertas, preços, CTAs, SEO e marca) e `ponytail` (`/ponytail`, opcional `MANUAL ONLY`).
- **Web:** `untangle-codebase` (só manual; audita e reporta antes de qualquer mudança), `ponytail-review` (revisão de qualidade somente leitura), `frontend-design`, `web-motion-design`, `ecommerce-premium`, `vercel-react-best-practices`, `web-design-guidelines`, `webapp-testing` (requer Playwright no venv do projeto), `canvas-design`.
- **Vídeo:** `video-marketing-studio` (+ `remotion-best-practices`, opcional).
- **Marketing:** `product-marketing` (use primeiro), `copywriting`, `ad-creative`, `social`, `video`, `cro`, `seo-audit`.
- **Estratégia (grupo opcional `strategy` — habilitado no `home`; no `work`, habilitar com `-IncludeOptional strategy`):** `founder-board`, `founder-cfo`, `founder-consumer` (padrão local `--n 20`), `founder-plan`.
- Bibliotecas como GSAP, Three.js e Remotion são instaladas **só dentro do projeto**.
- Remotion é pago para empresas com mais de 3 pessoas (ver `THIRD-PARTY-NOTICES.md`).

## 4b. Roteamento de modelos

A sessão principal roda em **Sonnet** (`"model": "sonnet"` no `settings.json`, gravado só se não houver escolha pessoal). Três subagentes em `%USERPROFILE%\.claude\agents` trocam de modelo de verdade, pelo campo `model` de cada um:
- `opus-architect` (Opus): arquitetura, segurança, auth, Supabase/RLS, concorrência, bugs persistentes; devolve diagnóstico e plano.
- `sonnet-builder` (Sonnet): implementa um plano aprovado quando a sessão estiver em Opus.
- `haiku-scout` (Haiku): consultas pontuais e baratas.

Detalhes, como verificar o modelo usado e as limitações: [MODEL-ROUTING.md](MODEL-ROUTING.md).

## 5. Economia de tokens
- O RTK comprime automaticamente a saída dos comandos rodados pelo Bash (git, npm, testes). Para ver a saída bruta: `rtk bypass <cmd>`. Para ver a economia: `rtk gain`.
- Privacidade: o instalador roda `rtk telemetry disable` (vale para qualquer terminal) e grava `RTK_TELEMETRY_DISABLED=1` no `settings.json`. As estatísticas locais do `rtk gain` continuam funcionando.
- Modos: `/token-discipline eco|balanced|quality` (BALANCED é o padrão). Respostas curtas: `/caveman`; "stop caveman" desliga.
- As regras permanentes estão no bloco gerenciado do `%USERPROFILE%\.claude\CLAUDE.md`, em `claude/CLAUDE.md`.

## 6. Análise de vídeos (Watch)
- `/watch <arquivo ou URL>`. Use `--max-frames 30 --resolution 512` e aumente a resolução só para ler texto, de preferência num trecho (`--start/--end`).
- Engine **local**. Sem Gemini, OpenAI ou Groq, sem WhisperX e sem cookies de navegador. Só lê legendas existentes.
- Configuração em `%USERPROFILE%\.config\watch\.env`. O padrão versionado é `claude/plugins/watch.defaults`.

## 7. Novo projeto
```powershell
powershell -ExecutionPolicy Bypass -File installer\new-project-memory.ps1 -Path C:\dev\meu-projeto -Name "Meu Projeto" -DryRun
```
Cria `CLAUDE.md` e `docs\` (PROJECT-MAP, CHECKPOINT, DECISIONS, BRAND, DESIGN, ASSETS-INDEX) sem sobrescrever nada. A identidade visual de cada projeto fica só no **`docs\BRAND.md`** dele (`docs\DESIGN.md` é subordinado a `BRAND.md`).

## Arquivos
`manifest.json` (fonte da verdade: pacotes, versões mínimas, skills, hashes, licenças) · `profiles/` · `claude/` (CLAUDE.md, skills, agents, plugins) · `templates/project-memory/` · `installer/` · relatórios `*-REPORT.md` · `MODEL-ROUTING.md` · `SKILLS-INDEX.md` · `THIRD-PARTY-NOTICES.md`.
