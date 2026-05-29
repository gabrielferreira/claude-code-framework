# Gestão do BACKLOG.md — claude-code-framework

> Guia interno (não distribuído, sem framework-tag). Apontado por `CLAUDE.md` § "Gestao do BACKLOG.md". **Ler antes de mexer no backlog ou nas item-specs.**

O `BACKLOG.md` e o roadmap do framework. Deve ser auto-contido — qualquer sessao nova consegue ler e saber o que fazer sem perguntar.

## Estrutura obrigatoria

O arquivo tem **7 secoes fixas**, nesta ordem:

1. **Pendentes** — tabelas por fase, com colunas: `ID | Item | Sev. | Impacto | Superfície | Destino | Compat. | Tipo | Est. | Deps | Origem`
2. **Concluidos** — tabela com `ID | Item | Concluido em`
3. **Descartados** — tabela com `ID | Item | Descartado em | Motivo` — nunca deletar, mover aqui com motivo
4. **Sugestao de execucao** — itens pendentes organizados em waves por impacto e interdependencia. Prioridade: Wave 1 (muda fluxo/template/spec) antes de Wave 2+ (isolados, automacao, infra)
5. **Decisoes futuras** — parking lot estrategico com gatilho e recomendacao
6. **Detalhes por item** — uma linha apontando para `.claude/item-specs/INDEX.md` (ver secao abaixo)
7. **Legenda** — referencia de colunas, valores e distincao Fase vs Wave

## Estrutura de Fase vs Wave

- **Fase** = agrupamento tematico (por area de feature: Context Engineering, Autonomia, Skills novos, etc.). Agrupa itens por dominio, nao define ordem de execucao.
- **Wave** (secao "Sugestao de execucao") = ordem de prioridade de implementacao. Wave 1 primeiro porque muda artefatos que outros itens consomem. Um item de Fase 3 pode estar na Wave 1 se for bloqueador; um item de Fase 1 pode estar na Wave 4 se for isolado.

## Ao adicionar item novo

1. Classificar com todas as colunas (Sev, Impacto, Superficie, Destino, Compat., Tipo, Est, Deps, Origem)
2. Colocar na fase tematica correta (Fase 1-4, Testes, Operacoes)
3. **Classificar Superficie:**
   - `🔺 Fluxo` — muda artefato, template, skill ou fluxo que o dev toca no dia a dia (template de spec, gate, ordem de execucao, formato de arquivo)
   - `⬜ Bastidor` — roda por baixo sem mudar como o dev trabalha (automacao, tooling, CI, instalacao, agents novos independentes)
4. **Classificar Destino:**
   - `🏠 Framework` — beneficia o desenvolvimento/manutencao do proprio framework (CI, scripts, testes internos, processo de release)
   - `📦 Projeto` — beneficia quem instala e usa o framework num projeto real (skills, agents, templates, fluxos, instalacao)
5. **Classificar Compat.** — impacto de atualizacao para projetos downstream (quem ja usa o framework):
   - `✅ Aditivo` — adiciona capacidade nova sem tocar artefatos existentes (novo skill, agent, doc). Projeto desatualizado continua funcionando igual; projeto atualizado ganha a feature. Zero interferencia entre branch desatualizada e atualizada.
   - `⚠️ Migravel` — muda formato ou comportamento de artefatos existentes, mas com caminho de migracao (update-framework guia ou aplica via structural merge). Projeto que nao atualizar fica com versao antiga funcional, mas divergente.
   - `❌ Breaking` — quebra artefatos ou fluxo existente sem intervencao manual. Projeto que nao atualizar tera inconsistencia ou erros. Exige migration guide explicito no release.
6. **Atualizar a secao "Sugestao de execucao":** posicionar o item na wave adequada:
   - `🔺 Fluxo`? → Wave 1 ou 2 (fazer primeiro — muda artefatos que outros itens consomem)
   - `⬜ Bastidor`? → Wave 3+ (pode rodar em paralelo)
7. Se o item tem deps, documentar na coluna Deps e na secao de interdependencias

## Ao concluir item

1. Remover da tabela de Pendentes
2. Adicionar na tabela de Concluidos com versao e data
3. Remover da secao "Sugestao de execucao"
4. Atualizar deps de outros itens que dependiam deste (adicionar ✅)

## Ao descartar item

Nao deletar — mover para a secao "Descartados" com motivo explicito. Isso evita reabrir a mesma discussao no futuro.

1. Riscar o nome do item (~~texto~~)
2. Registrar data e motivo objetivo (ex: "conflita com filosofia X", "fora do escopo", "CE3 ja resolve")
3. Remover da tabela de Pendentes e da "Sugestao de execucao"
4. Atualizar deps de outros itens que dependiam deste

**Criterios para descartar** (nao e exaustivo):
- Conflita com a filosofia core do framework (markdown-first, revisao humana, escopo de specs)
- Ja resolvido por outro item concluido
- Fora do escopo: feature de produto diferente, nao de framework de specs
- Beneficio nao justifica complexidade para o publico-alvo atual

## Detalhes por item

Specs vivem em `.claude/item-specs/`. O indice completo (pendentes + concluidos) esta em `.claude/item-specs/INDEX.md`. O BACKLOG.md so aponta para o INDEX — nao mantem lista propria.

**Formato de cada spec (`{ID}.md`):**

```markdown
# {ID} — {Titulo curto}

**Plano:** [.claude/plans/{ID}-{descricao}.md](../plans/{ID}-{descricao}.md)  ← so se existir plano aprovado

**Contexto:** por que este item existe e que problema resolve.
**Abordagem:** decisao tomada sobre como implementar. Incluir alternativas descartadas se relevante.
**Criterios de aceitacao:**
- [ ] criterio 1 — verificavel
- [ ] criterio 2

**Restricoes:** o que NAO fazer, dependencias, gates.
```

**Quando criar:** apos qualquer conversa de refinamento que produza decisoes nao obvias. Nao e necessario para itens triviais com descricao auto-explicativa.

**Quando atualizar:** sempre que uma decisao for tomada ou revisada. O arquivo deve refletir o estado atual do entendimento, nao o historico da conversa.

**Ao concluir item:** mover o arquivo para `.claude/item-specs/done/{ID}.md` e atualizar o INDEX (mover linha para secao "Concluidos"). Nao deletar — serve de referencia historica.

**Ao descartar item:** mover o arquivo para `.claude/item-specs/discarded/{ID}.md` e atualizar o INDEX (mover linha para secao "Descartados").
