<!-- framework-tag: v2.56.0 framework-file: defaults/pr-rules.md -->
## Entrega via Pull Request (obrigatorio)

**NUNCA push direto para `main` (ou `develop`).** Nem `git push`, nem `--force`, sem exceções. Toda entrega via PR.

Fluxo:
1. Trabalhar em branch própria (`feat/xyz`, `fix/abc`, etc.)
2. Ao concluir: abrir PR seguindo `docs/GIT_CONVENTIONS.md`
3. Aguardar review/CI (não fazer merge do próprio PR, salvo permissão explícita do time)

> Formato do PR específico do projeto: adaptar no CLAUDE.md ou via `.github/pull_request_template.md`.
