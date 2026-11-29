---
name: token-discipline
description: >
  Modos operacionais de economia de tokens (ECO, BALANCED, QUALITY) para Claude Code.
  Use em "/token-discipline eco|balanced|quality|status", "modo eco", "modo quality",
  "economizar tokens", ou ao iniciar tarefa longa que precise de checkpoints compactos.
---

# token-discipline

Complementa as regras globais do `~/.claude/CLAUDE.md` (sempre carregadas). Esta skill só detalha os modos.
Ferramentas: o RTK comprime a saída do Bash tool (automático). A skill `caveman` é opcional (`/caveman`) para respostas mais curtas.

## Seleção de modo
- `/token-discipline eco|balanced|quality` troca o modo até o fim da sessão ou nova troca. Confirme em uma linha.
- `/token-discipline status` informa o modo atual sem mudar nada.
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
- Saída truncada pelo RTK: recuperar com `rtk recall <hash>` ou rodar `rtk bypass <cmd>` só se o resultado estiver inutilizável.
- Subagente só para trabalho paralelo real ou busca ampla cujo resultado é só a conclusão.
- Texto persistido (código, commits, docs, relatórios) em prosa normal e completa — nunca em estilo comprimido.
