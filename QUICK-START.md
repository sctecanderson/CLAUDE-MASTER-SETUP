# QUICK-START

```powershell
# Diagnóstico rápido (somente leitura)
powershell -ExecutionPolicy Bypass -File installer\doctor.ps1 -Profile home      # ou -Profile work

# Reaplicar configs do repositório / atualizar pacotes
powershell -ExecutionPolicy Bypass -File installer\update.ps1 -Profile home [-Packages]

# Backup e rollback
powershell -ExecutionPolicy Bypass -File installer\backup.ps1
powershell -ExecutionPolicy Bypass -File installer\rollback.ps1 -DryRun

# Novo projeto (não sobrescreve nada)
powershell -ExecutionPolicy Bypass -File installer\new-project-memory.ps1 -Path <pasta-do-projeto> -Name "<Nome>"
```

**Dentro do Claude Code**

| Quero… | Comando |
|---|---|
| Análise complexa no Opus (diagnóstico + plano) | "use o opus-architect para …" (também delega sozinho) |
| Consulta pontual barata no Haiku | "use o haiku-scout para achar …" |
| Ver uso por modelo | `/usage` · detalhes em `MODEL-ROUTING.md` |
| Mudar o nível de economia | `/token-discipline eco` · `balanced` (padrão) · `quality` · `status` |
| Respostas bem curtas | `/caveman` · desligar: "stop caveman" |
| Analisar um vídeo | `/watch <arquivo ou URL> --max-frames 30 --resolution 512` |
| Ler texto pequeno no vídeo | `/watch <arquivo> --start 00:10 --end 00:14 --resolution 1024` |
| Posicionamento antes do marketing | peça "contexto de produto" → `product-marketing` |
| Revisar uma UI | "revise minha UI" → `web-design-guidelines` |

**Terminal**

| Quero… | Comando |
|---|---|
| Ver a economia do RTK | `rtk gain` · `rtk gain --daily` |
| Saída bruta de um comando | `rtk bypass <cmd>` ou `RTK_DISABLED=1 <cmd>` |
| Recuperar saída truncada | `rtk recall <hash>` |
| Inspecionar um vídeo | `ffprobe -v error -show_entries format=duration:stream=codec_name,width,height -of compact <arq>` |
| Contact sheet de um vídeo | `ffmpeg -i <arq> -vf "fps=1/2,scale=320:-1,tile=4x3" -frames:v 1 sheet.png` |

Regras: dependências web/vídeo só dentro do projeto · marca só do `docs\BRAND.md` do projeto · nada de APIs externas no Watch sem autorização.
