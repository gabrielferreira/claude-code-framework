---
name: logging
description: Padroes de logs estruturados e error handling
trigger: Vai adicionar log ou try/catch?
default-required: recommended
user_invocable: false
---
<!-- framework-tag: v2.56.0 framework-file: skills/logging/README.md -->
# Skill: Logging & Error Handling — {NOME_DO_PROJETO}

> Use esta skill ao adicionar logs, tratar erros, ou escrever try/catch.

## Quando usar

- Ao adicionar logs em rota, serviço ou módulo
- Ao escrever try/catch ou tratar erros
- Ao integrar com serviço externo (que pode falhar)
- Ao revisar código existente que tem `console.log` em código de produção

## Quando NÃO usar

- Para depuração temporária durante desenvolvimento — usar debugger ou `console.log` marcado com `// DEBUG`
- Para scripts descartáveis que não vão para produção
- Se o framework de log centralizado já captura automaticamente (verificar antes de duplicar)

## Níveis de log

| Nível | Quando usar | Exemplo |
|---|---|---|
| `console.error("[MODULE]", ...)` | Erro que precisa de ação — falha de DB, API, assinatura | `console.error("[STRIPE] Assinatura inválida:", err.message)` |
| `console.info("[MODULE]", ...)` | Evento de negócio relevante — pagamento, sessão criada | `console.info("[AUTH] Login OK:", { accountId })` |
| `console.warn("[MODULE]", ...)` | Condição degradada — rate limit próximo, retry | `console.warn("[DB] Pool connections at 80%")` |
| `console.log` | **NUNCA em produção.** Exceções: scripts CLI e startup. |

## Formato obrigatório

## O que NUNCA logar

- {Dados sensíveis do domínio — PII, cartão, senha, tokens, etc.}
- API keys, tokens, secrets, hashes
- Stack traces em produção (global handler cuida)
- {Outros dados sensíveis específicos do projeto}

## O que SEMPRE logar

- IDs de correlação (session_id, request_id, account_id)
- `err.message` (nunca `err.stack` direto)
- `req.ip`, `req.path`, `req.method`
- Status HTTP e código de erro
- Eventos de negócio

## Padrões de error handling

### Rota simples (sem serviço externo)

{Se usa asyncHandler ou equivalente, o error handler global já cuida.}

### Rota com serviço externo

Try/catch OBRIGATÓRIO — para log contextual e status específico (502/503).

### Fallback no catch (compensação)

Se o catch executa operação que pode falhar, DEVE ter try/catch próprio.

### Transaction

SEMPRE: `try/catch/finally` com `BEGIN`, `COMMIT`, `ROLLBACK`, `client.release()`.

## Módulos registrados

{Adaptar: prefixos para consistencia no projeto:}

| Prefixo | Módulo |
|---|---|
| `[SERVER]` | Startup, shutdown |
| `[ERROR]` | Global error handler |
| `[AUTH]` | Autenticação, tokens |
| `[DB]` | Pool, migrations |
| {`[MÓDULO]`} | {descrição} |

## Checklist

- [ ] Nenhum `console.log` em código de produção
- [ ] Todo `console.error` tem prefixo `[MODULE]`
- [ ] Nenhum dado sensível nos logs
- [ ] Rotas com serviço externo têm try/catch com log + status específico
- [ ] Operações de fallback no catch têm try/catch próprio
- [ ] Operações multi-query atômicas usam transaction
- [ ] Transactions têm `finally { client.release() }`

## Regras

1. **Nunca logar dados sensíveis** — PII, cartão, senha, tokens, API keys
2. **Prefixo `[MODULE]` obrigatório** em todo log — facilita filtrar por módulo em produção
3. **`err.message` apenas** — nunca `err.stack` diretamente em produção (handler global cuida)
4. **`console.log` proibido em produção.** Exceções: scripts CLI e startup
5. **IDs de correlação sempre** — session_id, request_id ou account_id em todo log de rota
