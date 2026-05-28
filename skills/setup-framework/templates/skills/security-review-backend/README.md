---
name: security-review-backend
description: Checklist pré-commit de seguranca em endpoints, auth, payloads e integracoes
trigger: Vai criar/modificar rota, endpoint, service ou integracao externa?
default-required: always
user_invocable: false
---
<!-- framework-tag: v2.54.0 framework-file: skills/security-review-backend/README.md -->
# Skill: Security Review (Backend)

> Checklist para quem está **escrevendo** código backend — guidance pré-commit.
>
> **Diferença do agent `security-audit`:** o agent é auditoria read-only do sistema todo.
> Aqui é checklist para a feature que está sendo implementada agora.
>
> **Frontend:** ver skill `.claude/skills/security-review-frontend/README.md`.

## Quando usar

- Ao implementar novo endpoint ou rota
- Ao modificar lógica de autenticação/autorização
- Ao adicionar integração com serviço externo (webhook, API, IA)
- Antes de commitar código que toca middleware, service ou model crítico

## Quando NÃO usar

- Para auditoria completa do sistema — usar agent `security-audit`
- Mudanças puramente frontend → usar skill `security-review-frontend`
- Refatoração sem mudança de comportamento (renomear, mover arquivo)

## Regras absolutas

{Adaptar: regras inviolaveis do projeto. Exemplos comuns:}

1. **Dados sensíveis NUNCA em texto claro.** Ex: senhas, tokens, PII (CPF, email, cartão), credenciais. {Adaptar: quais dados específicos do projeto.}
2. **Prepared statements em toda query SQL.** Zero concatenação de input em SQL.
3. **Todo input sanitizado antes de processar.** Ex: `sanitize(input)`, `validator.escape(input)`. {Adaptar: função do projeto.}
4. **Secrets em variáveis de ambiente.** Nunca hardcodar API keys, JWT secrets, webhook secrets.

## Checklist por tipo de mudança

### Nova rota/endpoint

- [ ] Wrapper async aplicado (ex: `asyncHandler`) — frameworks como Express 4 não capturam rejected promises sem wrapper
- [ ] Auth middleware aplicado — endpoints sem auth precisam justificativa documentada
- [ ] Params validados por formato antes de uso: IDs → UUID/formato esperado; outros → regex
- [ ] Body fields validados (tipo, range, obrigatoriedade)
- [ ] Queries SQL usam prepared statements ($1, $2, ?, etc.) — NUNCA concatenação
- [ ] `SELECT` lista colunas explícitas — NUNCA `SELECT *`
- [ ] Colunas frequentes em `WHERE`/`JOIN`/`ORDER BY` têm índice
- [ ] Campos sensíveis removidos da resposta
- [ ] Rate limit aplicado (global ou específico)

### Endpoint que modifica dados

- [ ] Ownership check: `WHERE user_id = $1` com ID do token de auth, não do body
- [ ] Operação admin registrada em audit log
- [ ] Idempotência: `reference_id` ou `ON CONFLICT` para evitar double-processing
- [ ] Transaction para operações multi-tabela
- [ ] Operação de débito/crédito executa ANTES da ação (compensar no catch se falhar)

### Endpoint de autenticação

- [ ] Respostas uniformes — nunca revelar se e-mail/usuário existe (anti-enumeração)
- [ ] Comparações de hash/OTP/token usam comparação timing-safe (`crypto.timingSafeEqual` ou equivalente)
- [ ] Rate limit específico em login/OTP
- [ ] Refresh token rotacionado (revoga antigo + emite novo)
- [ ] Secret de assinatura: fallback inseguro só em development; produção lança erro

### Race conditions (TOCTOU)

- [ ] Operações onde validação e mutação são separadas: usar transaction ou INSERT pendente com UNIQUE
- [ ] `SELECT ... FOR UPDATE` quando precisa ler e modificar no mesmo fluxo
- [ ] Nunca confiar em validação feita em request anterior (re-validar no webhook/callback)
- [ ] Operações concorrentes com recurso limitado: incremento atômico (`UPDATE ... WHERE count < max RETURNING`)
- [ ] Double-submit: `UNIQUE` constraint em campo de referência

### Integração com serviço externo (webhooks, APIs, IA)

- [ ] API key em variável de ambiente, nunca no código
- [ ] Webhook verifica assinatura (HMAC, constructEvent, SNS signature, etc.)
- [ ] Webhook endpoint recebe raw body (antes do JSON parser global)
- [ ] **Webhook metadata validada por formato** — todo campo de metadata validado como UUID/whitelist/regex ANTES de usar em query. Metadata é input externo.
- [ ] Idempotência via `reference_id` ou equivalente
- [ ] Erros de serviço externo não expõem detalhes internos ao cliente
- [ ] **Respostas de serviço externo com limite de tamanho** — arrays truncados com `slice(0, MAX)` antes de processar. Serviço pode retornar payloads enormes.

### Redirect e URLs

- [ ] URLs de redirect validadas contra allowlist hardcoded
- [ ] Retornar erro se base URL não está definida (env var faltando)
- [ ] Parâmetros de domínio/path aceitam apenas valores conhecidos

### Infraestrutura

- [ ] `trust proxy` configurado adequadamente quando atrás de reverse proxy
- [ ] Rate limit funciona com IP real do cliente, não IP do proxy
- [ ] Zero URLs hardcoded — todas vêm de variáveis de ambiente

## Padrões de sanitização

{Adaptar com as funções de sanitização do projeto:}

```
sanitize(inputString)       // remove tags, control chars, limita tamanho
sanitizeNumber(inputNumber) // NaN → 0, limita range
timingSafeCompare(a, b)     // evita timing attacks
```

## Campos proibidos em respostas

{Adaptar: campos que NUNCA devem aparecer em respostas JSON:}
- `password_hash`
- `token_hash`
- `api_key`
- `secret`
- {outros campos sensíveis do projeto}

## Quando escalar

- Nova tabela que pode armazenar dados sensíveis → **PARE e revise as regras absolutas**
- Novo serviço externo recebendo dados de usuário → **Verificar o que está sendo enviado**
- Mudança em regras de negócio com impacto financeiro → **Conferir em TODOS os lugares**
- Novo role/permissão → **Atualizar `docs/ACCESS_CONTROL.md`**
