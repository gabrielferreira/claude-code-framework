<!-- framework-tag: v2.55.0 framework-file: docs/ACCESS_CONTROL.md -->
# Controle de Acesso — {NOME_DO_PROJETO}

> Esqueleto. Preencher com o modelo de auth do projeto.
> Atualizar quando mudar middleware, adicionar role ou alterar fluxo de login.

## Princípio

Frontend é decorativo. Fonte da verdade = backend. Toda permissão validada server-side.

---

## Domínios de autenticação

{Se houver mais de um domínio (ex: usuários vs admins) — listar tabela, tipo de auth e como tokens são diferenciados (issuer, audience, etc.).}

| Domínio | Tabela/Coleção | Tipo de auth | Diferenciação |
|---|---|---|---|

---

## Fluxos de autenticação

{Para cada fluxo: descrever passos do request inicial até emissão do token. Incluir TTLs, limites e branches (caminho feliz, erros típicos). Diagrama ASCII ou prosa numerada.}

### {Fluxo 1 — nome}

---

## Tokens e sessões

{Para cada tipo de token (access, refresh, session, etc.) — algoritmo de assinatura, expiração, armazenamento client/server, regra de rotação.}

| Token | Algoritmo | Expiração | Storage | Rotação |
|---|---|---|---|---|

---

## Roles e permissões

{Se RBAC: listar roles e quem atribui. Matriz endpoint × role só se houver mais de 2 roles ou matriz não é óbvia.}

| Role | Permissões | Quem atribui |
|---|---|---|

---

## Middleware

{Funções de auth do projeto — nome, arquivo, o que faz. Fluxo de validação (token presente? válido? usuário ativo?) em prosa ou ASCII.}

| Função | Arquivo | Responsabilidade |
|---|---|---|

---

## Segurança

Regras invioláveis (adaptar):

- **Anti-enumeração:** respostas de auth não revelam se conta existe — sempre mensagem genérica
- **Timing-safe comparison:** toda comparação de secret usa função timing-safe
- **Rate limiting:** endpoints de auth têm limites por IP/email
- **Bloqueio progressivo:** se aplicável, definir tabela de tentativas → ação

---

## Schema

{Resumo das tabelas de auth — schema completo em `database/schema.sql` ou equivalente.}

---

## Endpoints públicos (sem auth)

{Listar endpoints sem auth com justificativa. Regra: sem justificativa documentada → exige auth.}

| Endpoint | Justificativa |
|---|---|
