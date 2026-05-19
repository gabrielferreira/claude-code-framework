# CE7 — Auto-geração das tabelas de Skills e Agents no CLAUDE.md

**Contexto:**

Hoje as tabelas de skills (linhas 132-174) e agents (175-198) no `CLAUDE.template.md` são **hardcoded**. Quando alguém adiciona/remove skill ou agent no framework, o template precisa ser editado manualmente — e o CLAUDE.md de projetos já instalados não atualiza automaticamente (CLAUDE.md tem strategy `manual` no MANIFEST). Resultado: **drift estrutural** garantido.

Sintoma observado em projeto downstream (audit 2026-05-19): `system-reminder` da sessão real lista 50+ skills disponíveis enquanto o `CLAUDE.md` mostra 20. O dev nunca sabe se a tabela do CLAUDE.md está completa.

A fonte de verdade já existe — cada skill em `.claude/skills/{nome}/SKILL.md` tem frontmatter com `description:`, e cada agent em `.claude/agents/{nome}.md` idem. Só falta usar.

**Abordagem:**

Gerar a tabela mecanicamente a partir do frontmatter, com overrides project-specific isolados.

### 1. Padronizar frontmatter de skills e agents

Adicionar dois campos opcionais:

```yaml
---
name: skill-name
description: O que a skill faz (1 frase, foco no que/quando)
default-required: true|false   # NOVO — skill é obrigatória por default em projetos que a instalam?
trigger: "Vai commitar código? Vai criar endpoint? ..."   # NOVO — gatilho legível para a tabela
---
```

Se `default-required` ausente → `false`. Se `trigger` ausente → fallback usa `description`.

### 2. Script gerador

Criar `scripts/gen-registry.sh` (e mirror no template) que:

1. Escaneia `.claude/skills/*/SKILL.md` e `.claude/agents/*.md` do projeto
2. Lê o frontmatter de cada arquivo (YAML parsing simples via awk/sed)
3. Produz duas tabelas markdown:
   - **Skills** com colunas: `# | Trigger | Skill | Obrigatório?`
   - **Agents** com colunas: `# | Agent | Quando usar | Obrigatório?`
4. Emite no stdout (modo `--output`) ou substitui blocos delimitados por marcadores no CLAUDE.md (modo `--inplace`)

Os marcadores delimitam a região auto-gerada:

```markdown
<!-- skills-table:start -->
| # | Trigger | Skill | Obrigatório? |
|---|---------|-------|--------------|
| 1 | ... | ... | ... |
<!-- skills-table:end -->
```

Fora dos marcadores, qualquer conteúdo é preservado.

### 3. Integração com setup-framework

Após copiar skills/agents para `.claude/`, rodar `gen-registry.sh --inplace CLAUDE.md`. Substitui os blocos pelos resultados do scan.

### 4. Integração com update-framework

Adicionar à Fase 5b (Auditoria de completude) um check:

- Se `CLAUDE.md` tem marcadores `<!-- skills-table:* -->` → rodar `gen-registry.sh --output` e comparar com o conteúdo entre marcadores. Se divergir, oferecer aplicar (preserva strategy `manual` — só sugere com diff)
- Se `CLAUDE.md` **não** tem marcadores (CLAUDE.md velho) → emitir **content patch direcionado a CLAUDE.md** (mecanismo do CE9): "Sua tabela de skills é estática (versão antiga). Substituir o bloco existente pelos marcadores `<!-- skills-table:start/end -->` com região auto-gerada? Diff: …"

Esse fluxo usa a mesma mecânica que o CE9 adiciona à Fase 3.2b — content patches que excepcionam `CLAUDE.md` do `manual` para casos com aprovação explícita do dev.

### 5. Overrides project-specific

Dois mecanismos:

- **Override por skill (CLAUDE.md):** seção opcional `## Skills — overrides do projeto` com tabela `Skill | Obrigatório? | Trigger custom`. O script lê este bloco e sobrescreve os defaults do frontmatter para skills listadas.
- **Skill nova/custom do projeto:** o scan já inclui qualquer `.claude/skills/*/SKILL.md` — basta criar a skill local com frontmatter padronizado. Aparece na tabela auto.

### 6. Monorepo

Cada CLAUDE.md (L0 ou L2+) que contém marcadores é regenerado a partir do escopo correspondente:

- CLAUDE.md L0 → scan de `.claude/skills/` e `.claude/agents/` raiz
- CLAUDE.md L2+ (sub-projeto) → scan de `{sub}/.claude/skills/` e fallback para raiz (skills herdadas)

**Alternativas descartadas:**

- **Substituir tabela por pointer** ("skills disponíveis: `ls .claude/skills/`"): perde a "obrigatoriedade" e o trigger contextual; força o dev a abrir cada SKILL.md para entender quando usar. Tabela é o formato mais escaneável.
- **Manter manual com lint que detecta drift:** lint que avisa quando tabela está stale ainda exige edição manual — não resolve o drift, só notifica. Auto-gen elimina a categoria de erro.
- **Frontmatter como única fonte (sem tabela no CLAUDE.md):** o usuário perde a visão consolidada quando começa uma task. Tabela curta no CLAUDE.md tem valor de "menu inicial".

**Critérios de aceitação:**

- [ ] Frontmatter padronizado: todas as skills em `skills/*/SKILL.md` e agents em `agents/*.md` têm `default-required` e `trigger` adicionados (default explícito `false` quando ausente para skills opcionais)
- [ ] `scripts/gen-registry.sh` implementado e testado: gera tabelas válidas em markdown, suporta `--output` e `--inplace`, ignora arquivos sem frontmatter válido com aviso
- [ ] CLAUDE.template.md tem marcadores `<!-- skills-table:start -->` e `<!-- agents-table:start -->` envolvendo as tabelas. As tabelas iniciais nascem do `gen-registry.sh` rodando sobre o próprio framework
- [ ] `setup-framework` invoca `gen-registry.sh --inplace` após cópia de skills/agents, ANTES de gravar `CLAUDE.md` final no projeto
- [ ] `update-framework` Fase 5b: detecta marcadores ausentes (CLAUDE.md antigo) e oferece migração; detecta divergência entre região auto-gerada e scan atual e oferece aplicar
- [ ] Override via `## Skills — overrides do projeto` funciona: skills listadas têm `Obrigatório?` e `Trigger` sobrescritos
- [ ] Monorepo: gen-registry roda por nível, respeitando escopo
- [ ] Documentação: `docs/REGISTRY_AUTOGEN.md` explica marcadores, override, e como skills custom aparecem
- [ ] MANIFEST: registrar `scripts/gen-registry.sh` (estratégia `overwrite`) e `docs/REGISTRY_AUTOGEN.md` (`overwrite`)
- [ ] Testes: `scripts/test-setup.sh` valida que tabela gerada bate com `ls .claude/skills/`

**Restrições:**

- **Não violar strategy `manual` do CLAUDE.md.** Update-framework sempre **oferece** — nunca aplica regeneração silenciosamente sobre CLAUDE.md existente. Setup é diferente (CLAUDE.md está sendo criado do zero).
- **Marcadores são parte do contrato.** Nunca remover ou renomear marcadores em CLAUDE.md velho sem migração explícita — quebraria projetos.
- **Frontmatter inválido falha graciosamente.** Skill/agent sem `description` aparece com aviso `(frontmatter incompleto)` em vez de quebrar o script.
- **Dual-mode:** se o projeto opera em modo Notion (specs externas), tabelas de skills/agents continuam vivendo no CLAUDE.md (são do harness local, não da spec). Sem mudança no comportamento Notion.
- **Backward compatibility:** projeto que não rodou migração continua funcionando — tabela estática antiga ainda é lida normalmente, só não recebe updates auto. Update-framework alerta uma vez e segue.

**Dependências:**

- **CE9** (content patches direcionados a CLAUDE.md) — não é dependência rígida de implementação, mas é o mecanismo limpo para migrar projetos antigos. Sem CE9, projetos antigos teriam que aplicar manualmente os marcadores (ou usar um fluxo paralelo de migração só para tabelas). Recomendado implementar CE9 antes ou junto.
- Pré-requisito para CE8 (`@import` de defaults) ficar elegante — uma vez que o registry é dinâmico, retirar outras seções do template fica mais natural.
- Reduz ~70 linhas do `CLAUDE.template.md` (das tabelas atuais), contribuindo para o 2d-residuo do `Simplify.md`.
