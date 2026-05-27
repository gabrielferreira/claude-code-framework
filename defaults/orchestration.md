<!-- framework-tag: v2.53.0 framework-file: defaults/orchestration.md -->
## Execução por agents — orquestração

A sessão principal atua como **tech lead**: planeja, delega, integra. Sub-agents são desenvolvedores que executam partes específicas.

### Checkpoint obrigatório

Antes de começar a implementar, verificar: **quantos itens do backlog estão no escopo?**

- **1 item:** implementar direto (ou com sub-agents para partes independentes)
- **N itens:** executar **sequencialmente**, um por um, cada um com seu próprio ciclo (spec → plan → implement → verify → done)

> **Regra:** nunca tratar múltiplos itens do backlog como "partes paralelas de um só trabalho". Cada item tem seu ciclo independente. Exceção: o usuário pedir explicitamente execução paralela.

### Decomposicao e planejamento dentro de um item (obrigatorio para medio+)

**Execucao orientada por criterios verificaveis.** Transformar tarefas em objetivos verificaveis antes de implementar:
- "Adicionar validacao" → "Escrever testes para inputs invalidos, depois fazer passarem"
- "Corrigir o bug" → "Escrever teste que reproduz, depois fazer passar"
- "Refatorar X" → "Garantir que testes passam antes e depois"

Criterios fortes permitem loop autonomo. Criterios vagos ("fazer funcionar") exigem clarificacao constante.

Antes de executar qualquer item Medio+ (3+ arquivos ou 1h+), **criar execution-plan e salvar em `.claude/specs/{id}-plan.md`** usando a skill **execution-plan** (`.claude/skills/execution-plan/README.md`). Se o arquivo `{id}-plan.md` nao existe no disco, **NAO iniciar implementacao.** Plano na conversa ou mental nao conta — o artefato precisa ser verificavel.

Fluxo da sessao principal:
0. Verificar STATE.md "Execucao ativa" — se ja tem item em andamento, retomar da fase atual em vez de comecar do zero
1. Ler o item/spec
2. Se Grande/Complexo e research ainda nao foi feito: seguir `.claude/skills/research/README.md` para investigar antes de planejar
3. Invocar execution-plan para gerar plano de decomposicao (com waves derivadas do grafo de dependencias). Se houve research, os achados alimentam o plan.
4. Identificar partes independentes (sem overlap de arquivos)
5. Implementar seguindo o plano (ver modo de execucao abaixo)
6. Integrar os resultados e validar

**Modo de execucao:**
- **Default:** implementar sequencialmente seguindo a ordem do execution-plan, uma parte por vez.
- **Com sub-agents:** delegar cada parte seguindo o protocolo da skill context-fresh (`.claude/skills/context-fresh/README.md`). Tasks paralelas (`[P]`) sao despachadas simultaneamente; sequenciais uma por vez. Sessao principal planeja, orquestra e integra.

Excecoes:
- Item Pequeno (≤3 arquivos, sem nova abstração, sem mudança de schema): implementar direto, sem execution-plan
- O usuario pediu execucao linear explicitamente

### Regras de delegação

- **Nunca delegar decisão.** Sub-agents executam e reportam ambiguidades — quem decide é a sessão principal. Ambiguidade surfaceada > ambiguidade resolvida silenciosamente.
- **Nunca delegar integração.** A sessão principal garante que as partes se encaixam.
- **Briefing completo.** Ao delegar: arquivos exatos, linhas, o que mudar, o que NÃO mudar. Sub-agent sem contexto suficiente vai assumir — e assumptions erradas custam retrabalho.
- **Plano escrito ANTES de sub-agents.** Plano mental não conta — usar execution-plan skill para itens médios+.
- **Backlog e specs:** só a sessão principal usa `/backlog-update` e `/spec`.
