<!-- framework-tag: v2.56.0 framework-file: defaults/proactive-verification.md -->
## Verificação proativa (antes de implementar)

Antes da primeira linha de código:
1. Ler a spec do item (em `.claude/specs/` ou via Notion MCP).
2. Abrir os arquivos que a spec menciona; comparar contratos/schemas declarados vs código atual.
3. Listar divergências encontradas.
4. **Se houver divergência:** atualizar a spec primeiro; não silenciar.

Para automatizar essa verificação em Médio+, invocar o agent `spec-validator` (ver `## Agents` no CLAUDE.md).

> Invocações automáticas adicionais (skills/agents por domínio): adicionar entradas customizadas no CLAUDE.md após esta linha de `@import`.
