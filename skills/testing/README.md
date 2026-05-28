---
name: testing
description: Padroes de teste, mocks, golden, TDD
trigger: Vai escrever/modificar testes?
default-required: always
user_invocable: false
---
<!-- framework-tag: v2.54.0 framework-file: skills/testing/README.md -->
# Skill: Testing — {NOME_DO_PROJETO}

> Use esta skill ao escrever, modificar ou revisar testes.

## Quando usar

- Ao escrever testes para nova feature, bugfix ou refatoração
- Ao modificar testes existentes para refletir novo comportamento
- Ao revisar cobertura de testes de um módulo

## Quando NÃO usar

- Para verificar sintaxe e padrões suspeitos — usar skill `code-quality`
- Para auditoria de segurança — usar agent `security-audit`
- Para análise de performance — não é o escopo desta skill

## Stack de testes

- **Framework:** {Jest / Vitest / Mocha / Pytest / xUnit / NUnit / dart:test / cargo test / etc.}
- **Runtime:** {Node.js 20 / Python 3.12 / .NET 8 / Dart 3 / Rust 1.78 / etc.}
- **Mocks:** {jest.mock / sinon / unittest.mock / Moq / NSubstitute / Mockito (Dart) / mockall / etc.}
- **HTTP:** {supertest / httpx / WebApplicationFactory / http (Dart) / reqwest + wiremock / etc.}
- **E2E:** {Playwright / Cypress / Selenium / flutter_test / etc.}
- **Carga:** {k6 / Artillery / Locust / etc.}
- **Coverage:** {c8 / istanbul / coverage.py / coverlet / dart test --coverage / cargo llvm-cov / etc.}

## Pirâmide de testes

```
        ╱╲
       ╱ E2E ╲          Poucos, lentos, caros — validam fluxo real do usuário
      ╱────────╲
     ╱ Integração╲      Moderados — validam interação entre módulos
    ╱──────────────╲
   ╱    Unitários    ╲  Muitos, rápidos, baratos — validam lógica isolada
  ╱════════════════════╲
```

A base é larga (unitários) e o topo é estreito (E2E). Cada camada cobre o que a anterior não consegue.

### Unitários — a fundação

**O que são:** testam uma função/módulo isolado, com dependências mockadas.

**Quando usar:**
- Regras de negócio puras (cálculos, validações, transformações)
- Funções utilitárias (sanitize, format, parse)
- Lógica condicional complexa (branches, edge cases)
- Segurança (sanitização, comparação timing-safe, permissões)

**Características:**
- Rápidos (ms por teste)
- Determinísticos (mesmo input = mesmo output, sempre)
- Sem I/O (banco, rede, filesystem são mockados)
- Quebram se a lógica interna mudar — e é isso que queremos

### Integração — a cola

**O que são:** testam a interação entre 2+ módulos reais (rota + service + DB, por exemplo).

**Quando usar:**
- Endpoints HTTP (supertest / httpx)
- Queries SQL contra banco real (ou mock-pool fiel)
- Fluxos com transaction (BEGIN/COMMIT/ROLLBACK)
- Webhooks (assinatura + processamento + side effects)
- Comunicação entre serviços

**Características:**
- Mais lentos que unitários (setup/teardown de estado)
- Testam o contrato entre módulos, não a lógica interna
- Podem usar banco em memória, mock-pool, ou testcontainers
- Capturam bugs que unitários não veem (ex: query SQL errada com mocks sempre retornando OK)

### E2E (End-to-End) — a prova final

**O que são:** testam o sistema completo do ponto de vista do usuário, com browser real.

**Quando usar:**
- Fluxos críticos de negócio (cadastro, compra, onboarding)
- Integrações com terceiros que são difíceis de mockar (pagamentos, OAuth)
- Regressão de fluxos que já quebraram em produção
- Validação de que frontend + backend + banco funcionam juntos

**Características:**
- Lentos (segundos por teste)
- Frágeis (dependem de UI, seletores, timing)
- Caros de manter — cada mudança de UI pode quebrar
- Cobrem o que nenhum outro tipo cobre: o fluxo real do usuário

```javascript
// ✅ Bom teste E2E — fluxo completo de login
test("user can login with valid credentials", async ({ page }) => {
  await page.goto("/login");
  await page.fill('[name="email"]', "user@example.com");
  await page.click('button[type="submit"]');
  // ... auth flow ...
  await expect(page.locator('[data-testid="dashboard"]')).toBeVisible();
});
```

**Regra de ouro:** se um cenário pode ser coberto com teste unitário ou de integração, NÃO escreva E2E para ele. E2E é para o que só E2E consegue validar.

### Carga / Performance — o estresse

**O que são:** testam como o sistema se comporta sob volume alto de requisições simultâneas.

**Quando usar:**
- Antes de lançamento ou período de pico
- Endpoints com rate limit (validar que o limit funciona)
- Queries que podem ser lentas sob volume
- Integrações com serviços externos (verificar degradação graceful)

**Características:**
- Rodam contra ambiente dedicado (nunca produção)
- Medem latência (p50, p95, p99), throughput, e taxa de erro
- Identificam bottlenecks antes que os usuários encontrem
- Não são parte do CI — rodam sob demanda ou em schedule

```javascript
// Exemplo k6
export default function () {
  const res = http.get(`${BASE_URL}/api/health`);
  check(res, {
    "status 200": (r) => r.status === 200,
    "latency < 500ms": (r) => r.timings.duration < 500,
  });
}
```

### Golden tests — o snapshot inteligente

**O que são:** comparam output atual contra um "golden file" (snapshot aprovado). Se mudou, o teste falha e você decide se a mudança é intencional.

**Quando usar:**
- Respostas de API que têm formato estável
- Relatórios HTML/PDF gerados
- Outputs de CLI
- Queries SQL geradas por ORMs
- Qualquer output onde "mudou sem querer" é um bug

**Características:**
- Fáceis de criar (gera o golden na primeira execução)
- Detectam regressões sutis que testes manuais não pegariam
- Precisam de review quando falham — nem toda mudança é bug
- Golden files vivem no repo e são versionados

```javascript
// Exemplo de golden test
test("API response matches golden", () => {
  const response = generateReport(inputData);
  expect(response).toMatchSnapshot();  // ou compara com arquivo .golden
});
```

**Regra:** quando o golden falha, NÃO atualize automaticamente. Leia o diff, entenda a mudança, e só então aprove.

---

## Suites e contagem

{Adaptar: suites com contagem de testes — manter atualizado.}

| Suite | Tipo | Testes | Cobertura alvo |
|---|---|---|---|
| {security.test.js} | Unitário | {117} | 100% |
| {domain-rules.test.js} | Unitário | {75} | 100% |
| {auth.test.js} | Integração | {49} | 100% |
| {routes.test.js} | Integração | {29} | 80% |
| {utils.test.js} | Unitário | {15} | 80% |
| {e2e/*.spec.js} | E2E | {25} | — |
| **Total** | | **{310}** | |

## Política de cobertura

### Como pensar cobertura

Cobertura NÃO é um número para atingir — é uma ferramenta para encontrar código não testado. 100% de cobertura com testes ruins é pior que 80% com testes bons.

**Priorizar cobertura por risco, não por volume:**

| Risco do módulo | Cobertura alvo | Exemplos |
|---|---|---|
| **Crítico** — regra de negócio, segurança, dinheiro | 100% | auth, payments, permissions, business rules |
| **Alto** — fluxo principal do usuário | 90%+ | core features, API routes, data processing |
| **Médio** — suporte ao fluxo | 80%+ | middleware, validators, formatters |
| **Baixo** — infra, utilitários, admin | 70%+ | adapters, email templates, admin CRUD |

### O que cobrir em cada nível

**100% obrigatório (módulos críticos):**
- {Adaptar: modulos criticos — security, session, auth, payments, etc.}
- Todos os branches (if/else, switch, try/catch)
- Edge cases documentados na spec
- Error paths — não só happy path

**80% mínimo (módulos de suporte):**
- {Adaptar: modulos de suporte — adapters, email, middleware utils, CRUD routes}
- Happy path + principais erros
- Branches de segurança (mesmo em módulos "simples")

### Cobertura que NÃO conta

- Testes que passam mas não validam nada (`expect(true).toBe(true)`)
- Cobertura por acidente (linha executada mas não verificada)
- Testes de template literal (`expect("Hello " + name).toBe("Hello John")`)
- Snapshot tests sem review (atualizados automaticamente)

### Cobertura que o Istanbul NÃO mede (mas existe)

Istanbul/c8 só instrumenta arquivos carregados via `require`/`import` dentro do processo de teste. **Routes testadas via supertest (HTTP) aparecem 0% no Istanbul**, mesmo sendo exercitadas pelos testes de integração e golden tests.

**Solução recomendada:**
1. Excluir `routes/` do `collectCoverageFrom` — Istanbul não consegue medir, então o 0% é noise
2. Medir cobertura de routes via golden tests (snapshots de endpoints) — report separado
3. No report consolidado, mostrar as duas métricas lado a lado:
   - "Services & Middleware" → Istanbul (import direto, medição precisa)
   - "Routes & Endpoints" → Golden tests (supertest, medição por endpoint)

**Não incluir routes no Istanbul e interpretar 0% como "não testado"** — isso gera falsa urgência sobre código que está coberto por outro tipo de teste.

---

## Padrões de mock

### Regras fundamentais de mock

1. **Mocks ANTES dos imports (JS).** No Jest, `jest.mock()` é hoisted, mas a declaração deve aparecer antes dos `require`/`import` do módulo testado. Em Go, use interfaces — a injeção acontece na construção do struct.
2. **Cleanup entre testes.** JS: `beforeEach(() => jest.clearAllMocks())`. Go: cada teste cria suas próprias instâncias (table-driven tests). Sem isso, estado de um teste vaza para o próximo.
3. **Mock o mínimo necessário.** Mocks demais = testes que passam com código quebrado. Se pode testar com implementação real (in-memory, testcontainers), preferir.
4. **Mock fiel ao contrato.** O mock deve respeitar o mesmo formato de retorno da implementação real. Mock que retorna `{ data: "ok" }` quando o real retorna `{ rows: [...] }` gera falsa confiança. Em Go, o mock implementa a mesma interface que a dependência real.

### Abordagem de mock por linguagem

**JavaScript:** `jest.mock()` substitui módulos inteiros. Flexível mas frágil — se o módulo real muda a API, o mock não quebra (falsa confiança).

**Go:** interfaces + injeção de dependência. O mock implementa a mesma interface, então se a interface muda, o mock não compila. Mais seguro por design.

**C# (Moq / NSubstitute):** `Mock<IInterface>()` gera implementação em runtime a partir da interface. Se a interface muda, o mock pode não quebrar em compilação (diferente do Go), mas ao chamar `.Setup()` numa assinatura inexistente o compilador alerta. Mais seguro usar `NSubstitute` com verificação em compile-time.

**Rust (mockall):** `#[automock]` gera implementação de mock para traits. Se o trait muda, o mock gerado é regenerado na compilação — não compila se o código de teste chamar método inexistente. Análogo ao Go em segurança.

**Dart (Mockito):** `@GenerateMocks([Classe])` com build_runner gera mocks em compile time. Similar ao Go: se a interface muda, o código gerado muda e o compilador pega inconsistências.

```go
// Interface que a dependência real e o mock implementam
type UserRepository interface {
    FindByID(ctx context.Context, id string) (*User, error)
    Create(ctx context.Context, user *User) error
}

// Mock
type mockUserRepo struct {
    findByIDFn func(ctx context.Context, id string) (*User, error)
    createFn   func(ctx context.Context, user *User) error
}

func (m *mockUserRepo) FindByID(ctx context.Context, id string) (*User, error) {
    return m.findByIDFn(ctx, id)
}
func (m *mockUserRepo) Create(ctx context.Context, user *User) error {
    return m.createFn(ctx, user)
}

// Uso no teste
func TestGetUser(t *testing.T) {
    repo := &mockUserRepo{
        findByIDFn: func(ctx context.Context, id string) (*User, error) {
            return &User{ID: id, Name: "Test"}, nil
        },
    }
    svc := NewUserService(repo)  // injeção de dependência

    user, err := svc.GetUser(context.Background(), "uuid-1")
    assert.NoError(t, err)
    assert.Equal(t, "Test", user.Name)
}
```

### Mock básico de banco de dados

```javascript
// {ADAPTAR à stack}

// Mocks ANTES dos imports
jest.mock("../../db", () => ({
  query: jest.fn(),
  connect: jest.fn(),
  on: jest.fn(),
}));

const db = require("../../db");
const { myFunction } = require("../../services/my-service");

beforeEach(() => {
  jest.clearAllMocks();
  db.query.mockReset();
});

test("should return user by ID", async () => {
  db.query.mockResolvedValueOnce({ rows: [{ id: "uuid-1", name: "Test" }] });
  const result = await myFunction("uuid-1");
  expect(result.name).toBe("Test");
  expect(db.query).toHaveBeenCalledWith(
    expect.stringContaining("WHERE id = $1"),
    ["uuid-1"]
  );
});
```

### Mock de transactions (connect → client)

Operações que usam `BEGIN/COMMIT/ROLLBACK` precisam de mock mais elaborado — simular o client com `query`, `release`, e tracking de chamadas:

```javascript
// {ADAPTAR à stack}
function createMockClient(queryResponses = []) {
  let callIndex = 0;
  const queries = [];
  const client = {
    query: jest.fn(async (sql, params) => {
      queries.push({ sql, params });
      return queryResponses[callIndex++] || { rows: [] };
    }),
    release: jest.fn(),
  };
  return { client, queries };
}

// Uso no teste
test("should rollback on error", async () => {
  const { client, queries } = createMockClient([
    { rows: [] },  // BEGIN
    { rows: [{ id: "1" }] },  // SELECT
    // INSERT vai falhar — simulamos no teste
  ]);
  client.query.mockRejectedValueOnce(new Error("constraint_violation"));
  db.connect.mockResolvedValueOnce(client);

  await expect(myTransactionalFunction()).rejects.toThrow();

  // Verificar que ROLLBACK foi chamado
  expect(queries.some(q => q.sql === "ROLLBACK")).toBe(true);
  expect(client.release).toHaveBeenCalled();
});
```

### Mock de JWT para testes de rota

Testes de endpoint precisam simular autenticação. Gerar token real com a lib de JWT, usando o mesmo secret do ambiente de teste:

```javascript
// {ADAPTAR à stack}
const jwt = require("jsonwebtoken");
const request = require("supertest");
const app = require("../../app");

function generateTestToken(payload = {}) {
  return jwt.sign(
    { id: "test-uuid", email: "test@test.com", ...payload },
    process.env.JWT_SECRET || "test-secret",
    { expiresIn: "1h", issuer: "{your-issuer}" }
  );
}

test("should return 200 with valid token", async () => {
  const token = generateTestToken();
  db.query.mockResolvedValueOnce({ rows: [{ id: "test-uuid" }] });

  const res = await request(app)
    .get("/api/protected-resource")
    .set("Authorization", `Bearer ${token}`)
    .expect(200);
});

test("should return 401 without token", async () => {
  await request(app)
    .get("/api/protected-resource")
    .expect(401);
});

test("should return 403 with wrong role", async () => {
  const token = generateTestToken({ role: "viewer" });  // precisa de "admin"
  await request(app)
    .get("/api/admin/users")
    .set("Authorization", `Bearer ${token}`)
    .expect(403);
});
```

### Mock de serviços compostos (webhook = externo + DB + email)

Webhooks e fluxos complexos precisam mockar múltiplas dependências de uma vez. Organizar por "cenário", não por "dependência":

```javascript
// {ADAPTAR à stack}
jest.mock("../../db", () => ({ query: jest.fn(), connect: jest.fn() }));
jest.mock("../../services/email-service", () => ({ send: jest.fn() }));
jest.mock("../../services/external-service", () => ({ verify: jest.fn() }));

const db = require("../../db");
const email = require("../../services/email-service");
const external = require("../../services/external-service");

function setupHappyPath() {
  external.verify.mockResolvedValueOnce({ valid: true, eventId: "evt_123" });
  db.query
    .mockResolvedValueOnce({ rows: [] })           // check duplicata
    .mockResolvedValueOnce({ rows: [{ id: "1" }] }) // INSERT
    ;
  email.send.mockResolvedValueOnce({ success: true });
}

test("webhook happy path — processes event", async () => {
  setupHappyPath();
  const res = await request(app)
    .post("/api/webhook")
    .set("x-signature", "valid-sig")
    .send({ type: "payment.completed", data: { id: "pay_1" } })
    .expect(200);
});

test("webhook duplicate — returns 200 without processing", async () => {
  external.verify.mockResolvedValueOnce({ valid: true });
  db.query.mockResolvedValueOnce({ rows: [{ id: "existing" }] });  // já existe

  const res = await request(app)
    .post("/api/webhook")
    .set("x-signature", "valid-sig")
    .send({ type: "payment.completed", data: { id: "pay_1" } })
    .expect(200);

  expect(email.send).not.toHaveBeenCalled();  // não reprocessou
});
```

### Quando mockar vs quando usar real

| Dependência | Mock (JS) | Mock (Go) | Real | Decisão |
|---|---|---|---|---|
| Banco de dados | jest.mock, mock-pool | interface + struct | SQLite in-memory, testcontainers | **Real** se testar queries SQL; **Mock** se testar lógica que usa o resultado |
| Serviço externo (API) | jest.mock, nock, MSW | interface + struct | Sandbox do serviço | **Mock** quase sempre; **Real** apenas em E2E ou smoke tests |
| JWT / Auth | Token com lib real | Token com lib real | Auth real | **Real** (gerar token) — nunca skip auth no teste |
| Filesystem | memfs, jest.mock | afero, interface | tmpdir | **Mock** para unitários; **Real** para integração |
| Clock/Date | jest.useFakeTimers | clock interface | — | **Mock** sempre que testar expiração, TTL, scheduling |
| Randomness | jest.spyOn(Math, 'random') | rand source injection | — | **Mock** quando determinismo importa |
| E-mail | jest.mock | interface + struct | Mailhog, Ethereal | **Mock** quase sempre; **Real** em E2E com mail catcher |
| HTTP client | jest.mock, nock | interface + httptest | — | **Mock** quase sempre; injetar `http.Client` ou interface |

### Erros comuns de mock

| Erro | Linguagem | Consequência | Correção |
|---|---|---|---|
| Mock depois do import | JS | Módulo carrega implementação real | `jest.mock()` antes de `require()` |
| Sem `clearAllMocks` no beforeEach | JS | Estado vaza entre testes, flakes | `beforeEach(() => jest.clearAllMocks())` |
| Mock retorna formato errado | JS/Go | Teste passa, produção quebra | Verificar formato de retorno real |
| Mock de auth com skip em vez de token | JS/Go | Não testa middleware de auth | Gerar token real com test secret |
| Mock permanente (sem mockReset) | JS | Teste N vê mock de teste 1 | `mockReset()` ou `clearAllMocks()` |
| Mock de tudo num teste de integração | JS/Go | Não testa nada real | Mockar só I/O externo, deixar lógica real |
| Struct mock sem implementar interface | Go | Compila mas não garante contrato | `var _ Interface = (*MockStruct)(nil)` para check em compile-time |
| Mock com estado compartilhado entre testes | Go | Flakes em `t.Parallel()` | Criar instância nova de mock em cada teste |
| Usar `httptest.Server` quando `httptest.NewRequest` basta | Go | Teste mais lento sem necessidade | Server só quando precisa testar client HTTP real |

---

## Cenários obrigatórios por tipo

### Rota/Endpoint

- [ ] Happy path (200/201)
- [ ] Validação de input (400)
- [ ] Auth obrigatório (401)
- [ ] Permissão negada (403)
- [ ] Recurso não encontrado (404)
- [ ] Rate limit (429) — se aplicável
- [ ] Erro interno (500)

### Serviço com banco de dados

- [ ] Operação OK
- [ ] Registro não encontrado
- [ ] Constraint violation (duplicate, FK)
- [ ] Transaction rollback no erro
- [ ] Pool exhaustion / connection error

### Integração com serviço externo

- [ ] Resposta válida
- [ ] Timeout
- [ ] Resposta inválida / malformada
- [ ] Rate limit do serviço
- [ ] Erro de autenticação (401/403 do serviço)

### Webhook

- [ ] Happy path — evento processado
- [ ] Assinatura inválida (403)
- [ ] Evento duplicado (idempotência)
- [ ] Payload inválido
- [ ] Tipo de evento não suportado (ignorar gracefully)

### Regra de negócio

- [ ] Caso base
- [ ] Edge cases (limites, zeros, negativos)
- [ ] Combinações (ex: desconto + cupom + plano gratuito)
- [ ] Overflow / underflow
- [ ] Concorrência (se aplicável)

### CLI / Tool

- [ ] Help text (`--help`) renderiza corretamente
- [ ] Exit code 0 em sucesso, 1 em erro, 2 em uso incorreto
- [ ] stdout contém output esperado, stderr contém erros
- [ ] Flags obrigatórias ausentes → mensagem clara + exit code 2
- [ ] Stdin pipe funciona (se aplicável)
- [ ] Output sem cores quando piped (`NO_COLOR` ou detecção de TTY)

### Mobile

- [ ] Render sem crash nos tamanhos de tela comuns
- [ ] Permissões negadas → fallback graceful
- [ ] Offline → comportamento esperado (cache, fila, mensagem)
- [ ] Deep link resolve para a tela correta
- [ ] Push notification → ação correta ao abrir

### Infra / IaC

- [ ] `plan` sem erros em estado limpo
- [ ] Mudança esperada aparece no diff do plan
- [ ] Mudança destrutiva marcada como tal no plan
- [ ] Módulo reutilizável aceita variáveis obrigatórias
- [ ] State lock funciona (se remoto)

### Library / Package

- [ ] API pública retorna tipos esperados
- [ ] Breaking change: versão anterior falha, nova passa
- [ ] Tree-shaking: import parcial não traz o bundle inteiro
- [ ] Tipos/typings corretos (se TypeScript/typed)

---

## Regras

1. **Testes chamam código de produção real.** NUNCA testar template literals, construções do JS, ou reimplementar a lógica no teste.
2. **Cada bugfix tem teste que reproduz o bug.** O teste deve falhar sem o fix e passar com ele.
3. **Mock o mínimo necessário.** Se pode testar com implementação real (em memória, SQLite, etc.), preferir.
4. **Branches de erro são obrigatórios.** Não só happy path — cobrir catch blocks, validações, edge cases.
5. **Nenhum teste ignorado/exclusivo no commit.** Falhar no CI se detectado. Equivalentes por linguagem: JS/TS → `test.only` / `test.skip`; C# → `[Fact(Skip=...)]` sem justificativa rastreada; Rust → `#[ignore]` sem comentário; Dart → `skip:` sem motivo.
6. **Testes são documentação.** Nome descritivo: `should return 401 when token is expired`, não `test auth`.
7. **Fixture data é controlada.** Usar factories/fixtures, não dados aleatórios que causam flakes.
8. **Golden tests precisam de review.** Nunca atualizar snapshot sem ler o diff e entender a mudança.
9. **E2E cobre fluxos, não lógica.** Se pode testar com unitário/integração, não escreva E2E.
10. **Testes de carga rodam sob demanda.** Não são parte do CI — rodam antes de lançamentos ou quando há suspeita de bottleneck.

## Quando adicionar testes

| Situação | Tipo de teste | Ação |
|---|---|---|
| Nova feature | Unitário + Integração | Happy path + edge cases + erros |
| Bugfix | Unitário (ou Integração) | Teste que reproduz o bug (TDD reverso) |
| Novo endpoint | Integração | Todos os cenários de "Rota/Endpoint" |
| Novo webhook | Integração | Todos os cenários de "Webhook" |
| Novo comando CLI | Unitário + Integração | Todos os cenários de "CLI / Tool" |
| Novo módulo IaC | Integração (Terratest/plan) | Todos os cenários de "Infra / IaC" |
| Nova API de library | Unitário | Todos os cenários de "Library / Package" |
| Fluxo crítico novo | E2E | Fluxo completo do usuário (web/mobile) |
| Refator | — | Testes existentes devem continuar passando |
| Mudança de regra de negócio | Unitário | Atualizar + novo cenário |
| Antes de lançamento | Carga | Endpoints/comandos críticos sob volume |
| Output estável que não pode mudar | Golden | Snapshot do output esperado |

## Anti-patterns

| Anti-pattern | Por quê é ruim | O que fazer |
|---|---|---|
| Testar implementação, não comportamento | Quebra em refactors que não mudam resultado | Testar input/output, não internos |
| Mock de tudo | Teste sempre passa, código pode estar quebrado | Minimizar mocks, usar real quando possível |
| Testes interdependentes | Ordem importa, flakes aleatórios | Cada teste cria/limpa seu próprio estado |
| `expect(true).toBe(true)` | Cobertura sem validação | Todo `expect` deve validar algo do código |
| Dados aleatórios | Flakes, difícil reproduzir falha | Fixtures determinísticas |
| E2E para tudo | Suite lenta, frágil, cara de manter | E2E só para fluxos que exigem browser |
| Snapshot sem review | Aceita regressão sem perceber | Ler diff antes de atualizar golden |

## Regenerar reports ao modificar testes

Quando testes são adicionados, removidos ou modificados, regenerar os relatórios HTML (se `scripts/reports.sh` existir):

```bash
bash scripts/reports.sh
```

O script auto-detecta quais reports existem e só roda os encontrados (coverage, golden tests, backlog, index).

Para pular re-execução de testes (só regenerar golden reports a partir de snapshots existentes):
```bash
bash scripts/reports.sh --skip-tests
```

## Checklist

- [ ] Testes novos cobrem cenários de sucesso E erro
- [ ] Cada bugfix tem teste que reproduz o bug (TDD reverso)
- [ ] Nenhum `test.only` ou `test.skip` commitado
- [ ] Mocks limitados ao mínimo necessário
- [ ] Fixtures determinísticas (sem dados aleatórios)
- [ ] Golden tests atualizados com review do diff
