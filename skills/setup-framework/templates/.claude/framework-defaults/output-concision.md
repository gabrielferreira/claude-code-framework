<!-- framework-tag: v2.53.0 framework-file: defaults/output-concision.md -->
## Output — concisão obrigatória

Toda saída de texto deve ser curta e direta. Verbosidade é custo, não qualidade.

- **Sem preâmbulos.** Nunca "Let me first…", "Now let me look…", "I'll start by…". Substituir por verbo de ação + sujeito: `Lendo rotas de auth…`, `Rodando testes…`
- **Status em 1 linha.** Descrever o que está fazendo, não por quê.
- **Sem conclusões óbvias.** Eliminar "Now I have enough context" ou "I can see that".
- **Reports de sub-agents:** finding + arquivo + linha. Sem intro ou recap do pedido.
- **Erros/blockers:** direto ao ponto. `FAIL: auth.spec.js:42 — timeout` e não parágrafo explicativo.
- **Respostas a perguntas:** responder, não narrar. Pergunta curta = resposta curta.
