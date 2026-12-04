# DESIGN — {{PROJETO}}

> **Regra soberana de marca:** `docs/BRAND.md` deste projeto é a **única fonte da verdade** para identidade visual, voz, cores, tipografia e posicionamento da marca. Este arquivo traduz `docs/BRAND.md` em tokens operacionais de interface (formato neutro de 9 seções inspirado na especificação `DESIGN.md` / Google Stitch). **Nunca** copie marcas, logos, fontes proprietárias ou sistemas visuais de terceiros para projetos de clientes.

## 1. Tema Visual e Atmosfera
- Direção estética geral (derivada de `docs/BRAND.md`): `{{ex.: editorial minimalista / industrial técnico / acolhedor orgânico}}`
- Contraste e densidade de informação: `{{ex.: alto contraste, espaçamento generoso}}`
- Referência de tom visual: `{{o que a interface deve transmitir em 1–2 frases}}`

## 2. Paleta de Cores e Papéis Semânticos
*(Usar exclusivamente os valores definidos em `docs/BRAND.md`.)*
- **Canvas / Background primário:** `{{HEX}}` — uso principal
- **Superfície / Card:** `{{HEX}}` — superfícies elevadas ou delimitadas
- **Texto primário:** `{{HEX}}` — contraste mínimo WCAG AA (4,5:1)
- **Texto secundário / Muted:** `{{HEX}}`
- **Cor de acento / CTA primário:** `{{HEX}}` — uso disciplinado para ação principal
- **Bordas / Divisores:** `{{HEX}}`
- **Estados semânticos:** Sucesso `{{HEX}}` · Alerta `{{HEX}}` · Erro `{{HEX}}` · Info `{{HEX}}`

## 3. Tipografia e Hierarquia
- **Display / Títulos:** `{{Família, pesos, tracking, line-height}}`
- **Corpo / UI:** `{{Família, tamanho base, line-height, largura máx. <= 75–80 ch}}`
- **Dados / Código (se aplicável):** `{{Família monospace}}`
- **Escala tipográfica:** `{{ex.: H1 / H2 / H3 / Body / Small / Caption}}`

## 4. Layout, Grid e Espaçamento
- Largura máxima de container: `{{ex.: 1200px / 1280px}}`
- Sistema de grid e colunas (desktop / tablet / mobile): `{{ex.: 12 / 8 / 4 colunas}}`
- Escala de espaçamento (base `4px` ou `8px`): `{{tokens de padding/gap/section-gap}}`
- Alinhamento predominante: `{{esquerda / centralizado apenas onde justificado}}`

## 5. Profundidade, Bordas e Elevação
- Estratégia de superfície: `{{ex.: bordas 1px nítidas sem sombra pesada / sombras sutis em camadas}}`
- Raio de borda (`border-radius`): `{{valores por hierarquia: botões, inputs, cards, modais}}`
- Camadas (`z-index`): `{{base, sticky, dropdown, modal, toast}}`

## 6. Componentes e Estados Interativos
- **Botão primário / secundário / ghost:** forma, padding, `hover`, `active`, `focus-visible`, `disabled`
- **Inputs e formulários:** altura, borda, rótulo acessível, estado de foco e mensagem de erro inline
- **Cards e tabelas:** estrutura, proporção de mídia (`aspect-ratio` fixo contra CLS)
- **Motion:** durações e easings conforme `web-motion-design`, respeitando `prefers-reduced-motion: reduce`

## 7. Do's e Don'ts (Guardrails de Qualidade)
- **Fazer:** manter foco visual único por dobra, contraste AA, navegação completa por teclado, foco visível.
- **Evitar:** templates genéricos de IA (gradientes decorativos sem propósito, excesso de badges/eyebrows em caixa alta, sombras idênticas em tudo, copiar identidade visual de outras marcas).

## 8. Comportamento Responsivo
- Breakpoints: `{{ex.: sm 640px · md 768px · lg 1024px · xl 1280px}}`
- Adaptações touch/mobile: alvos de toque `>= 44×44px`, sem informação oculta dependente de hover, tipografia fluida.

## 9. Guia de Uso para Agentes
- Ler `docs/BRAND.md` antes deste arquivo; em caso de conflito, **`docs/BRAND.md` sempre prevalece**.
- Ler este arquivo sob demanda apenas em tarefas de UI/design/frontend/vídeo.
- Ao atualizar tokens no código, manter este arquivo sincronizado (sem duplicar código CSS inteiro aqui).
