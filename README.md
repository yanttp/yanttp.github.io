# site-yantorres

Página pessoal de Yan Torres (PPGSis — UFC), publicada via GitHub Pages.
SPA de página única — navegação via JavaScript, sem recarregar a página, com URL própria por
seção (ex.: `#/disciplinas/analise-dados/materiais/aula01`).

## Estrutura

```
├── index.html
├── assets/
│   ├── css/style.css       # identidade visual (verde-floresta + dourado)
│   ├── js/app.js            # roteador, abas da disciplina, gráfico de PCA 3D interativo
│   └── materiais/
│       └── aula01/
│           ├── slide.pdf    # PLACEHOLDER — substituir pelo slide real
│           └── script.R     # PLACEHOLDER — substituir pelo script real
└── README.md
```

## Como publicar (GitHub Pages)

1. Crie um repositório no GitHub (ex.: `site-yantorres`), público.
2. Suba todo o conteúdo desta pasta para a branch `main`.
3. Em **Settings → Pages**, em **Source**, selecione a branch `main` e a pasta `/ (root)`.
4. Em alguns minutos a URL pública fica disponível
   (algo como `https://yanttp.github.io/site-yantorres/`).

## O que ainda falta preencher

- **Bibliografia** da disciplina CHS0037 (aba Disciplinas → Análise de Dados → Bibliografia) —
  ainda com 3 itens placeholder.
- **slide.pdf** e **script.R** reais da Aula 01, em `assets/materiais/aula01/`.
- Confirme se o repositório `projeto-CHS0037` está marcado como **template** em
  Settings → Template repository — sem isso, o botão "Usar o template no GitHub" (que aponta
  para `/generate`) retorna erro 404.

## Onde editar cada coisa

- **Textos**: diretamente no `index.html`, dentro da `<section>` de cada view (`id="view-..."`).
- **Cores/tipografia**: bloco `:root` no topo do `assets/css/style.css`.
- **Tamanho da fonte base**: `font-size` no seletor `body` em `style.css`.
- **Abas/menus**: lógica em `assets/js/app.js` — o HTML de cada aba já existe no `index.html`,
  o JS só mostra/esconde.
