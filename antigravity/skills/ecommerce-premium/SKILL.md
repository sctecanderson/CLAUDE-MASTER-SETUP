---
name: ecommerce-premium
description: >
  Lojas virtuais premium: catálogo e listagem, card com imagem fixa + hover, galeria de produto, ficha técnica,
  variações (cor/tamanho/SKU), modelos GLB e visualização 3D, carrinho e checkout, conversão, SEO de produto
  (schema Product/Offer), performance e acessibilidade. Use ao criar ou revisar páginas de loja, PDP ou checkout.
---

# ecommerce-premium

Premium = foco no produto, tipografia e espaçamento generosos, mídia impecável, zero fricção. Combine com `frontend-design` (estética), `web-motion-design` (motion/3D), `cro` (conversão), `copywriting` (textos) e `seo-audit` (SEO).

## 0. Escopo de marca
- Identidade, tom, cores e dados da empresa vêm **somente** do `BRAND.md` e do `ASSETS-INDEX.md` do projeto atual.
- Nunca levar marca, produtos, textos ou dados de um cliente para projeto não relacionado. Sem `BRAND.md`: perguntar ou usar placeholders neutros.

## 1. Dados de produto (modelar antes da UI)
- `Product { id, slug, nome, marca, descricao, categoria, specs[{grupo, rótulo, valor, unidade}], midias[{tipo: img|video|glb, src, alt, ordem, variante?}], variantes[] }`
- `Variant { sku, opções {cor, tamanho...}, preço, preçoPromocional?, estoque, midias? }`
- Opções indisponíveis visíveis mas desabilitadas (com motivo); URL reflete a variante (`?cor=preto&tam=m`) para compartilhar e indexar.

## 2. Catálogo e cards
- Card: imagem principal fixa + segunda imagem no hover (crossfade 200–300 ms, só `opacity`); em touch, sem dependência de hover.
- Proporção fixa (`aspect-ratio`) para evitar CLS; `srcset/sizes`, AVIF/WebP, `loading="lazy"` abaixo da dobra, primeira linha com `fetchpriority="high"`.
- Filtros com contagem, ordenação e estado na URL; paginação ou "carregar mais" acessível (não scroll infinito puro).
- Mostrar preço, variações de cor (swatches com nome acessível) e selo de estoque/novidade com moderação.

## 3. Página de produto (PDP)
- Galeria: miniaturas + principal, zoom (lupa ou lightbox), swipe no mobile, teclado (setas/Esc), vídeo mudo com controle.
- **3D/GLB**: `<model-viewer>` (simples, AR nativo) ou React Three Fiber (cenas customizadas). GLB ≤ ~3–5 MB, Draco/Meshopt, texturas KTX2/WebP, poster estático até carregar, carregar sob demanda (clique/visível), fallback para imagem, `prefers-reduced-motion` sem auto-rotação.
- Bloco de compra acima da dobra: nome, preço, variações, quantidade, CTA primário único, prazo/frete, política de troca.
- Ficha técnica em tabela semântica (`<table>` / `<dl>`) agrupada; comparação entre variantes quando relevante.
- Prova social (avaliações reais), FAQ curto, produtos relacionados.

## 4. Carrinho e checkout
- Mini-cart (drawer) com foco preso e fechamento por `Esc`; atualizar sem recarregar.
- Checkout: mínimo de etapas, compra como convidado, autocomplete correto (`autocomplete="shipping postal-code"` etc.), busca de CEP, validação inline e mensagens de erro claras, resumo sempre visível, custos totais antes do pagamento.
- Pagamento via provedor (Stripe, Mercado Pago, Pagar.me…) com campos hospedados/tokenizados — **nunca** tratar dados de cartão no próprio servidor. Chaves só em variáveis de ambiente.
- Estados: carregando, erro de pagamento, estoque esgotado durante a compra, confirmação com número do pedido.

## 5. Conversão
- Hierarquia: produto > preço > CTA > confiança. Um CTA primário por tela.
- Reduzir dúvidas no ponto de decisão: frete, prazo, troca, segurança, formas de pagamento.
- Medir funil (view_item → add_to_cart → begin_checkout → purchase); testar uma hipótese por vez (`cro`, `ab-testing`).

## 6. SEO
- URLs limpas por produto/categoria, `<title>` e meta description únicos, canonical para variações, breadcrumbs.
- JSON-LD `Product` + `Offer`/`AggregateOffer` (preço, moeda, disponibilidade), `AggregateRating` só com avaliações reais, `BreadcrumbList`.
- Alt descritivo nas imagens; SSR/SSG para listagens e PDPs; sitemap com produtos.

## 7. Performance e acessibilidade (checklist)
LCP < 2,5 s (imagem principal otimizada e priorizada) · INP < 200 ms · CLS < 0,1 · scripts de terceiros adiados · 3D sob demanda · contraste AA · navegação completa por teclado · rótulos em todos os campos · swatches e botões com nome acessível · preço lido corretamente por leitor de tela · respeito a `prefers-reduced-motion`.
