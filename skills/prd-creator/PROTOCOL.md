---
name: prd-creator-protocol
description: Roteiro detalhado dos 10 passos de analise de causa raiz para criacao de PRDs. Carregado pela skill prd-creator quando o comando /prd dispara.
user_invocable: false
---
<!-- framework-tag: v2.56.0 framework-file: skills/prd-creator/PROTOCOL.md -->
# PRD Creator — Protocolo de Analise de Causa Raiz

> Roteiro detalhado dos 10 passos. Carregado lazy pela skill `prd-creator` quando `/prd` dispara — NAO indexado como skill consultavel.

5. **Guiar analise de causa raiz (10 passos):**

Conduzir a analise fazendo **uma pergunta de cada vez**. Esperar a resposta antes de avancar. Nao pular etapas.

---

#### Passo 1 — Problema
Pergunte: "Qual o problema ou oportunidade? O que esta acontecendo? Quem e afetado?"

Objetivo: capturar o que o usuario percebe como problema, em 2-3 frases concretas.

---

#### Passo 2 — Validacao do problema (CRITICO)

**Nao aceitar o problema declarado sem questionar.** Avaliar criticamente:

- O que foi descrito parece uma **causa** (algo que gera um efeito) ou um **sintoma** (consequencia visivel) ao inves de um problema raiz?
- Existe algo **acima** do que foi declarado?

**Aplicar o teste de resolucao:**
Pergunte: "Se resolvermos '{problema declarado}', o problema maior desaparece completamente? Ou continua existindo de alguma forma?"

- **Se o usuario diz que continua existindo** → o que foi declarado e causa ou sintoma. Pergunte: "Entao qual seria o problema real que queremos resolver? O que esta acima de '{problema declarado}'?"
- **Se o usuario diz que desaparece** → provavelmente e o problema raiz. Confirme e siga.

**Repetir ate 3 rodadas** para evitar frustrar o usuario. Se apos 3 rodadas ainda parecer causa/sintoma mas o usuario insiste, aceitar e registrar a observacao:
> "Nota: o problema declarado pode ser causa intermediaria de algo maior. Considerar revisitar se as solucoes nao resolverem a dor raiz."

**Registrar no PRD:**
- Declaracao original (o que o usuario trouxe primeiro)
- Nivel identificado: `problema raiz`, `causa intermediaria`, ou `sintoma`
- Problema raiz real (se diferente do original)
- Resultado do teste de resolucao

---

#### Passo 3 — Causas
Pergunte: "O que esta gerando esse problema? Liste as causas que voce identifica."

Objetivo: listar pelo menos 3 causas possiveis. Ajudar o usuario a ir alem do obvio:
- "Alem dessas, existe alguma causa organizacional, de processo, ou tecnica que contribui?"
- "Alguma dessas causas depende de outra? Uma gera a outra?"

---

#### Passo 4 — Evidencias
Pergunte: "Que dados sustentam isso? Metricas, reclamacoes, incidentes, feedbacks?"

Objetivo: ancorar as causas em dados concretos. Sem evidencias, o PRD fica fragil.

---

#### Passo 5 — Porques encadeados (5 Whys profundo)

**Para cada causa principal**, conduzir uma cadeia de "por que?" com **minimo 3 niveis**, idealmente 5:

Pergunte: "Vamos aprofundar a Causa 1: '{causa}'. Por que isso acontece?"
- Ao receber resposta: "E por que '{resposta}' acontece?"
- Repetir ate chegar numa resposta que nao tem mais "por que" (a raiz real)
- Minimo 3 niveis, maximo 5 (parar se estiver circular ou o usuario nao souber mais)

**Apos encadear todas as causas, cruzar as cadeias:**
- Alguma resposta aparece em mais de uma cadeia? → E um **no compartilhado** (causa raiz que alimenta multiplos problemas)
- Exemplo: se "falta de documentacao" aparece como resposta no nivel 3 da Causa 1 E no nivel 2 da Causa 3, sinalizar: "'{resposta}' aparece em multiplas cadeias — pode ser uma causa raiz de alto impacto."

**Registrar cada cadeia no formato:**

Exemplo concreto:
```
### Causa 1 — Tempo de resposta alto no suporte
1. Por que? → Equipe sobrecarregada com tickets repetitivos
2. Por que? → Clientes nao encontram respostas na documentacao
3. Por que? → Documentacao desatualizada e difícil de navegar
**Causa raiz identificada:** Sistema de documentacao inadequado gerando sobrecarga na equipe
```

Template para adaptar:
```
### Causa N — {titulo}
1. Por que? → {resposta}
2. Por que? → {resposta}
3. Por que? → {resposta}
**Causa raiz identificada:** {resumo}
```

---

#### Passo 6 — Mapa causal

**Sintetizar** todas as cadeias de porques em um mapa de relacoes. Este passo e feito pelo assistente (nao e uma pergunta ao usuario), mas apresentado para validacao:

1. **Nos compartilhados** — causas raiz que alimentam multiplos efeitos:
   - "{Causa raiz X} → afeta {efeito 1}, {efeito 2}, {efeito 3}"
2. **Convergencias** — efeitos que tem multiplas causas contribuindo:
   - "{Efeito Y} ← causado por {causa 1}, {causa 2}"
3. **Causa raiz principal** — a que, se resolvida, tem o maior efeito cascata

Apresentar ao usuario: "Baseado na analise, identifiquei que a causa raiz de maior impacto e '{causa}' porque afeta {N} cadeias. Concorda?"

---

#### Passo 7 — Quem e afetado
Pergunte: "Quem sao as personas afetadas? Qual a dor principal de cada uma? Que workaround usam hoje?"

Objetivo: mapear personas com dor concreta e comportamento atual.

---

#### Passo 8 — Como resolver (derivacao encadeada)

**Para cada causa raiz identificada** (nao as causas superficiais — as raizes encontradas nos Porques), conduzir cadeia de "como?":

Pergunte: "Como resolvemos a causa raiz '{causa raiz}'?"
- Ao receber resposta: "Como especificamente fazemos '{resposta}'?"
- Ao receber resposta: "O que concretamente precisa ser feito para '{resposta}'?"

**Regras:**
- Cada acao deve rastrear para uma causa raiz especifica ("esta acao resolve a causa raiz X")
- Acoes que nao rastreiam para nenhuma causa raiz devem ser questionadas: "Essa acao resolve qual causa raiz?"
- Acoes vagas ("melhorar o sistema") nao servem — a cadeia de "como?" forca o detalhamento
- Cada acao detalhada pode virar uma spec

**Registrar cada acao no formato:**

Exemplo concreto (continuando o caso do suporte):
```
### Acao 1 — Implementar busca inteligente na documentacao
**Causa raiz atacada:** Sistema de documentacao inadequado
**Cadeia de derivacao:**
1. Como? → Adicionar sistema de busca com IA
2. Como especificamente? → Integrar embeddings para busca semantica
3. O que concretamente? → Criar endpoint de busca + indexar docs + UI no portal
```

Template para adaptar:
```
### Acao N — {titulo}
**Causa raiz atacada:** {ref}
**Cadeia de derivacao:**
1. Como? → {resposta}
2. Como especificamente? → {resposta}
3. O que concretamente? → {resposta}
```

---

#### Passo 9 — Calibracao de escopo

**Validar que o PRD e epic-level, nao task-level.** Checar:

| Criterio | Resultado esperado |
|----------|-------------------|
| Total de acoes | >=3 (se <3, provavelmente e uma task, nao um epic) |
| Specs estimadas | >=3 (cada acao deve gerar pelo menos 1 spec) |
| Acoes sao de produto (o que/por que) vs implementacao (como tecnico)? | Devem ser de produto |
| Resolver todas as acoes elimina o problema raiz? | Sim — se nao, falta acao |

**Se <3 acoes:**
Avisar: "Este PRD tem apenas {N} acoes — pode ser mais adequado como uma spec unica ou item de backlog. Quer reformular expandindo o escopo, ou prefere converter para spec?"

**Se acoes sao muito tecnicas:**
Avisar: "Algumas acoes parecem detalhes de implementacao (ex: '{acao}'). O PRD deve descrever O QUE resolver, nao COMO implementar. Quer reformular em nivel mais alto?"

**Registrar no PRD:**
- Total de acoes, specs estimadas, nivel validado (epic/feature/task)

---

#### Passo 10 — Diagrama de padronizacao

**Gerar automaticamente** um diagrama Mermaid que visualiza as 4 camadas do PRD, seguindo o modelo de padronizacao. O diagrama e gerado pelo assistente (nao e uma pergunta ao usuario), usando os dados coletados nos passos anteriores.

O diagrama segue este template estrutural — substituir os placeholders pelos dados reais do PRD.

Exemplo concreto (caso do suporte): nodes preenchidos como `P: "Clientes aguardam >24h - resolver duvida rapido"`, `C1: "92% tickets repetitivos"`, `W1: "Sistema docs sem busca semantica"`, `S1: "Busca IA no portal"`. Mesma estrutura do template abaixo, com texto real em cada no.

~~~mermaid
flowchart TD
    subgraph problema["🔴 Qual o problema a ser resolvido?"]
        P["Impacto no usuario + Job que falha<br/><i>{problema raiz validado no passo 2}</i>"]
    end

    subgraph causas["🟠 Causas — Camada do usuario"]
        direction LR
        C1["{evidencia/causa 1}"]
        C2["{evidencia/causa 2}"]
        C3["{evidencia/causa 3}"]
    end

    subgraph porques["🟡 Porques — Camada da plataforma"]
        direction LR
        W1["{causa raiz 1}"]
        W2["{causa raiz 2}"]
        W3["{causa raiz 3}"]
        WH["🔮 Hipoteses<br/><i>Necessita validacao</i>"]
    end

    subgraph comos["🟢 Como resolver — Solucoes"]
        direction LR
        S1["{acao 1}"]
        S2["{acao 2}"]
        S3["{acao 3}"]
    end

    P --> C1 & C2 & C3
    C1 & C2 & C3 --> W1 & W2 & W3
    W1 & W2 & W3 --> S1 & S2 & S3

    style problema fill:#f8d7da,stroke:#dc3545,color:#000
    style causas fill:#ffe0b2,stroke:#ff9800,color:#000
    style porques fill:#fff9c4,stroke:#fbc02d,color:#000
    style comos fill:#c8e6c9,stroke:#4caf50,color:#000
~~~

**Regras do diagrama:**

1. **Camada 🔴 Problema:** usar o problema raiz validado (passo 2), descrito como impacto no usuario + job que falha
2. **Camada 🟠 Causas (usuario):** preencher com as causas do passo 3 e evidencias do passo 4 — sao os sintomas observaveis pelos usuarios (comentarios classificados, dados de uso, evidencias concretas)
3. **Camada 🟡 Porques (plataforma):** preencher com as causas raiz dos porques encadeados (passo 5-6). Categorizar cada uma como: `Inexistencia da solucao`, `Caracteristicas ou regras`, `Limitacoes tecnicas`, `UX`, `Erros ou Bugs`, `Questoes alheias a Tecnologia`, ou `Direcional estrategico`. Se alguma causa raiz nao tem evidencia solida, adicionar como `Hipotese` com nota "Necessita validacao"
4. **Camada 🟢 Como (solucoes):** preencher com as acoes do passo 8. Cada acao ou combinacao de acoes pode virar 1 ou N tasks, stories, bugs, etc.
5. **Conexoes:** tracar setas de cima para baixo mostrando o fluxo problema → causas → porques → solucoes. Quando possivel, mostrar conexoes especificas (qual causa leva a qual porque, qual porque leva a qual solucao)
6. **Incluir o no `Hipoteses`** apenas se houver causas raiz sem evidencia suficiente
7. Ajustar a quantidade de nos em cada camada conforme o PRD real — o template acima e apenas referencia

**Salvar arquivo Mermaid separado (PADRAO):**

Alem de incluir o diagrama no corpo do PRD, **sempre** criar um arquivo `.mmd` standalone:
- **Modo repo:** salvar em `.claude/prds/{id-em-kebab-case}.mmd`
- **Modo Notion/externo/export:** salvar em `.claude/prds/{id-em-kebab-case}.mmd` (mesmo sem PRD local, o diagrama fica no repo como referencia visual)

O arquivo `.mmd` contem apenas o codigo Mermaid puro (sem code fences), pronto para abrir em qualquer ferramenta que suporte Mermaid (VS Code com extensao, Mermaid Live Editor, GitHub preview, etc.).

Apresentar o diagrama ao usuario para validacao: "Gerei o diagrama de padronizacao do PRD. Ele mostra as 4 camadas: problema → causas (usuario) → porques (plataforma) → solucoes. Arquivo Mermaid salvo em `.claude/prds/{id}.mmd`. Confere?"

**Apos validacao, oferecer exportacao para ferramenta visual:**

Perguntar: "Quer exportar o diagrama para uma ferramenta visual? Posso criar direto no Miro, FigJam, Lucidchart, ou outra ferramenta se houver integracao MCP disponivel."

**Detectar ferramentas visuais disponiveis:**

Verificar se algum MCP de ferramenta visual esta configurado no ambiente:

| Ferramenta | MCP / Integracao | Como detectar |
|---|---|---|
| **Miro** | `miro` MCP server | Verificar se tools `miro_*` ou `miro-*` estao disponiveis (ex: `miro_create_sticky_note`, `miro_create_shape`, `miro_create_connector`) |
| **FigJam** | `figma` MCP server | Verificar se tools `figma_*` estao disponiveis |
| **Lucidchart** | `lucidchart` MCP server | Verificar se tools `lucidchart_*` estao disponiveis |
| **Excalidraw** | `excalidraw` MCP server | Verificar se tools `excalidraw_*` estao disponiveis |
| **Outra** | Qualquer MCP de diagramacao | Listar tools disponiveis que parecem ser de ferramenta visual |

**Se ferramenta visual disponivel:**

1. Criar um board/frame dedicado ao PRD com titulo "PRD — {ID}: {Titulo} — Diagrama de Padronizacao"
2. Criar as 4 camadas como areas/frames/sections com cores correspondentes:
   - Vermelho (#f8d7da) para Problema
   - Laranja (#ffe0b2) para Causas
   - Amarelo (#fff9c4) para Porques
   - Verde (#c8e6c9) para Solucoes
3. Criar cada no como shape/sticky note dentro da camada correspondente
4. Criar conectores/setas entre as camadas
5. Informar URL do board criado ao usuario

**Exemplo com Miro (se MCP disponivel):**

Exemplo concreto (caso do suporte):
```
1. miro_create_frame → frame "PRD — SUP-1: Tempo de resposta alto" no board
2. miro_create_shape → retangulo vermelho "Problema: Clientes aguardam >24h"
3. miro_create_sticky_note → sticky laranja "92% tickets repetitivos"
4. miro_create_sticky_note → sticky amarelo "Sistema docs sem busca semantica"
5. miro_create_sticky_note → sticky verde "Busca IA no portal"
6. miro_create_connector → setas: Problema → Causas → Porques → Solucoes
```

Template para adaptar:
```
1. miro_create_frame → frame "PRD — {ID}" no board
2. miro_create_shape → retangulo vermelho "Problema: {titulo}"
3. miro_create_sticky_note → sticky laranja para cada causa
4. miro_create_sticky_note → sticky amarelo para cada porque
5. miro_create_sticky_note → sticky verde para cada solucao
6. miro_create_connector → setas entre os nos
```

**Se nenhuma ferramenta visual disponivel:**

Informar: "Nenhuma integracao com ferramenta visual detectada. O diagrama Mermaid foi incluido no PRD. Se quiser, voce pode copiar o codigo Mermaid para o Miro, FigJam, ou qualquer ferramenta que suporte importacao de diagramas."

---

> Nao e necessario preencher tudo de uma vez. O usuario pode deixar campos como placeholder e iterar depois. O importante e capturar o maximo possivel na primeira passada.

---

Apos completar os 10 passos, voltar ao fluxo principal da skill (`SKILL.md`) para registrar no PRDS_INDEX, backlog e verificacao pos-criacao.
