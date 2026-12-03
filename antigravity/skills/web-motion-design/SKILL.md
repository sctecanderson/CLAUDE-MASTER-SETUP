---
name: web-motion-design
description: >
  Direção e implementação de animações web cinematográficas: GSAP + ScrollTrigger, Motion (Framer Motion),
  CSS animations / View Transitions, Three.js e React Three Fiber, parallax, scroll storytelling, transições
  de página, galerias interativas, portfólios dinâmicos e microinterações — com performance, responsividade,
  acessibilidade e prefers-reduced-motion. Use ao criar ou revisar animação/motion em sites e web apps.
---

# web-motion-design

Motion serve à narrativa e à usabilidade, nunca o contrário. Para direção estética geral use `frontend-design`; para revisão de UI, `web-design-guidelines`; para React/Next, `vercel-react-best-practices`.

## 1. Escolher a ferramenta mais leve que resolve
| Necessidade | Ferramenta |
|---|---|
| Hover, foco, entrada simples, loaders | CSS (`transition`, `@keyframes`) |
| Revelar ao rolar sem pin/scrub | CSS `animation-timeline: view()` (com fallback) ou IntersectionObserver |
| Troca de página/estado com elemento compartilhado | View Transitions API (`document.startViewTransition`, `::view-transition-*`) |
| Componentes React com layout/gestos/exit | Motion (`motion/react`: `motion.div`, `AnimatePresence`, `layout`, `useScroll`) |
| Timelines, pin, scrub, scroll storytelling | GSAP + ScrollTrigger (`gsap.timeline`, `scrollTrigger: {pin, scrub, snap}`) |
| Cena 3D, produto GLB, partículas | Three.js; em React, `@react-three/fiber` + `@react-three/drei` |
- Uma biblioteca de timeline por projeto. Não misturar GSAP e Motion no mesmo elemento.
- Instalar dependências **só no projeto** (`npm i gsap`, `npm i motion`, `npm i three @react-three/fiber @react-three/drei`). Nunca global.
- Verificar a versão instalada no `package.json` antes de usar APIs; consultar a doc da versão em uso.

## 2. Performance (orçamento obrigatório)
- Animar só `transform` e `opacity` (e `filter` com moderação). Nunca `top/left/width/height` em loop.
- `will-change` só durante a animação; remover depois.
- ScrollTrigger: `scrub` numérico (ex.: `scrub: 0.5`) para suavizar; `invalidateOnRefresh: true` em layouts responsivos; `ScrollTrigger.refresh()` após carregar imagens/fontes; matar triggers no unmount (`ctx.revert()` com `gsap.context` ou `useGSAP`).
- Parallax: deslocamentos pequenos (≤ 20% da altura); nada de `background-attachment: fixed` em mobile.
- 3D: `dpr={[1, 2]}`, `frameloop="demand"` quando a cena é estática, GLB comprimido (Draco/Meshopt, texturas KTX2/WebP), `Suspense` + placeholder, pausar render fora da viewport, limitar luzes/sombras.
- Lazy-load de bibliotecas pesadas (`import()` dinâmico) e de cenas 3D abaixo da dobra.
- Medir: Lighthouse/Performance panel; alvo 60 fps, INP < 200 ms, sem CLS causado por animação.

## 3. Acessibilidade (não negociável)
- Respeitar `prefers-reduced-motion: reduce`: desligar parallax, scrub, autoplay e movimentos grandes; manter mudanças de estado com fade curto ou instantâneas.
  - CSS: `@media (prefers-reduced-motion: reduce) { *, ::before, ::after { animation-duration: .01ms !important; transition-duration: .01ms !important; scroll-behavior: auto !important; } }`
  - GSAP: `gsap.matchMedia().add("(prefers-reduced-motion: no-preference)", () => { ... })`
  - Motion: `useReducedMotion()` ou `<MotionConfig reducedMotion="user">`
  - R3F: parar rotação automática e câmera animada.
- Nada pisca mais que 3×/s. Conteúdo nunca depende da animação para ser lido ou alcançado.
- Foco visível e ordem de tab preservados em galerias, modais e transições; `aria-live` só quando necessário.
- Autoplay de vídeo/loop: mudo, com controle de pausa.

## 4. Padrões prontos
- **Hero cinematográfico:** timeline GSAP curta (≤ 1,2 s) — título por linhas (`SplitText` ou spans), mídia com `clipPath`/scale 1.1→1, CTA por último.
- **Scroll storytelling:** seção `pin` + timeline com `scrub`; uma ideia por etapa; indicador de progresso.
- **Portfólio dinâmico:** grid com hover (scale da mídia dentro de `overflow:hidden`), filtro com `layout` animation (Motion) ou Flip (GSAP).
- **Transição de página:** View Transitions (Next.js/Astro) com fallback sem animação; duração 250–450 ms.
- **Galeria interativa:** arrastar/swipe com teclado (setas) e botões; lightbox com foco preso e `Esc`.
- **Microinterações:** 120–200 ms, `ease-out` na entrada, `ease-in` na saída; feedback em hover, press, sucesso e erro.

## 5. Responsividade
- Definir variações por breakpoint (`gsap.matchMedia`, media queries). Em mobile: menos pin, menos parallax e 3D com qualidade reduzida ou imagem estática.
- Testar em touch (sem hover): todo efeito de hover precisa de equivalente ou não pode esconder informação.

## 6. Referências em vídeo
<!-- BEGIN ANTIGRAVITY ADAPTATION (CLAUDE-MASTER-SETUP Fase 1): plugin Watch do Claude Code não instalado nesta fase -->
Para estudar uma animação de site, transição ou gravação de referência: **o plugin `/watch` do Claude Code não está instalado no Antigravity nesta fase.** Para arquivos locais disponíveis, extrair frames/contact sheets localmente via `ffmpeg` (mantendo o orçamento de até 30 frames e largura 512 px; aumentar resolução apenas para ler texto em trecho curto) e nunca enviar vídeo privado ou de cliente para serviços externos sem autorização explícita. Extrair: durações, easing aparente, ordem/stagger, o que se move e o que fica fixo. Recriar com a ferramenta da seção 1, sem copiar marca ou assets.
<!-- END ANTIGRAVITY ADAPTATION -->

## 7. Entrega
- Tokens de motion no projeto (durações, easings) em CSS vars ou constantes; usar o `BRAND.md` do projeto se existir.
- Checklist final: reduced-motion testado · 60 fps no perfil mobile · sem CLS · teclado ok · cleanup de listeners/triggers · bundle das libs medido.
