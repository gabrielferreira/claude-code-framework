<!-- framework-tag: v2.54.0 framework-file: skills/update-framework/phases/04-monorepo.md -->
# Fase 4 — Monorepo (se aplicável)


Se detectou sub-projetos na Fase 0:

Ao atualizar sub-projetos, consultar `## Monorepo` do CLAUDE.md L0 como fonte de verdade para paths e stacks. Se a seção não existir, inferir do SETUP_REPORT.md (fallback).

1. **Para cada sub-projeto desatualizado:**
   - Rodar Fases 1-3 no contexto do sub-projeto
   - **Identificar arquivos pelo path completo**, nunca so pelo nome. `backend/.claude/skills/logging/README.md` e `frontend/.claude/skills/logging/README.md` sao arquivos diferentes que devem ser atualizados independentemente, cada um com os CODE_PATTERNS do seu sub-projeto.
   - **Detectar modelo de distribuicao** (ler do SETUP_REPORT.md ou inferir pela estrutura):
     - Skills/agents na raiz (`.claude/skills/`) → atualizar so na raiz
     - Skills/agents por sub-projeto (`{subdir}/.claude/skills/`) → atualizar em cada um
     - Misto (universais na raiz + especificas por sub-projeto) → atualizar cada uma no lugar certo
   - **verify.sh por sub-projeto:** atualizar cada `{subdir}/scripts/verify.sh` separadamente, com checks da stack e CODE_PATTERNS do sub-projeto. Se existe orquestrador na raiz, atualizar tambem (adicionar novos sub-projetos, remover os que foram deletados).
   - **CODE_PATTERNS por sub-projeto:** rodar Fase 0.6 dentro de cada sub-projeto separadamente. Mesmo sub-projetos na mesma linguagem podem ter padroes diferentes (ex: Go com `elogger` vs Go com `zap`, .NET com `Serilog` vs .NET com `NLog`). Cada sub-projeto tem seus proprios patterns — nunca assumir que mesma linguagem = mesmos padroes.
   - **Categoria 6 por sub-projeto:** validar relevancia no contexto de cada sub-projeto, nao no contexto global. Exemplo: `component-audit` instalado na raiz mas so faz sentido pro frontend — perguntar se quer mover para L2 do frontend
   - **Skills L2 devem ser atualizadas com os CODE_PATTERNS do seu sub-projeto:** ao atualizar uma skill em `backend/.claude/skills/logging/`, usar CODE_PATTERNS de `backend/`, nao da raiz. A sugestao concreta (Categoria 6) deve refletir os padroes reais daquele sub-projeto.

2. **Para cada sub-projeto novo:**
   - Oferecer `/setup-framework` com contexto L2
   - Se o monorepo ja tem skills distribuidas (L2), criar skills para o novo sub-projeto com seus proprios CODE_PATTERNS
   - Se o monorepo tem skills compartilhadas na raiz, perguntar se quer manter compartilhado ou criar L2 para o novo sub-projeto (especialmente se a stack ou padroes sao diferentes)

3. **Detectar mudancas de stack ou padroes em sub-projetos existentes:**
   - Se um sub-projeto antes era so backend e agora tem `pages/` ou `components/` → sugerir skills de frontend
   - Se um sub-projeto adicionou DB (migrations, ORM) → sugerir `dba-review`
   - Se um sub-projeto mudou de lib (ex: migrou de `fmt.Errorf` para lib `erros`) → detectar via CODE_PATTERNS e sugerir atualizar as skills L2 correspondentes
   - Se skills estao na raiz mas um sub-projeto novo tem stack ou padroes diferentes → perguntar:
     ```
     O sub-projeto {dir}/ usa {stack} com {padroes detectados},
     mas as skills na raiz tem exemplos de {outra stack/padroes}.

     Opcoes:
     1. Criar skills especificas para {dir}/ em {dir}/.claude/skills/
     2. Adicionar secao "{stack}" nas skills da raiz
     3. Manter como esta
     ```

4. **Detectar inconsistencia entre skills L2 e CODE_PATTERNS atuais:**
   - Se um sub-projeto tem skills L2 mas os CODE_PATTERNS mudaram desde o ultimo setup/update (ex: time migrou de `zap` para `slog`), mostrar o que mudou e sugerir atualizar:
     ```
     O sub-projeto api-gateway/ tem skill "logging" com exemplos de `zap`,
     mas CODE_PATTERNS detectou que agora usa `slog` (encontrado em 12 arquivos).

     Opcoes:
     1. Atualizar skill com exemplos de slog (sugestao concreta abaixo)
     2. Manter zap — ainda estamos migrando
     3. Atualizar e adicionar regra: "slog obrigatorio, zap proibido em codigo novo"
     ```

---
