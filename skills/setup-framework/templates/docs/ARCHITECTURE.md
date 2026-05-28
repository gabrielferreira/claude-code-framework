<!-- framework-tag: v2.54.0 framework-file: docs/ARCHITECTURE.md -->
# Arquitetura — {NOME_DO_PROJETO}

> Esqueleto. Decisões arquiteturais, integrações e schema.
> Atualizar quando uma decisão for tomada ou uma integração adicionada.
>
> **Diferença do PROJECT_CONTEXT.md:** lá é resumo para LLM. Aqui é detalhe técnico.

---

## Visão geral

{Diagrama ou prosa explicando os componentes principais e como se comunicam. Ex: Frontend → Backend → DB + integrações externas.}

---

## Decisões arquiteturais

{Cada decisão usa o formato ADR (Architecture Decision Record). Numerar sequencialmente. Incluir só decisões não-óbvias ou que envolveram trade-offs reais.}

### DA-001: {Título}

**Contexto:** {Por que essa decisão precisou ser tomada?}
**Decisão:** {O que foi decidido.}
**Consequências:** {Trade-offs — o que ganhamos e o que perdemos.}

---

## Integrações externas

{Para cada serviço externo — tipo de auth, arquivo principal, se tem mock mode. Fluxo (diagrama ou prosa) só se não-óbvio. Pontos de atenção: timeout, retry, sanitização, idempotência.}

### {Integração 1 — nome}

| Propriedade | Valor |
|---|---|
| Tipo | {REST / gRPC / Webhook / SDK} |
| Auth | {API Key / OAuth / HMAC} |
| Arquivo | {path/to/integration.{ext}} |
| Mock mode | {sim/não — como ativar} |

**Pontos de atenção:**
- {timeout, retry, sanitização, idempotência, etc.}

---

## Schema (resumo)

{Tabelas/coleções principais — propósito e regra (append-only? soft delete? etc.). Schema completo em arquivo dedicado.}

| Tabela | Propósito | Notas |
|---|---|---|

---

## Ambientes

| Ambiente | URL | Banco | Integrações |
|---|---|---|---|
| Dev | | | {mock mode} |
| Staging | | | {sandbox} |
| Produção | | | {reais} |

---

## Variáveis de ambiente

{Listar env vars obrigatórias e opcionais. Sem valores reais. Regra: produção falha ao iniciar se obrigatória faltar (fail-fast).}

| Variável | Obrigatória | Descrição |
|---|---|---|
