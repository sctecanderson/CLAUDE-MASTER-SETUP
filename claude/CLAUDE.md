@RTK.md

<!-- CLAUDE-MASTER-SETUP:BEGIN token-discipline v1 -->
# Regras globais (compactas)

## Economia de tokens — modo padrão BALANCED
- Sem varredura global: nunca listar/buscar recursivamente fora do projeto atual nem em outros drives.
- Ler seletivamente: Grep/Glob direcionados por símbolo ou nome; ler só o trecho necessário (offset/limit) em arquivos grandes.
- Não reler arquivo inalterado que já está no contexto. Após editar, confiar no resultado do Edit.
- Preferir diffs (`git diff`, trecho alterado) a arquivos inteiros, na leitura e na resposta.
- Comandos ruidosos (git, npm, testes, builds, listagens): usar o Bash tool, que passa pelo RTK. PowerShell só para tarefas específicas do Windows. Limitar saída (`| tail`, `-n`, `--quiet`) e nunca repetir logs na resposta; citar só a linha de erro decisiva.
- Buscas em conteúdo: preferir o Grep tool nativo. Se a saída do RTK parecer inconsistente ou for decisiva (grep com `-P`/`-l`, regex complexa), confirmar com `rtk bypass <cmd>`.
- Erros, códigos de saída e avisos de segurança nunca são omitidos.
- Skills: deixar a descoberta nativa escolher; carregar só a skill que a tarefa pede.
- Subagentes só para trabalho realmente paralelo, buscas amplas ou roteamento de modelo (seção abaixo); nunca duplicar uma busca já feita.
- Respostas: resposta primeiro, sem introduções, recapitulações ou narração de cada comando. Não repetir o plano já combinado.
- Tarefas longas: checkpoint compacto (feito / pendente / próximo passo) em vez de resumos extensos.
- Raciocínio proporcional à dificuldade.

## Modos (skill `token-discipline`)
- ECO: tarefas simples. BALANCED: padrão. QUALITY: arquitetura, segurança, código complexo, direção artística, audiovisual e documentação.
- Qualidade técnica e visual nunca é reduzida para economizar tokens. Na dúvida, QUALITY.

## Roteamento de modelos (subagentes em `~/.claude/agents`)
- Sessão principal em Sonnet por padrão: frontend, backend convencional, HTML/CSS/TS, componentes, correções simples, docs, testes, ajustes visuais e planos aprovados.
- `opus-architect` (Opus, só leitura): arquitetura, decisões técnicas complexas, refatoração crítica, auditoria de segurança, auth, Supabase/RLS/RPC críticas, concorrência e integridade de dados, bug que persiste após duas tentativas fundamentadas, vários módulos interdependentes, planejamento de alto impacto. Recebe só o contexto necessário; devolve diagnóstico + plano; a sessão principal implementa.
- `sonnet-builder` (Sonnet): implementar plano aprovado quando a sessão principal estiver em Opus.
- `haiku-scout` (Haiku, só leitura): localizar arquivo/função, extrair um dado, classificar, ler log simples, resumo curto. Busca ampla em vários lugares: `Explore`.
- Delegar só quando o ganho for claro: tarefa trivial fica na sessão atual, nunca vai ao Opus. Um subagente por vez, salvo trabalho realmente paralelo. Nada de troca de modelo simulada por prompt.

## Projetos e marcas
- Identidade visual, tom e dados de cliente vêm só do `docs/BRAND.md` do projeto atual (`docs/DESIGN.md` apenas detalha tokens de UI subordinados ao `BRAND.md`). Nunca levar marca, textos ou dados de um projeto/cliente para outro. Sem `BRAND.md`: perguntar ou usar placeholders neutros.
- Memória do projeto (`docs/PROJECT-MAP.md`, `CHECKPOINT.md`, `DECISIONS.md`, `DESIGN.md`, `ASSETS-INDEX.md`, `.claude/napkin.md`): ler sob demanda, nunca tudo de uma vez.
- Dependências de web/vídeo (GSAP, Three.js, Remotion etc.) só dentro do projeto, nunca globais.
- Plugin Watch: só quando a tarefa envolver analisar vídeo (referências visuais, anúncios, animações, motion). Padrão `--max-frames 30 --resolution 512`; mais resolução só para ler texto. Engine local; nada de Gemini/OpenAI/Groq, cookies de navegador ou upload de vídeo privado sem autorização.

## Segurança e escopo
- Não modificar projetos do usuário fora da tarefa pedida. Não publicar nem fazer push sem pedido explícito.
- Backup antes de alterar configurações. Auditar scripts de terceiros antes de executar.
- Nunca gravar credenciais, tokens ou caminhos pessoais fixos em arquivos versionados.
<!-- CLAUDE-MASTER-SETUP:END token-discipline -->
