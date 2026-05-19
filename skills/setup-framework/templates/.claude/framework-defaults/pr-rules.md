<!-- framework-tag: v2.51.0 framework-file: defaults/pr-rules.md -->
## Entrega via Pull Request (obrigatorio)

Sessoes de trabalho NUNCA fazem push direto para `main` (ou branch principal). Toda entrega e via Pull Request.

### Fluxo

1. Trabalhar na branch da feature/fix (ex: `feat/xyz`, `fix/abc`)
2. Ao concluir: abrir PR seguindo o formato de `docs/GIT_CONVENTIONS.md`
3. Aguardar review/CI (nao fazer merge do proprio PR, a menos que o time permita explicitamente)

### Regras absolutas

- **NUNCA `git push` direto para `main`.** Sempre via PR.
- **NUNCA `git push --force` para `main`.** Sem excecoes.
- Se o projeto usa branch `develop`, mesma regra: nunca push direto, sempre PR.

> Formato do PR específico do projeto fica fora deste default — adaptar no CLAUDE.md ou via `.github/pull_request_template.md`. Convenções gerais em `docs/GIT_CONVENTIONS.md`.
