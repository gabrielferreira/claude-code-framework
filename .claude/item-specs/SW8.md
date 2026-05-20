# SW8 — Depreciar SPECS_INDEX.md em modo Notion

**Contexto:** Em v2.51.0, `SPECS_INDEX.md` é marcado como obrigatório em todos os modos (incluindo Notion), funcionando como "ponte local" — tabela `ID | Título | External ID | Status | Owner | Resumo` por domínio. Verificação em 11 projetos clientes mostra que em modo Notion o arquivo vira esqueleto sem valor:

- 8 apps do monorepo `coruja` (user-access, accounts, ecommerce, bo-container, monolito, perfil, search, frontend-landing-pages): tabelas vazias, só cabeçalhos
- `front-student` e `strapi`: com algum conteúdo, mas defasado em relação ao Notion
- `super_app_estrategiaeducacional`: arquivo ausente (removido manualmente ou pulado)

A fonte de verdade já é o Notion (database "Specs", 60+ specs ativas). Ninguém atualiza o índice local — então a "ponte" não conecta nada e ainda induz Claude a pensar "não há specs nesse domínio" quando lê tabelas vazias. As 9 skills que mencionam `SPECS_INDEX.md` acabam fazendo `notion-search` direto na prática.

**Abordagem:** Em modo Notion, `SPECS_INDEX.md` e `SPECS_INDEX_ARCHIVE.md` deixam de ser instalados/exigidos. Skills consultam o Notion direto via `notion-search`/`notion-fetch`. Modo local (sem `## Integracao Notion (specs)` no CLAUDE.md) continua exigindo o índice — sem mudança de comportamento.

Detecção de modo nas skills: presença de `## Integracao Notion (specs)` no `CLAUDE.md` do projeto. Convenção já estabelecida em `spec-creator`, `backlog-update`, `prd-creator`, `bug-investigation`, `update-framework`. Sem novo mecanismo (não ler `SETUP_REPORT.md`).

`update-framework` faz cleanup automático em projetos Notion na transição para v2.52: detecta `SPECS_INDEX.md` órfão, pergunta se deve arquivar entradas (se houver dados) e remove o arquivo ativo. Vazio (só cabeçalhos) → remove sem perguntar.

**Critérios de aceitação:**
- [ ] `skills/setup-framework/SKILL.md` tabela de obrigatoriedade reflete modo Notion = skip silencioso
- [ ] `skills/setup-framework/SKILL.md` seções 3.4 e 3.4b skipam em modo Notion (e registram em SETUP_REPORT.md)
- [ ] `skills/setup-framework/NOTION_DETAILS.md` seção 3.4 external removida e substituída por nota de "não criar"
- [x] 8 skills (`spec-driven`, `spec-creator`, `backlog-update`, `quick`, `pr`, `discuss`, `prd-creator`, `update-framework`) com fallback Notion/local explícito nos pontos que mencionam SPECS_INDEX. **`onboarding` ficou de fora justificadamente** — já era mode-aware via blocos de template `{Se usa Notion:}` / `{Se repo mode:}` substituídos no setup, sem menção dura a `SPECS_INDEX.md`.
- [ ] `skills/update-framework/SKILL.md` ganha fase de cleanup automático para projetos Notion
- [ ] `MANIFEST.md` entradas SPECS_INDEX* refletem "só modo local"
- [ ] Migration `v2.51.0-to-v2.52.0.md` ganha seção dedicada documentando comportamento
- [ ] Verificações do spec passam (4 greps + scripts de validação)
- [ ] Modo local não muda — projetos sem `## Integracao Notion (specs)` continuam recebendo e usando SPECS_INDEX.md normalmente

**Restrições:**
- Não mergear até validação em projetos clientes (11 projetos via `/update-framework --dry-run`)
- Modo light não tem Notion (por design) — não precisa de tratamento especial
- Hybrid mode (Repo + Notion adicional via edição manual do CLAUDE.md): se `## Integracao Notion (specs)` está presente, SPECS_INDEX vira opcional mesmo que `.claude/specs/backlog.md` exista. A presença da seção é o sinal único.
