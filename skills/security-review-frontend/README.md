---
name: security-review-frontend
description: Checklist pré-commit de seguranca em componentes, fetches e renderizacao no frontend
trigger: Vai criar/modificar componente, view ou fetch no frontend?
default-required: always
user_invocable: false
---
<!-- framework-tag: v2.55.0 framework-file: skills/security-review-frontend/README.md -->
# Skill: Security Review (Frontend)

> Checklist para quem está **escrevendo** código frontend — guidance pré-commit.
>
> **Backend:** ver skill `.claude/skills/security-review-backend/README.md`.

## Quando usar

- Ao criar componente que renderiza dados dinâmicos
- Ao adicionar fetch, upload ou input do usuário
- Ao modificar lógica que toca `localStorage`/`sessionStorage`
- Ao implementar timer/effect/watcher

## Quando NÃO usar

- Mudanças puramente backend → usar skill `security-review-backend`
- CSS/estilo sem lógica
- Refatoração sem mudança de comportamento

## Regras absolutas

1. **Frontend é decorativo.** Toda validação real é server-side. Validação client-side é UX, não segurança.
2. **Zero secrets no bundle.** Nenhuma API key, JWT secret ou webhook secret no código frontend.
3. **Todo input sanitizado antes de renderizar.** Ex: `escapeHtml(input)` ou auto-escape do framework (React: `{userInput}`, Vue: `{{ userInput }}`). {Adaptar: função de escape do projeto.}

## Checklist

### Inputs e renderização

- [ ] Input sanitizado antes de enviar ao backend
- [ ] `escapeHtml()` em qualquer valor dinâmico renderizado em HTML
- [ ] Nenhum dado sensível em `localStorage` ou `sessionStorage`
- [ ] Arquivos/dados sensíveis limpos da memória após uso

### Upload

- [ ] URLs de upload validadas (magic bytes, extensão, tamanho)
- [ ] Limite de tamanho explícito antes do upload (não confiar só no backend)

### Fetch e async

- [ ] **Todo `fetch()` tem timeout** — AbortController com timeout adequado (ex: 15s API, 30s operações longas). Fetch sem timeout = tela travada
- [ ] **Botão/ação async tem error handling** — async sem try-catch = UI irresponsiva

### Reatividade

- [ ] **Effect/watcher dependencies nunca são expressões** — `[x > 3]` é bug em React/Vue (framework vê boolean, não variável)
- [ ] **Timers com cleanup** — `setTimeout`/`setInterval` precisam de cleanup no unmount

### Configuração

- [ ] Zero URLs/domínios hardcoded — usar variáveis de ambiente do build
- [ ] Build não vaza secrets via source maps em produção

## Padrões de sanitização

{Adaptar com as funções do projeto:}

```
escapeHtml(string)          // escapa <, >, &, ", '
sanitize(inputString)       // remove tags/control chars antes de enviar ao backend
```

## Quando escalar

- Novo fluxo de auth/login na UI → revisar com backend antes
- Mudança que toca renderização de dados sensíveis → conferir o que está exposto no DOM
- Upload de arquivo de usuário → confirmar validação server-side equivalente
