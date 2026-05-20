<!-- framework-tag: v2.52.0 framework-file: defaults/pre-commit-gates.md -->
## Antes de commitar (obrigatório)

Aplicar a skill **Definition of Done** (`.claude/skills/definition-of-done/README.md`). Checklist universal + por tipo de entrega vive lá.

**Gates mínimos (executar de fato, não apenas declarar):**

1. **Testes passando** — comando definido em `## Comandos`, zero falhas
2. **Coverage** — comando de coverage, X% nos módulos críticos (ver `## Testes e coverage`)
3. **verify.sh** — `bash scripts/verify.sh` zero ❌
4. **Spec verificada** — cada critério de aceitação confirmado no código, 1 por 1

**REGRA ABSOLUTA:** os gates acima devem ser **EXECUTADOS** (tool calls reais), não apenas declarados. "Rodei verify.sh" sem ter chamado Bash é violação. Na dúvida, rodar de novo.

> Detalhes completos (verificação de spec, status parcial, docs, regras novas) → skill `definition-of-done`.
