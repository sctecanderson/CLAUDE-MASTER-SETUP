# COMPATIBILITY-INVENTORY — Claude Master + Google Antigravity (Fase 1)

- **Data:** 2026-12-03
- **Commit base de origem (`CLAUDE-MASTER-SETUP`):** `d08dfd9`
- **Escopo:** Workspace local apenas (`.agents/skills.json` → `antigravity/skills`). **Nenhuma instalação global** em `~/.gemini/config/` ou `~/.claude/`.
- **Registro estruturado em JSON:** `antigravity/skills-registry.json`
- **Regras operacionais Antigravity:** `antigravity/AGENTS.md`
- **Algoritmo de hash:** SHA-256 compatível com `installer/lib/vendor.mjs` (arquivos ordenados por caminho relativo + `\0` + conteúdo com texto normalizado para LF).

---

## 1. Resumo Executivo

| Categoria | Quantidade | Situação na Fase 1 |
|---|---:|---|
| Skills importadas diretamente (idênticas à origem) | **12** | Instaladas em `antigravity/skills/` |
| Skills adaptadas com preservação de guardas e licenças | **6** | Instaladas em `antigravity/skills/` |
| **Total de skills ativas no workspace local** | **18** | Registradas em `.agents/skills.json` |
| Itens excluídos / adiados na Fase 1 | **6** | Não instalados (`web-design-guidelines`, `remotion-best-practices`, plugin `watch@claude-video`, subagentes Claude Code, hook RTK, `ponytail`) |
| Arquivos originais do Claude Master alterados | **0** | `claude/`, `installer/`, `profiles/` e `manifest.json` 100% intactos |

---

## 2. Inventário das 18 Skills Importadas (Origem, Versão, Licença e Hashes)

### 2.1 Importadas diretamente (12 skills — idênticas byte a byte à origem)

| Skill | Grupo | Origem | Versão | Licença | Arquivos | `treeSha256` (origem = destino) | `SKILL.md` SHA-256 |
|---|---|---|---|---|---:|---|---|
| `frontend-design` | `web` | `anthropics/skills` | `e4bb5d9` | Apache-2.0 | 2 | `19de668f2da4a0cd78cce1a5e7e10094ac01d0feb80bcc7190fee085ce49df32` | `d91970639e9f5c37682ac7ab60094d35f1c7c1f38d731bd56396563aee10c1d3` |
| `canvas-design` | `web` | `anthropics/skills` | `e4bb5d9` | Apache-2.0 (fontes OFL) | 83 | `1f226733db2459fe1f229f702e203d57fc29663a0ec4b7fc0d466b4b9a984ced` | `a1f288079624402f30682753c1d43920b6664785698d21d3e7aa197450a6448b` |
| `vercel-react-best-practices` | `web` | `vercel-labs/agent-skills` | `1.0.0` | MIT | 76 | `06c92a29e848b85ceb9b0367d4384f67c51c20b0013dd29679a3d5163e8a34b7` | `71ed7794962fa6e803ee83030517b5b93a9f70fbfeb431ec4535c5480a8d8355` |
| `ecommerce-premium` | `web` | `local` | `1` | local | 1 | `4111e54adffb868f7fa5f527613ed5576cb9cf17a8e82604cfc5b0dacefc253f` | `9ddf40aab8c186ab7f3046c811e4ba99d739d08835599da9a6b39004d054338b` |
| `webapp-testing` | `web` | `anthropics/skills` | `e4bb5d9` | Apache-2.0 | 6 | `564acfdb5fc84463905a3c4e2562cb325ae6ffaf2a4bac92d93777373363501f` | `51b7349e77ec63b7744a6f63647e7566a0b4d2e301121cc10e8c2113af6556a2` |
| `product-marketing` | `marketing` | `coreyhaines31/marketingskills` | `2.2.3` | MIT | 3 | `48665d458dd8421ea8efe7c8d462c734b3d1784bc1a1eced5574ca985117ee6e` | `8dbccc22998b3cac194c3509fa93d119163b82c9b0a1ce573e6737e5a5ccf555` |
| `copywriting` | `marketing` | `coreyhaines31/marketingskills` | `2.3.6` | MIT | 5 | `e2111226bb7a75782172ac78b400a5ea2b4cd58f090d909e5a39a299fa8c245b` | `86dc0466493e8ac59ab17a8f28fd1403e2a322921ed2a8f96b2d0c442ad99d01` |
| `ad-creative` | `marketing` | `coreyhaines31/marketingskills` | `2.13.5` | MIT | 14 | `a0da8dbc33eb42dea16d3c7b5c6dc1a998139561ee051ca898b1b9c79c8d4bf7` | `3bbdaafe85e7be03eb8501919eafbc804dbf6052c1597d3afff7756c1d72667f` |
| `video` | `marketing` | `coreyhaines31/marketingskills` | `2.4.7` | MIT | 6 | `8677c7d96d51ea73a5c92464058d60b8f50743cca794e05e6aa108f48f218b9c` | `cbc6483db9cd316dc49166c8ab03340c1a1fbac5ff0101b61bd2131f91aaebdd` |
| `social` | `marketing` | `coreyhaines31/marketingskills` | `2.6.1` | MIT | 13 | `f2ea05405b05de62d9f3e391aadab55e4545b464f28648ae2db423dbe0a3c533` | `d432139c55f101161116037978f3a4e73e83019788f5de62aea05308e849e991` |
| `cro` | `marketing` | `coreyhaines31/marketingskills` | `2.0.6` | MIT | 4 | `81c19059a6d0601ce8e8acfc58fd117872de2f5e6e060c0ac6158b1315f0ed99` | `0f8588aba125de102498ca3bbaa0151c8ebffa0a7ad85c14d992ef16db02fb2d` |
| `seo-audit` | `marketing` | `coreyhaines31/marketingskills` | `2.2.10` | MIT | 9 | `43853d259063b17a6697aef69da670cfe8cc2c10a2b46145a12cedb8507425d2` | `91bad6e5a85a8fef21c8d03876978e4e4e15c23a0785bb7471100d9f3a4beea8` |

> **Notas operacionais das skills diretas:**
> - `webapp-testing`: requer `playwright` em `.venv` do projeto (nunca global); complementar ao subagente `browser` nativo do Antigravity.
> - `vercel-react-best-practices`: ler `rules/*.md` sob demanda; **não** carregar o `AGENTS.md` interno (108 KB) como regra global.
> - Skills de marketing (`product-marketing`, `copywriting`, `ad-creative`, `video`, `social`, `cro`, `seo-audit`): já usam `.agents/product-marketing.md` nativamente; quando citarem `.agents/brand.md`, priorizar `docs/BRAND.md` conforme `antigravity/AGENTS.md`.

### 2.2 Adaptadas para Antigravity (6 skills — guardas e licenças preservados)

| Skill | Grupo | Ativação | Origem / Versão / Licença | Arquivos | `treeSha256` (destino) | `SKILL.md` SHA-256 (destino) | Adaptações aplicadas |
|---|---|---|---|---:|---|---|---|
| `token-discipline` | `core` | Auto / Explícita | `local` · v1 · local | 2 (`SKILL.md`, `NOTICE.md`) | `858b2e9b360b62a0afa08286473b6dda086dce2e9e7b10aec647daad79f290be` | `17dc41eb0d24183349c52544f52c997d751b10e3c44663519f265b7ab9d61649` | Troca `~/.claude/CLAUDE.md` → `antigravity/AGENTS.md`, `Bash tool`/RTK → `run_command` enxuto, destaque de gatilhos naturais; modos e regras intactos |
| `caveman` | `core` | **MANUAL ONLY** | `JuliusBrussee/caveman` · v5.0.0 · Apache-2.0/MIT | 2 (`SKILL.md`, `NOTICE.md`) | `f16cccb65f9fbe9b97dbc39dcaa84f1a260bc97f1728b0466f527731b12cdf74` | `2aaee5ce80de9b66874f73c815af6d88895c9a951149379c1586db147e0153af` | Restrição `MANUAL ONLY` na `description` (removidos `"be brief"`/`"less tokens"`) + bloco delimitado `ANTIGRAVITY ADAPTATION`; corpo v5.0.0 intacto |
| `humanizer` | `core` | **MANUAL ONLY** | `blader/humanizer` · v4.0.0 · MIT (Siqi Chen) | 3 (`SKILL.md`, `LICENSE`, `NOTICE.md`) | `0ee6e5f3dcab54433a523bbb55bee31a62bc57f7ff55939b3173109bae7b3ebd` | `ac8c98e1072c7d45dc6985330c980d585bde32123b33380a3b0a9ff10cd180fa` | Substituído `disable-model-invocation: true` por `MANUAL ONLY` na `description` + nota delimitada; **`LOCAL GUARD` comercial e corpo v4.0.0 intactos** |
| `untangle-codebase` | `web` | **MANUAL ONLY** | `caldoai/skills@d5b68da` · MIT | 3 (`SKILL.md`, `LICENSE`, `NOTICE.md`) | `b6874d65e0185e9b587f61a24fbb82528bde2dc568b8fcc8dd55c5b267bbf0e2` | `4641e84cdabba169c1366702af2de2e20f763f3a514cfff160082ee6fce2a468` | Substituídos `disable-model-invocation: true` e `argument-hint` por `MANUAL ONLY` + auditoria-primeiro na `description` + nota delimitada; **`LOCAL GUARD` de segurança e corpo upstream intactos** |
| `web-motion-design` | `web` | Auto | `local` · v1 · local | 2 (`SKILL.md`, `NOTICE.md`) | `56c85d194b8d9c8fcb697c6c70975e27a9a911637f9853e09fc2cc0ee8371458` | `5545df56fd24fdfd8d94d9897e2126233203e8c4c0eb4b5e793821c796512663` | Seção §6 ajustada para não depender do plugin `/watch` (não instalado na Fase 1), preservando análise local via `ffmpeg`, orçamento 30 frames/512 px e privacidade |
| `video-marketing-studio` | `video` | Auto | `local` · v1 · local | 2 (`SKILL.md`, `NOTICE.md`) | `beb37db49aaeb54e6a5fae341e64fdb9a8a8c90401159009f20bba834aa288d8` | `9c9b122aca8051e9f93a9b0b1e5fe487f8a14fcbd913df2f2b5760639993cf95` | Anotada indisponibilidade opcional de `remotion-best-practices`; seção §6 ajustada para `ffmpeg`/`ffprobe` local (sem plugin `/watch`), preservando todas as travas de privacidade e licença |

---

## 3. Arquivos de Configuração e Controle Criados (SHA-256)

| Arquivo | Finalidade | SHA-256 (LF) |
|---|---|---|
| `antigravity/AGENTS.md` | Regras operacionais independentes (segurança, economia, modos, marca, integridade) | `f20ab18b739c8b5387c522b6002ab0bf8e4aa96cfe00b01d93050972a9c12cdf` |
| `.agents/skills.json` | Registro local do workspace para descoberta nativa de `antigravity/skills` | `100466e532f1bbe840abbe05cb56f82c00dc481cd4ed38d4000872d12de6edf3` |
| `antigravity/skills.json` | Manifesto declarativo reutilizável (via `inherits` em projetos futuros) | `100466e532f1bbe840abbe05cb56f82c00dc481cd4ed38d4000872d12de6edf3` |
| `antigravity/skills-registry.json` | Registro estruturado de origem, versão, licenças e hashes das 18 skills | *(ver relatório de validação)* |
| `antigravity/COMPATIBILITY-INVENTORY.md` | Este inventário e matriz de compatibilidade | *(este documento)* |

---

## 4. Matriz de Compatibilidade Claude Code x Google Antigravity

| Recurso | Claude Code (`claude/`) | Antigravity (`antigravity/`) | Status na Fase 1 |
|---|---|---|---|
| Skills padrão Agent Skills (`SKILL.md` + `references/`/`scripts/`/`assets/`) | `~/.claude/skills/<nome>` | `.agents/skills.json` → `antigravity/skills/<nome>` | **Ativo (18 skills)** |
| Invocação manual (`disable-model-invocation: true`) | Frontmatter nativo | Restrição `MANUAL ONLY` na `description` + bloco `ANTIGRAVITY ADAPTATION` + regra em `AGENTS.md` | **Adaptado** (`caveman`, `humanizer`, `untangle-codebase`) |
| Regras globais (`claude/CLAUDE.md`) | Bloco gerenciado + `@RTK.md` | `antigravity/AGENTS.md` (4.728 bytes — bem abaixo do limite de 24 KB) | **Adaptado (workspace)** |
| Hook RTK (`rtk hook claude` / `PreToolUse` `Bash`) | Ativo no Claude Code | Contrato de hooks diferente (`run_command`, JSON camelCase) | **Excluído na Fase 1** |
| Plugin `watch@claude-video` (`.claude-plugin/` + `hooks.json`) | Plugin local no Claude Code | Incompatível como plugin direto; skill isolada opcional para fase futura | **Excluído na Fase 1** |
| Subagentes de roteamento (`opus-architect`, `sonnet-builder`, `haiku-scout`) | `~/.claude/agents/*.md` com `model` Anthropic | Não portados na Fase 1 (uso de subagentes nativos do Antigravity) | **Excluído na Fase 1** |
| Skills via `fetch` (`web-design-guidelines`, `remotion-best-practices`) | Baixadas pelo instalador (`remotion` opcional/sem licença) | Não importadas nesta fase | **Excluídas na Fase 1** |
| Skill externa `ponytail` (`DietrichGebert/ponytail`, MIT) | Não instalada (citada em relatório da Fase 03) | Avaliada separadamente; não instalada na Fase 1 | **Adiada** |

---

## 5. Governança e Reversibilidade

- **Isolamento total:** toda a integração vive em `antigravity/` e `.agents/`.
- **Rollback:** backups automáticos em `%USERPROFILE%\.claude-backups\` e commits incrementais separados por onda.

## 6. Evolução V2 — Onda 1 (Núcleo V2 — 2026-12-04)

- **Adicionadas (3 skills — total 21 skills em `antigravity/skills/`):**
  - `napkin` (`blader/napkin@27fa60a`, v6.0.0, MIT): somente `SKILL.md` + `LICENSE` + `NOTICE.md` (sem hooks adicionais), com `LOCAL GUARD` de segurança/privacidade/fronteira de memória e bloco `ANTIGRAVITY ADAPTATION` (`.claude/napkin.md` / `.agents/napkin.md`). `treeSha256`: `3e3058970419f28fd755746901508b127eca61bf982a0fecda79037a16c4bbf5`.
  - `ponytail-review` (`DietrichGebert/ponytail@ebd8654`, MIT): importada diretamente (idêntica a `claude/skills/ponytail-review/`), revisão de qualidade e simplicidade somente leitura, sem plugin/hooks/statusline. `treeSha256`: `f58d103da47d372848d9a0b7dabc59304ed683a3b4a4e6983f58c53917f0836a`.
  - `ponytail` (`DietrichGebert/ponytail@ebd8654`, MIT): skill opcional **`MANUAL ONLY`**, sem plugin/hooks Node.js/statusline, preservando `LOCAL GUARD`, `LICENSE` e corpo upstream. `treeSha256`: `ba5c7c76c11290371050f9ac3e6fbdbf5c9f35bd598706cadd3d758d3e26ecb8`.
- **Template neutro adicionado:** `templates/project-memory/DESIGN.md` (9 seções inspiradas no formato Google Stitch / `VoltAgent/awesome-design-md`, 100% neutro e subordinado a `docs/BRAND.md`).
- **Exclusões preservadas:** `claude-mem` (AGPL-3.0, Bun/daemon/7 hooks) não instalado; `graphify` e `agent-desktop` adiados (Onda 3); zero hooks extras adicionados.


- **Isolamento total:** toda a integração da Fase 1 vive exclusivamente em `antigravity/` e `.agents/skills.json`.
- **Rollback instantâneo:** remover `antigravity/` e `.agents/skills.json` restaura o repositório ao estado exato do commit `d08dfd9` sem afetar nada no Claude Master.
- **Próximas fases (somente mediante nova aprovação explícita):**
  - Eventual promoção para escopo global (`~/.gemini/config/plugins/claude-master-antigravity/`).
  - Eventual extração controlada da skill `watch` isolada (sem plugin/hooks, com guarda `watch.defaults`).
  - Eventual download verificado de `web-design-guidelines` ou importação apenas-Markdown de `ponytail` / `ponytail-review`.

## 7. Evolução V2 — Onda 2 (Founder Skill — grupo opcional `strategy` — 2026-12-04)

- **Adicionadas (4 skills curadas — total 25 skills em `antigravity/skills/`):**
  - `founder-board` (`Jakeschincariol/founder-skill@fd9385b`, MIT): board de 3 lentes (Offers, Monopoly, Product) + `lenses.md` + `LOCAL GUARD` de isolamento em `founder/`. `treeSha256`: `35c94225c7af83288a79975093cb4614db33ca7308b9f2b9e4174089765ed9ac`.
  - `founder-cfo` (`Jakeschincariol/founder-skill@fd9385b`, MIT): unit economics + `unit_economics.py` (Python stdlib) + `example.json` + `LOCAL GUARD`. `treeSha256`: `6a6d1174e004c76aa1bf18bbb00a82d26856f90f3be4d21db88bce1c74f56b94`.
  - `founder-consumer` (`Jakeschincariol/founder-skill@fd9385b`, MIT): painel de compradores + `panel.py` (Python stdlib) + exemplos + `LOCAL GUARD` impondo `--quick` (20 personas) como padrão local para evitar estouro de tokens antes de `--n 100`. `treeSha256`: `a0f8122dffbef9cbcb4f46797ec19bce72fa46c9fbfba34d241d0330719136ac`.
  - `founder-plan` (`Jakeschincariol/founder-skill@fd9385b`, MIT): compilador de plano de negócio + `compile.py` (Python stdlib) + `LOCAL GUARD` integrando com `docs/BRAND.md` e `.agents/product-marketing.md`. `treeSha256`: `e33e9f58be8d89b4216aea2c4727746f3da71b0b1e74309d9b236aa343e3c7c7`.
- **Omitidas de propósito (evitar sobreposição com `marketingskills` e `BRAND.md`):** `founder-marketing`, `founder-brand`, `founder-offer`, `founder-pricing`, `founder-competitors`, `founder-launch`, `founder-ops`.
- **Perfis:** grupo `strategy` habilitado no perfil `home` e mantido opcional/desabilitado por padrão no perfil `work`.
