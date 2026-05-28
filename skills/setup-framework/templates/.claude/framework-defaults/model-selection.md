<!-- framework-tag: v2.55.0 framework-file: defaults/model-selection.md -->
## Modelos para sub-agents

**Default:** `sonnet`. Cada agent custom define `model:` no frontmatter (sonnet/opus/haiku); override pontual via `model` na chamada do Agent tool tem prioridade máxima.

**Quando subir/descer:**
- **`opus`** se segurança crítica, arquitetura com trade-offs complexos, "pensar como atacante"
- **`haiku`** se só lê e formata (grep/glob em massa, report agregado)
- **`sonnet`** o resto (default)

**Built-in:** Explore = haiku, Plan = sonnet, general-purpose = sonnet. Subir para sonnet/opus quando o caso pede análise mais profunda.
