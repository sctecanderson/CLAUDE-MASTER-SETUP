# ENVIRONMENT-REPORT — CLAUDE-MASTER-SETUP

- **Data:** 2026-11-29 (America/Sao_Paulo)
- **Máquina:** Windows 10 Pro 22H2 (10.0.19045) x64 (computador pessoal)
- **Usuário:** `%USERPROFILE%`
- **Etapa:** 4 — base (etapa 2), tokens (etapa 3, `TOKEN-OPTIMIZATION-REPORT.md`), skills profissionais (etapa 4, `PROFESSIONAL-SKILLS-REPORT.md`). Nada publicado.

## 1. Método (zero varredura global)

Auditoria feita com comandos reais no terminal local: `Get-Command`, `--version` de cada ferramenta e leitura do PATH (Machine/User) do registro. Nenhum outro HD, projeto ou pasta pessoal foi acessado. Todas as instalações usaram o **winget** (fonte `winget`, hash do instalador verificado) apontando para os distribuidores oficiais.

## 2. Ferramentas

| Ferramenta | Versão | Caminho | Escopo | Origem |
|---|---|---|---|---|
| Git for Windows | 2.56.1 | `C:\Program Files\Git\cmd\git.exe` | máquina | já instalado (não reinstalado) |
| Claude Code CLI | 2.1.332 | `%LOCALAPPDATA%\Microsoft\WinGet\Links\claude.exe` | usuário | já instalado (não reinstalado) |
| Node.js LTS | v26.13.1 | `C:\Program Files\nodejs\node.exe` | máquina* | `nodejs.org/dist` (`OpenJS.NodeJS.LTS`) |
| npm | 11.20.0 | `C:\Program Files\nodejs\npm.ps1` | — | junto com o Node |
| npm prefix global | — | `%APPDATA%\npm` | usuário | — |
| Python | 3.14.10 | `%LOCALAPPDATA%\Programs\Python\Python314\python.exe` | usuário | `python.org/ftp` (`Python.Python.3.14`) |
| py launcher | — | `%LOCALAPPDATA%\Programs\Python\Launcher\py.exe` | usuário | junto com o Python |
| pip | 26.2.2 | `...\Python314\Scripts\pip.exe` | usuário | junto com o Python |
| FFmpeg / ffprobe / ffplay | 9.1 full_build | `%LOCALAPPDATA%\Microsoft\WinGet\Links\ffmpeg.exe` | usuário | gyan.dev, build listado em ffmpeg.org (`Gyan.FFmpeg`) |
| winget | v1.29.380 | `%LOCALAPPDATA%\Microsoft\WindowsApps\winget.exe` | — | nativo |
| Windows PowerShell | 5.1 | nativo | — | PowerShell 7 não instalado (não solicitado) |
| Claude Desktop | 6.28899.6 | `%APPDATA%\Claude` | usuário | já instalado (não tocado) |
| RTK | 1.2.1 | `%LOCALAPPDATA%\Microsoft\WinGet\Links\rtk.exe` | usuário | etapa 3, `rtk-ai.rtk` |
| ripgrep | 16.0.0 | `%LOCALAPPDATA%\Microsoft\WinGet\Links\rg.exe` | usuário | etapa 3, `BurntSushi.ripgrep.MSVC` (usado por filtros do RTK) |

\* O MSI oficial do Node.js não tem variante por usuário (`--scope user` retorna "Nenhum instalador aplicável"); foi instalado no escopo de máquina.

**Decisões:**
- Python 3.14 em vez de 3.15: a 3.14 tem mais pacotes com wheels prontas. Instalado com `PrependPath=1`, então tem prioridade sobre o atalho da Microsoft Store (`WindowsApps\python.exe`, 0 bytes, que continua no PATH mas fica depois).
- FFmpeg: o ffmpeg.org não publica binários próprios para Windows e indica o build da gyan.dev.

## 3. PATH após as instalações

**Machine:** `system32`, `Windows`, `Wbem`, `WindowsPowerShell\v1.0`, `OpenSSH`, `Program Files\Git\cmd`, **`Program Files\nodejs\`** (novo)

**User (em ordem):**
1. `...\Python314\Scripts\` (novo)
2. `...\Python314\` (novo)
3. `...\Python\Launcher\` (novo)
4. `...\Microsoft\WindowsApps`
5. `...\Microsoft\WinGet\Links` (claude, ffmpeg, ffprobe, ffplay, rtk, rg)
6. `%APPDATA%\npm` (novo, para pacotes npm globais)

> Terminais que já estavam abertos não veem o PATH novo. Feche e abra o terminal (ou o Claude Code) para usá-lo.

## 4. Testes executados (etapa 2)

| Teste | Resultado |
|---|---|
| `node -e "console.log(...)"` | ✅ `node ok x64` |
| `npm -v`, `npm config get prefix` | ✅ 11.20.0 / `%APPDATA%\npm` |
| `python -c "import sys,ssl,sqlite3,venv"` | ✅ OpenSSL 3.5.9 |
| `py --list` | ✅ `-V:3.14 *` |
| `python -m pip --version` | ✅ pip 26.2.2 |
| `ffmpeg`/`ffprobe -version` | ✅ 9.1 |
| Codificação real: `testsrc` → H.264 MP4 (libx264) | ✅ arquivo de 7356 bytes gerado e removido |
| `git --version`, `claude --version` | ✅ 2.56.1 / 2.1.332 |

## 5. Configurações locais

- `~\.claude\`: configurado na etapa 3 — `settings.json` (hook RTK + env), `CLAUDE.md`, `RTK.md`, skills `token-discipline` e `caveman`. Detalhes em `TOKEN-OPTIMIZATION-REPORT.md`.
- `~\.gitconfig`: nome/e-mail do Git ainda não configurados.
- `%APPDATA%\Claude`: dados do app desktop, **não tocado** (contém sessão e credenciais).
- Os projetos existentes não foram modificados.

## 6. Reprodução em outro computador

Implementada em `manifest.json` (pacotes winget, versões mínimas, skills, hashes) + `profiles/home.json` / `profiles/work.json` + `installer/install.ps1`. A instalação é idempotente: comandos já presentes no PATH não são reinstalados.

```powershell
powershell -ExecutionPolicy Bypass -File installer\install.ps1 -Profile home -DryRun   # plano
powershell -ExecutionPolicy Bypass -File installer\install.ps1 -Profile home           # aplicar
powershell -ExecutionPolicy Bypass -File installer\doctor.ps1  -Profile home           # verificar
```

> No PC do trabalho, Node e Git exigem UAC (admin). O perfil `work` pula pacotes de escopo de máquina e indica `Schniz.fnm` como alternativa para o Node.

## 7. Estrutura atual do projeto

```
CLAUDE-MASTER-SETUP/
├─ README.md · VERSION · manifest.json · .gitignore
├─ ENVIRONMENT-REPORT.md · TOKEN-OPTIMIZATION-REPORT.md · PROFESSIONAL-SKILLS-REPORT.md · SKILLS-INDEX.md
├─ profiles/   home.json · work.json
├─ claude/     CLAUDE.md (bloco gerenciado) · skills/ (19 skills, ver SKILLS-INDEX.md)
├─ templates/  project-memory/ (CLAUDE, PROJECT-MAP, CHECKPOINT, DECISIONS, BRAND, ASSETS-INDEX)
└─ installer/  install · doctor · backup · rollback · new-project-memory (.ps1) · lib/
```

Princípios: idempotente · escopo de usuário sempre que possível · backup antes de escrever (`%USERPROFILE%\.claude-backups\<timestamp>`) · mesclar `settings.json` e `CLAUDE.md` em vez de sobrescrever · só `%USERPROFILE%`/`%APPDATA%`, nenhum caminho absoluto no repositório · nunca versionar `.credentials.json`, `.claude.json`, `projects/`, `sessions/`, `history.jsonl`, `*.log`, `.env`.

## 8. Próximos passos (aguardando autorização)

1. Configurar `git config --global user.name/user.email`.
2. Primeiro commit local (repositório já inicializado; sem publicar).
3. Revisar licenças das skills de terceiros sem licença declarada antes de publicar (ver `PROFESSIONAL-SKILLS-REPORT.md`).
4. Criar repositório **privado** no GitHub, somente com a sua autorização.
