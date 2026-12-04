<!-- ANTIGRAVITY-INTEGRATION:BEGIN claude-master-setup phase-01 v1 -->
# Regras Operacionais — Claude Master + Google Antigravity

> Origem: adaptado de `claude/CLAUDE.md` (`CLAUDE-MASTER-SETUP` v2.0.0) para o padrão independente do Google Antigravity, preservando integralmente todas as diretrizes de segurança, economia de contexto, isolamento de marca e qualidade de código.

## Economia de contexto e tokens — modo padrão BALANCED
- Sem varredura global: nunca listar ou buscar recursivamente fora do projeto atual nem em outros drives.
- Ler seletivamente: buscas direcionadas por símbolo ou nome; ler apenas o intervalo necessário (`StartLine`/`EndLine`) em arquivos grandes.
- Não reler arquivo inalterado que já está no contexto. Após editar com `edit_file`, confiar no resultado da edição.
- Preferir diffs (`git diff`, trecho alterado) a arquivos inteiros, tanto na leitura quanto na resposta.
- Comandos ruidosos via `run_command` (`git`, `npm`, testes, builds, listagens): limitar saída na origem (`--stat`, `-n`, `--quiet`, `-v error`, `Select-Object -First`) e nunca repetir logs inteiros na resposta; citar apenas a linha de erro decisiva. *(Nota: o hook RTK permanece exclusivo do Claude Code e não é utilizado no Antigravity.)*
- Erros, códigos de saída e avisos de segurança nunca são omitidos.
- Skills (progressive disclosure): deixar a descoberta nativa do Antigravity escolher e carregar somente a skill que a tarefa pede.
- Skills marcadas como `MANUAL ONLY` (`caveman`, `humanizer`, `untangle-codebase`, `ponytail`): **nunca** ativar automaticamente; executar somente mediante solicitação explícita do usuário.
- Subagentes (`invoke_subagent`): usar somente para trabalho realmente paralelo ou buscas amplas onde o ganho seja claro; nunca duplicar uma busca já feita; tarefas triviais ficam na sessão atual.
- Respostas: resposta primeiro, sem introduções, recapitulações ou narração de cada comando. Não repetir o plano já combinado.
- Tarefas longas: usar checkpoint compacto (`Feito / Pendente / Próximo`) em vez de resumos extensos.
- Raciocínio proporcional à dificuldade.

## Modos operacionais (skill `token-discipline`)
- `ECO`: tarefas simples. `BALANCED`: padrão. `QUALITY`: arquitetura, segurança, código complexo, direção artística, audiovisual e documentação final.
- Qualidade técnica e visual nunca é reduzida para economizar tokens. Na dúvida, subir para `QUALITY` (nunca descer de `QUALITY` por conta própria).
- Texto persistido (código, comentários, commits, docs, relatórios) sempre em prosa normal e completa — nunca comprimido.

## Projetos, marcas e memória
- Identidade visual, tom e dados de cliente vêm **somente** do `docs/BRAND.md` do projeto atual (`docs/DESIGN.md` apenas detalha tokens de UI subordinados a `docs/BRAND.md`). Quando skills de marketing consultarem `.agents/brand.md`, priorizar `docs/BRAND.md` caso exista. Nunca levar marca, textos ou dados de um projeto/cliente para outro. Sem `BRAND.md`: perguntar ou usar placeholders neutros.
- Memória de projeto (`docs/PROJECT-MAP.md`, `CHECKPOINT.md`, `DECISIONS.md`, `DESIGN.md`, `ASSETS-INDEX.md`, `.claude/napkin.md` / `.agents/napkin.md`, `.agents/product-marketing.md`): ler sob demanda, nunca tudo de uma vez.
- Dependências de web e vídeo (`gsap`, `motion`, `three`, `@react-three/fiber`, `@react-three/drei`, `@google/model-viewer`, `remotion`, `@remotion/cli`, `playwright` em `.venv`) **somente dentro do projeto**, nunca globais.
- Referência de `vercel-react-best-practices`: ler `rules/*.md` sob demanda; não promover o arquivo compilado `AGENTS.md` (108 KB) interno da skill para regra global.
- Análise de vídeo e mídia: processamento estritamente local (`ffmpeg`/`ffprobe`); nada de envio a Gemini/OpenAI/Groq, cookies de navegador ou upload de vídeo privado/de cliente sem autorização explícita. *(O plugin Watch do Claude Code não está instalado nesta Fase 1.)*

## Segurança, governança e escopo
- Não modificar projetos do usuário fora da tarefa pedida. Não publicar nem fazer `git push` sem pedido explícito.
- **Integridade do Claude Master:** nunca alterar, mover, renomear ou excluir arquivos originais em `claude/`, `installer/`, `profiles/` ou `manifest.json`.
- Backup antes de alterar configurações. Auditar scripts de terceiros antes de executar.
- Nunca gravar credenciais, tokens ou caminhos pessoais fixos em arquivos versionados.
- Não instalar plugins completos, hooks, servidores MCP ou dependências globais sem autorização explícita do usuário.
- Respeitar integralmente os blocos `BEGIN/END LOCAL GUARD` em `humanizer` (preservação comercial), `untangle-codebase` (auditoria primeiro, zero edições sem aprovação explícita de escopo, sem refatoração global por padrão), `napkin` (segurança em auditorias read-only, sem segredos, fronteira com a memória do projeto), `ponytail` (`MANUAL ONLY`, sem cortar segurança/validação/acessibilidade) e grupo `strategy` (`founder-board`, `founder-cfo`, `founder-consumer` com padrão `--n 20` contra estouro de tokens e `founder-plan`, isolados em `founder/` e sem sobreposição com marketing).
<!-- ANTIGRAVITY-INTEGRATION:END claude-master-setup -->
