---
name: token-discipline
description: >
  Modos operacionais de economia de tokens (ECO, BALANCED, QUALITY) para Google Antigravity.
  Use em "modo eco", "modo balanced", "modo quality", "status de modo", "economizar tokens",
  "/token-discipline eco|balanced|quality|status", ou ao iniciar tarefa longa que precise de checkpoints compactos.
---

<!-- BEGIN ANTIGRAVITY ADAPTATION (CLAUDE-MASTER-SETUP Fase 1) -->
> Origem: `claude/skills/token-discipline/SKILL.md` (v1). Adaptada para Google Antigravity: substitui referências a `~/.claude/CLAUDE.md`, `Bash tool` e hook RTK por `antigravity/AGENTS.md` e `run_command` com saída enxuta, preservando integralmente os modos ECO/BALANCED/QUALITY e todas as regras de qualidade e segurança.
<!-- END ANTIGRAVITY ADAPTATION -->

# token-discipline

Complementa as regras globais do `antigravity/AGENTS.md`. Esta skill só detalha os modos.
Ferramentas: o hook RTK não é utilizado no Antigravity; mantenha saídas de `run_command` enxutas por design (`--stat`, `-n`, `--quiet`, `-v error`). A skill `caveman` é opcional (ativação estritamente manual) para respostas mais curtas.

## Seleção de modo
- `"modo eco"` / `"modo balanced"` / `"modo quality"` (ou `/token-discipline eco|balanced|quality`) troca o modo até o fim da sessão ou nova troca. Confirme em uma linha.
- `"status do modo"` (ou `/token-discipline status`) informa o modo atual sem mudar nada.
- Sem comando: BALANCED.
- Sobe para QUALITY sozinho (avise em uma linha) em: segurança, arquitetura, migrações de dados, ações irreversíveis, bug difícil, direção artística, produção audiovisual, documentação final.
- Nunca desça de QUALITY por conta própria.

## ECO — tarefas simples
- Uma busca direcionada, um trecho lido, uma edição. Sem subagentes.
- Resposta em 1–3 linhas. Sem tabelas, sem explicação do óbvio.
- Saídas: só contagem, status e a linha de erro decisiva.
- Raciocínio mínimo. Se a tarefa se revelar complexa, suba para BALANCED.

## BALANCED — desenvolvimento normal (padrão)
- Localizar antes de ler: Grep por símbolo/nome, depois ler só o intervalo relevante.
- Ler o arquivo inteiro só quando for pequeno ou a edição depender do todo.
- Agrupar comandos independentes em uma chamada; chamadas paralelas quando não há dependência.
- Respostas objetivas: o que mudou, onde (`arquivo:linha`), como verificar, riscos.
- Checkpoint compacto a cada fase de tarefa longa: `Feito / Pendente / Próximo`.

## QUALITY — tarefas complexas e críticas
- Contexto completo antes de decidir: ler os arquivos envolvidos por inteiro, dependências e testes.
- Raciocínio profundo; considerar alternativas e riscos; verificar com testes reais.
- Explicação completa onde ela agrega: arquitetura, segurança, trade-offs, decisões artísticas.
- Economia continua valendo só no que é desperdício: sem releitura de arquivo inalterado, sem logs repetidos, sem narração.

## Sempre (todos os modos)
- Zero varredura global; nada fora do projeto atual sem pedido.
- Não reler arquivo inalterado; não repetir logs nem o plano já combinado.
- Preservar erros, códigos de saída, avisos de segurança, negações e números exatos.
- Comandos ruidosos via `run_command`: limitar saída sem suprimir erros; se uma saída truncada ocultar informação decisiva, reexecutar de forma direcionada (o RTK permanece exclusivo do Claude Code).
- Subagente só para trabalho paralelo real ou busca ampla cujo resultado é só a conclusão.
- Texto persistido (código, commits, docs, relatórios) em prosa normal e completa — nunca em estilo comprimido.
