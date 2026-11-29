# TOKEN-OPTIMIZATION-REPORT — Fase 03

- **Data:** 2026-11-29 · **Máquina:** Windows 10 Pro 22H2 x64 · **Claude Code:** 2.1.332 · **Perfil aplicado:** `home`
- **Escopo respeitado:** sem varredura global, sem outros HDs, nenhum projeto do usuário modificado, nada publicado, nenhum serviço pago, nenhuma skill de web/marketing/vídeo instalada. Repositórios analisados só pela documentação (nenhum clone).

## 1. Ferramentas analisadas

| Repositório | Alvo | Decisão | Justificativa |
|---|---|---|---|
| `rtk-ai/rtk` | Claude Code + outros | **Instalado** (v1.2.1) | Integração oficial com Claude Code; hook nativo no Windows desde v0.37.2 (sem bash/jq); pacote winget oficial com hash verificado; telemetria desligada por padrão. |
| `JuliusBrussee/caveman` | Claude Code + outros | **Só a skill** (v5.0.0, sem alterações) | Pedido: só a skill. O plugin/instalador completo adiciona hooks em todo prompt, badge de statusline, CLI com telemetria ligada por padrão e um proxy que pode definir `ANTHROPIC_BASE_URL`. Nada disso foi instalado. |
| `vagkaratzas/token-saviour` | Claude Code + Codex | Descartado | É um roteador que chama Serena (MCP via `uv`), RTK, caveman e Ponytail. Redundante com o RTK e com a seleção nativa de skills; acrescentaria um MCP e dependências de terceiros. Ideias aproveitadas: "uma ferramenta por camada" e "busca trivial não precisa de ferramenta extra". |
| `Yice-AI/codex-token-discipline` | **Só Codex** | Descartado | Grava em `~/.codex/*`; o instalador executa scripts remotos via `curl | sh` (RTK `master` sem versão fixa, `astral.sh/uv`) e registra o Serena. Ideias aproveitadas: leitura por intervalos, evitar lockfiles/artefatos/logs antigos, handoffs curtos, savings do RTK são estimativa por bytes. |
| `HelloWorld668/codex-token-optimizer` | **Só Codex** | Descartado | Depende do Headroom MCP (terceiro, comportamento de rede desconhecido). Ideias aproveitadas: `bypass` quando a saída exata importa, "na dúvida, confiar na saída bruta", nunca comprimir segredos. |

Resultado: nenhuma solução de terceiros compatível e enxuta para disciplina geral → criada a skill própria **`token-discipline`**.

## 2. Instalado e configurado

| Item | Versão | Onde | Origem |
|---|---|---|---|
| RTK | 1.2.1 | `%LOCALAPPDATA%\Microsoft\WinGet\Links\rtk.exe` | `winget install rtk-ai.rtk --scope user` (hash verificado) |
| ripgrep | 16.0.0 | `...\WinGet\Links\rg.exe` | `BurntSushi.ripgrep.MSVC` — dependência documentada de filtros do RTK |
| Skill `caveman` | v5.0.0 | `~\.claude\skills\caveman\SKILL.md` | SHA-256 `415d4351…c6672b`, conferido pelo instalador |
| Skill `token-discipline` | 1 | `~\.claude\skills\token-discipline\SKILL.md` | própria |
| CLAUDE.md global | bloco v1 | `~\.claude\CLAUDE.md` (≈2 KB) | `@RTK.md` + bloco gerenciado entre marcadores |
| RTK.md | — | `~\.claude\RTK.md` (8 linhas) | gerado por `rtk init -g` |

**`settings.json` final** (mesclado, nada sobrescrito):
- `hooks.PreToolUse`: `matcher: "Bash"` → `rtk hook claude` (**único hook adicionado**). Ele só reescreve o comando (`updatedInput`) e não emite `permissionDecision`, então não contorna o sistema de permissões.
- `env.RTK_TELEMETRY_DISABLED = "1"` (bloqueia telemetria mesmo se alguém aceitar por engano; `rtk telemetry status` → `enabled: no`).

**Caveman — intensidade moderada:** só o nível `caveman` (intermediário) foi instalado. `ultracave`/`megacave` não. A skill **não é ativada automaticamente**: use `/caveman`, e "stop caveman" para desligar. A concisão moderada e permanente vem do CLAUDE.md. A própria skill volta à prosa completa em avisos de segurança, ações irreversíveis, quando faz perguntas e em tudo que é persistido (código, docs, commits).

**Modos (`token-discipline`):** ECO (simples) · **BALANCED (padrão)** · QUALITY (arquitetura, segurança, código complexo, direção artística, audiovisual, documentação). A troca é por `/token-discipline eco|balanced|quality|status`. O modo sobe para QUALITY sozinho em tarefas críticas e nunca desce por conta própria. Regra fixa: qualidade técnica e visual nunca é reduzida para economizar.

**CLAUDE.md:** só regras permanentes (economia, modos, segurança). Sem roteador de skills: a descoberta nativa continua decidindo. As duas skills apareceram na lista nativa de skills do Claude Code logo após a instalação.

## 3. Backups

| Backup | Conteúdo |
|---|---|
| `%USERPROFILE%\.claude-backups\20261129-165644-original-pre-phase03` | **Estado original**: `settings.json` = `{"theme":"auto"}`; CLAUDE.md, RTK.md e skills não existiam |
| `...\<timestamp>-pre-install-home` | criado automaticamente a cada `install.ps1` |
| `...\<timestamp>-pre-rollback` | criado automaticamente a cada `rollback.ps1` |
| `~\.claude\settings.json.bak` | backup próprio do `rtk init` |

## 4. Testes

| Teste | Resultado |
|---|---|
| `rtk init -g --dry-run` auditado antes de aplicar | ✅ só hook Bash + RTK.md + `@RTK.md` |
| Hook isolado: `git status` → `rtk git status`; `echo hi` e `npm ls` → sem reescrita | ✅ |
| Hook ao vivo nesta sessão (Bash tool) | ✅ `git status` saiu no formato compacto `* master` |
| Erro preservado ao vivo: `git checkout ramo-inexistente` | ✅ mensagem completa do git + `exit 1` |
| Erro npm (`npm run nao-existe`) | ✅ `npm error Missing script` + caminho do log completo + `exit 1` |
| `install.ps1 -DryRun` | ✅ nada a instalar, nada gravado |
| `install.ps1` real + segunda execução (idempotência) | ✅ bloco do CLAUDE.md 1×, `@RTK.md` 1×, hook 1×, env sem mudanças |
| Rollback real para o estado original → reinstalação | ✅ `settings.json` voltou a `{"theme":"auto"}`, arquivos removidos; depois reinstalado |
| `doctor.ps1` (18 verificações: comandos, JSON, hook único, reescrita, sem permissão automática, telemetria, RTK.md, bloco CLAUDE.md, hashes das skills, sem camadas duplicadas/proxy) | ✅ **0 falhas** |
| Compatibilidade Windows | ✅ PowerShell 5.1 (`powershell.exe`) e Git Bash; scripts em ASCII puro |

## 5. Economia medida (repositório de teste no scratchpad, bytes reais)

| Comando | Bruto | RTK | Redução |
|---|---|---|---|
| `git status` (31 arquivos alterados/novos) | 241 B | 85 B | 65% |
| `git log` (12 commits) | 1 348 B | 366 B | 73% |
| `ls -la` (46 itens) | 2 495 B | 876 B | 65% |
| `git diff` (25 arquivos, 50 linhas) | 6 039 B | 4 578 B | 24% |
| `git diff --stat` | 503 B | 503 B | 0% |
| `npm ls` (projeto vazio) | 110 B | 109 B | 0% |

`rtk gain` após os testes: **22 comandos, 1,2 K tokens estimados economizados (37,1%)**. Observações honestas: (1) o RTK estima tokens como bytes/4, não é contagem real do modelo; (2) a redução vale só para a **saída de comandos**, não para o custo total da sessão; (3) a amostra é pequena e sintética. Não é possível medir de forma confiável a economia do CLAUDE.md e das skills (efeito comportamental). Ganho real: acompanhar com `rtk gain`, `rtk gain --daily` e `rtk discover`.

## 6. Limitações

- **Divergência observada:** `grep -lP '[^\x00-\x7F]' ...` reescrito para `rtk grep` listou 6 arquivos. A saída bruta (`RTK_DISABLED=1`) mostrou que só 1 correspondia. Para grep com flags avançadas (`-P`, `-l`, regex com escapes) ou quando o resultado decide algo, use `rtk bypass grep ...`, `RTK_DISABLED=1` ou o Grep tool nativo. Essa regra foi adicionada ao CLAUDE.md.
- **O hook do RTK só cobre o Bash tool.** Comandos rodados pelo PowerShell tool não são comprimidos. Por isso o CLAUDE.md orienta usar o Bash tool para git/npm/testes/builds.
- Read/Grep/Glob nativos não passam pelo RTK (nem precisam: as regras de leitura seletiva cobrem).
- Saída truncada pelo RTK: a recuperação é por `rtk recall <hash>` (armazenada em sqlite local). Para saída bruta: `rtk bypass <cmd>` ou `RTK_DISABLED=1 <cmd>`.
- O RTK padrão inclui o `rtk-engine` sob licença BUSL-1.1 (uso próprio liberado). Existe a edição `rtk-oss` (Apache-2.0 puro), sem pacote winget.
- Caveman tem `/caveman ultra|wenyan`, que apontam para skills não instaladas (de propósito).
- A preservação de conteúdo pré-existente do usuário no CLAUDE.md (mescla por marcadores) foi validada só com o arquivo gerado pelo RTK, não com um CLAUDE.md pessoal extenso.
- Perfil `work` não foi executado (sem acesso ao PC do trabalho); validado só pela lógica e pelo dry-run do `home`.
- Sessões já abertas do Claude Code podem precisar ser reiniciadas para recarregar o CLAUDE.md.

## 7. Rollback

```powershell
cd $env:USERPROFILE\CLAUDE-MASTER-SETUP
# Ver o que seria feito:
powershell -ExecutionPolicy Bypass -File installer\rollback.ps1 -Backup "$env:USERPROFILE\.claude-backups\20261129-165644-original-pre-phase03" -DryRun
# Voltar ao estado original (remove hook, RTK.md, skills, bloco CLAUDE.md):
powershell -ExecutionPolicy Bypass -File installer\rollback.ps1 -Backup "$env:USERPROFILE\.claude-backups\20261129-165644-original-pre-phase03"
# Também desinstalar o binário:
powershell -ExecutionPolicy Bypass -File installer\rollback.ps1 -Backup "<pasta>" -UninstallRtk
```

Sem `-Backup`, usa o backup mais recente. Manual: `rtk init -g --uninstall` e depois `winget uninstall rtk-ai.rtk`. O ripgrep pode ficar (é útil sozinho) ou sair com `winget uninstall BurntSushi.ripgrep.MSVC`.
