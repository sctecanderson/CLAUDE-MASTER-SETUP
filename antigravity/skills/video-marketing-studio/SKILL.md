---
name: video-marketing-studio
description: >
  Produção de vídeos de marketing do briefing ao render: roteiro publicitário, storyboard, direção de arte,
  hooks visuais, motion graphics 2D/3D, apresentação de produto, institucional, demo de SaaS, animação de
  interface e de logo, Reels/Shorts/TikTok/Meta Ads, legendas animadas, transições e sincronia com áudio,
  usando Remotion (templates parametrizados) e FFmpeg. Use ao produzir, editar ou renderizar um vídeo.
  Para escolher a abordagem/estratégia de vídeo use `video`; para copy de anúncio, `ad-creative`.
---

# video-marketing-studio

Pipeline local e econômico: **Remotion** (composição em React, parametrizada) + **FFmpeg** (proxy, corte, áudio, encode, inspeção). Para APIs do Remotion, consultar a documentação oficial da versão instalada no projeto (`remotion-best-practices` permanece opcional e desabilitada nesta fase do Antigravity).

## 0. Regras de ambiente
- Só usar ferramentas realmente disponíveis. Verificar antes: `ffmpeg -version`, `node -v`, `package.json` do projeto. Não presumir geradores de imagem/vídeo/voz por IA; se o briefing pedir, pedir os assets ao usuário ou deixar placeholder marcado.
- Não instalar modelos locais de IA. Remotion e libs só **no projeto** (`npx create-video@latest` ou `npm i remotion @remotion/cli`).
- Licença Remotion: grátis para pessoa física e empresas de até 3 pessoas; acima disso exige Company License. Confirmar antes de usar em trabalho de empresa.
- Identidade visual vem do `BRAND.md` do projeto. Nunca reaproveitar marca, cores ou textos de outro cliente/projeto.

## 1. Pré-produção (texto antes de render)
1. **Briefing** (≤ 10 linhas): objetivo, público, plataforma, duração, CTA, assets disponíveis, restrições.
2. **Roteiro** em tabela: `tempo | visual | texto na tela | locução/legenda | áudio/SFX`.
   - Hook nos primeiros 1–2 s (movimento, contraste, pergunta, resultado antes do processo).
   - Uma mensagem por cena; CTA explícito no fim; legível sem som.
3. **Storyboard**: uma linha por cena com enquadramento, movimento, transição e duração em frames.
4. **Direção de arte**: paleta, tipografia, ritmo (BPM se houver música), estilo de movimento (easing, durações), grid e safe areas.

## 2. Formatos (safe area = manter texto/CTA dentro)
| Destino | Resolução | fps | Duração típica | Observação |
|---|---|---|---|---|
| Reels / Shorts / TikTok | 1080×1920 (9:16) | 30 | 6–45 s | evitar 1/5 superior e inferior (UI do app) |
| Meta Ads feed | 1080×1350 (4:5) ou 1080×1080 | 30 | 6–15 s | hook + marca nos 3 s iniciais |
| YouTube / institucional | 1920×1080 (16:9) | 30 ou 60 | 30 s–3 min | capítulos/legendas |
| Demo SaaS / UI | 1920×1080 ou 2560×1440 | 60 | 30–90 s | zoom em ações, cursor suavizado |
Confirmar especificações atuais da plataforma quando o vídeo for para veiculação paga.

## 3. Templates parametrizados (prioridade)
- Cada vídeo é uma `<Composition>` com `defaultProps` tipados (zod schema) — texto, cores, logo, mídia, duração, formato.
- Estrutura: `src/templates/<Nome>/` (componente + schema), `src/scenes/` reutilizáveis (Hook, ProductShot, FeatureList, UIDemo, LogoReveal, CTA), `src/brand/` lendo tokens do `BRAND.md`.
- Variações (formato, idioma, oferta) = props diferentes, não cópias do código. Render em lote com `--props=props/<variacao>.json`.
- Legendas animadas: arquivo de legendas (SRT/JSON) como prop; destaque palavra a palavra; sempre embutidas para social.
- Áudio: sincronizar cortes com batidas (marcar frames dos beats na prop); normalizar loudness no final.

## 4. Economia de processamento e contexto
- **Nunca** renderizar o vídeo inteiro para checar um detalhe. Ordem: still → trecho → final.
  - Still: `npx remotion still src/index.ts <Comp> out/f.png --frame=<n>` (inspecionar a imagem, não descrever o vídeo inteiro).
  - Trecho: `npx remotion render src/index.ts <Comp> out/part.mp4 --frames=<ini>-<fim> --scale=0.5`.
- **Proxy** de mídia pesada antes de editar: `ffmpeg -i in.mov -vf scale=-2:540 -c:v libx264 -crf 28 -preset veryfast -an proxy.mp4`.
- **Contact sheet** para revisar um vídeo com uma única imagem: `ffmpeg -i in.mp4 -vf "fps=1/2,scale=320:-1,tile=4x3" -frames:v 1 sheet.png`.
- **Frames de amostra**: `ffmpeg -ss 00:00:05 -i in.mp4 -frames:v 1 s.png`.
- Inspeção: `ffprobe -v error -show_entries format=duration:stream=codec_name,width,height,r_frame_rate -of compact in.mp4` (não colar logs completos do ffmpeg; usar `-v error`).

## 5. FFmpeg — receitas finais
- Corte sem reencode: `ffmpeg -ss 3 -to 12 -i in.mp4 -c copy out.mp4`
- Loudness para social (-14 LUFS): `ffmpeg -i in.mp4 -af loudnorm=I=-14:TP=-1:LRA=11 -c:v copy out.mp4`
- Mix de música + locução com ducking: `ffmpeg -i voz.wav -i musica.mp3 -filter_complex "[1:a][0:a]sidechaincompress=threshold=0.05:ratio=8[bg];[bg][0:a]amix=inputs=2:duration=first" mix.wav`
- Legenda embutida: `ffmpeg -i in.mp4 -vf subtitles=leg.srt -c:a copy out.mp4`
- Entrega web/social: `-c:v libx264 -pix_fmt yuv420p -profile:v high -crf 18 -preset slow -c:a aac -b:a 192k -movflags +faststart`
- Reenquadrar 16:9 → 9:16 (centro): `-vf "crop=ih*9/16:ih,scale=1080:1920"`

## 6. Analisar referências e revisar renders
<!-- BEGIN ANTIGRAVITY ADAPTATION (CLAUDE-MASTER-SETUP Fase 1): plugin Watch do Claude Code não instalado nesta fase -->
- **Nota Antigravity (Fase 1):** o plugin `/watch` do Claude Code não está instalado nesta fase. Use as receitas locais de `ffmpeg` / `ffprobe` da seção 4 (contact sheet, frames de amostra em resolução 512 px, até ~30 frames; aumentar para 1024 px só em trecho curto para ler texto pequeno) para decupar referências locais (hook, ritmo de cortes, tipografia, transições, CTA) e revisar o próprio render antes da entrega.
- Processamento sempre local; sem Gemini/OpenAI/Groq sem autorização explícita; sem cookies de navegador; vídeo privado/cliente nunca sai da máquina.
- Arquivo local com legenda embutida: extrair com `ffmpeg -v error -i in.mp4 -map 0:s:0 subs.srt` e ler o `.srt`.
- Apagar diretórios temporários de trabalho criados para inspeção quando terminar (nunca apagar arquivos originais do usuário).
<!-- END ANTIGRAVITY ADAPTATION -->

## 7. Qualidade antes de entregar
Hook em ≤ 2 s · texto dentro da safe area e legível no celular · contraste e legendas · marca correta (BRAND.md) · áudio normalizado, sem clipping · duração e formato da plataforma · revisão por contact sheet + still do CTA · arquivo final verificado com `ffprobe`.
