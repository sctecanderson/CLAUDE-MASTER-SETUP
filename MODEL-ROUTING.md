# Roteamento de modelos (Model Router)

Versão 1.1.0. Reduz o consumo sem perder qualidade: o trabalho comum fica no Sonnet, só a análise complexa vai ao Opus e consultas pequenas podem ir ao Haiku. Tudo usa recursos nativos do Claude Code: subagentes com `model` definido no frontmatter, regras no `CLAUDE.md` global e o modelo padrão no `settings.json`. Não há proxy, API extra nem troca de modelo simulada por prompt.

## Arquitetura

| Camada | Modelo | Quando |
|---|---|---|
| Sessão principal | Sonnet (`"model": "sonnet"` no `settings.json`) | Frontend, backend convencional, HTML/CSS/TypeScript, componentes, correções simples, documentação, testes, ajustes visuais, implementação de planos aprovados |
| `opus-architect` | Opus · só leitura | Arquitetura, decisões técnicas complexas, refatoração crítica, auditoria de segurança, autenticação/autorização, Supabase/RLS/RPCs críticas, concorrência e integridade de dados, bug que persiste após duas tentativas fundamentadas, vários módulos interdependentes, planejamento de alto impacto. Devolve diagnóstico e plano; não edita |
| `sonnet-builder` | Sonnet | Implementar um plano aprovado quando a sessão principal estiver em Opus |
| `haiku-scout` | Haiku · só leitura | Localizar arquivo ou função, extrair um dado, classificar, ler log simples, resumo curto |

Fluxo típico de tarefa complexa: a sessão em Sonnet delega o diagnóstico ao `opus-architect`, recebe o plano e implementa ela mesma.

Arquivos:
- `claude/agents/*.md` → instalados em `%USERPROFILE%\.claude\agents\`. Cada arquivo termina com o marcador `<!-- managed by CLAUDE-MASTER-SETUP -->`.
- Seção "Roteamento de modelos" no bloco gerenciado de `claude/CLAUDE.md`.
- `manifest.json` → `claude.agents` (nome e modelo de cada agente) e `claude.settingsModel` (`sonnet`).
- `installer/lib/settings-model.mjs` → grava ou remove a chave `model` preservando o resto do `settings.json`.

## Comportamento do instalador

- **Agentes:** arquivo idêntico ao do repositório não é regravado (`ok`). Arquivo gerenciado e diferente é atualizado. Arquivo pessoal com o mesmo nome é mantido, com aviso; `-Force` substitui.
- **Modelo padrão:** gravado só se o `settings.json` não tiver `model`. Uma escolha pessoal é mantida; `-Force` substitui. As outras chaves (hooks do RTK, env, plugins, tema) não mudam.
- **Backup:** antes de gravar, `backup.ps1` copia também os três agentes.
- **Rollback:** remove ou restaura só os agentes criados pelo setup. Retira `model` apenas quando o backup não tinha essa chave e o valor ainda é `sonnet`.
- **Doctor:** confere cada agente (nome, modelo e se é gerenciado) e informa o modelo padrão.

## Verificar qual modelo rodou

```powershell
claude -p "<tarefa>" --output-format json | node -e "let s='';process.stdin.on('data',d=>s+=d).on('end',()=>{const j=JSON.parse(s);console.log(Object.keys(j.modelUsage),j.subagent_stats.by_type)})"
```

`modelUsage` lista os modelos realmente usados (incluindo subagentes) e `subagent_stats.by_type` mostra quais agentes foram chamados. Dentro de uma sessão, `/usage` mostra o uso por modelo.

Resultados validados em 01/12/2026 (Claude Code 2.1.332):

| Cenário | Modelos | Subagente |
|---|---|---|
| Troca de texto | Sonnet | nenhum |
| Funcionalidade frontend | Sonnet | nenhum |
| Análise de auth, concorrência e Supabase/RLS | Sonnet + Opus | `opus-architect` (automático) |
| Consulta pontual pedida ao `haiku-scout` | Sonnet + Haiku | `haiku-scout` |

## Limitações

- **O modelo da sessão principal não muda sozinho.** Só os subagentes trocam de modelo, e `/model` ou `--model` têm prioridade sobre o `settings.json`.
- **Delegar é decisão do modelo,** com base na descrição de cada agente. Para forçar, peça o agente pelo nome (por exemplo, "use o opus-architect").
- **Consultas simples costumam ficar no Sonnet,** que faz um Grep mais barato do que abrir um subagente. O `haiku-scout` compensa em leituras maiores de logs ou arquivos, ou quando é pedido.
- **O `Explore` embutido usa o modelo da sessão, não o Haiku.**
- **Agentes novos ou alterados só valem em sessões novas,** tanto no CLI quanto no app desktop.
- **O `claude -p` no terminal usa o login da CLI,** que é separado do login do app desktop.
