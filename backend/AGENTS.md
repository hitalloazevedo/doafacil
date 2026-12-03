# AGENTS.md — Backend DoaFácil

Contexto obrigatório para qualquer agente (ou pessoa) que implemente uma história do backend. Leia inteiro antes de começar. A stack e os padrões abaixo são fixos: não troque biblioteca nem invente outro jeito de fazer algo que já tem padrão aqui.

O repositório é um monorepo:

```
openapi.yaml    contrato da API, compartilhado (raiz)
app/            app Flutter, pronto (não altere)
backend/        esta API — todos os caminhos deste arquivo são relativos a backend/
```

## O que é

API REST JSON em Node.js para o app Flutter **DoaFácil**, que já está pronto. O app conecta doadores a ONGs: o doador registra uma doação de item, leva até a ONG e confirma a entrega com um código de 4 caracteres que a ONG passa pessoalmente. A doação via Pix acontece fora do app: ele só exibe a chave Pix da ONG.

Perfis de usuário (`userType`):

- `donor`: doa itens e confirma entregas.
- `ong`: recebe doações e mantém o próprio perfil. Precisa ser aprovada para aparecer no app.
- `admin`: aprova ou rejeita cadastros de ONGs. Só existe via seed.

## Fontes da verdade

| Arquivo | Define | Pode alterar? |
| --- | --- | --- |
| `../openapi.yaml` | Rotas, campos, enums, status HTTP | Não |
| `../app/` | O app Flutter que consome a API | Não |
| `docs/stories/US-XX-*.md` | Comportamento esperado de cada rota | Não (só o campo `status` do frontmatter) |
| `docs/plan.md` | Ordem, dependências, módulo de cada história | Não |
| `src/modules/ongs/` (após a US-00) | Implementação de referência dos padrões abaixo | Só o dono do módulo ongs |

Todos os comandos (`npm`, `docker compose`, `prisma`) rodam de dentro de `backend/`.

Se a história e o contrato discordarem, ou se faltar informação para decidir, **pare e reporte**. Não invente rota, campo ou status fora do contrato.

## Stack (fixa)

| Camada | Escolha |
| --- | --- |
| Runtime | Node.js 22 LTS, TypeScript em modo `strict`, ESM |
| HTTP | Express 5 (trata `async` nativamente: nada de `try/catch` só para repassar erro) |
| Validação de entrada | `express-openapi-validator` lendo `../openapi.yaml`: corpo, query, path e enums |
| Validação de saída | o mesmo validador com `validateResponses: true` quando `NODE_ENV=test` |
| Banco | PostgreSQL 17, rodando via `docker compose` |
| ORM | Prisma (layout padrão: `prisma/schema.prisma`, `prisma/migrations/`, `prisma/seed.ts`) |
| Senhas e códigos | `bcrypt` (custo 10) |
| Token | `jsonwebtoken`, HS256, expiração `JWT_EXPIRES_IN` (padrão `7d`) |
| Agendamento | `node-cron` |
| Testes | Vitest + Supertest, com um schema do Postgres isolado por execução |
| Qualidade | ESLint + Prettier |

Os enums do contrato viram `enum` do Prisma, e `causes` e `acceptedCategories` viram listas nativas (`Cause[]`, `ItemDonationCategory[]`).

## Estrutura de pastas

```
docker-compose.yml        PostgreSQL de desenvolvimento e testes      US-00
prisma/
  schema.prisma           esquema completo do contrato               US-00
  migrations/             migrações                                  US-00
  seed.ts                 admin, 7 ONGs, 1 doador demo               US-00
src/
  server.ts               sobe o HTTP e chama startJobs()            US-00
  app.ts                  middlewares + um router por módulo         US-00
  config/env.ts           variáveis de ambiente tipadas              US-00
  db/client.ts            PrismaClient único                         US-00
  shared/
    errors.ts             AppError e helpers                         US-00
    auth.ts               requireAuth, requireRole                   US-00
    security.ts           hash e verificação de senha e código       US-00
    serializers.ts        Donor, Ong, Admin, ItemDonation...         US-00
    dates.ts              início do mês em America/Sao_Paulo         US-00
  jobs/index.ts           startJobs()                                US-12
  modules/
    <modulo>/
      <modulo>.routes.ts  HTTP: rota, middlewares, status, resposta
      <modulo>.service.ts regras de negócio e acesso ao banco
test/
  helpers/                factories, tokens, reset do banco          US-00
  <modulo>/US-XX-<slug>.test.ts
  e2e/                    fluxo completo                             integração
```

Módulos: `auth`, `donors`, `ongs`, `donations`, `admin`. Cada história lista no frontmatter (`arquivos`) os caminhos que pode alterar.

## Padrões de código

**Camadas.** O arquivo `*.routes.ts` só cuida de HTTP: aplica middlewares, lê `req`, chama o service e responde. Toda regra de negócio e todo acesso ao Prisma ficam no `*.service.ts`. O service nunca recebe `req`/`res`: recebe valores simples e devolve dados ou lança `AppError`.

**Rotas.** Cada módulo exporta um `Router` com o caminho completo de cada rota (ex.: `/ongs/me`). O `app.ts` monta todos em `/api/v1`. Rotas fixas vêm antes das com parâmetro (`/ongs/me` antes de `/ongs/:id`).

```ts
// src/modules/ongs/ongs.routes.ts
export const ongsRouter = Router();

ongsRouter.get('/ongs/me', requireAuth, requireRole('ong'), async (req, res) => {
  const ong = await ongsService.getOwnProfile(req.user.profileId);
  res.status(200).json(serializeOng(ong));
});
```

**Erros.** Lance sempre `AppError` pelos helpers de `src/shared/errors.ts`; o handler central converte em `{"message": "..."}`. Nunca responda erro direto com `res.status(4xx)`.

```ts
// src/modules/ongs/ongs.service.ts
export async function getOwnProfile(ongId: string) {
  const ong = await prisma.ong.findUnique({ where: { id: ongId }, include: ongInclude });
  if (!ong) throw notFound('ONG não encontrada.');
  return ong;
}
```

| Helper | Status | Mensagem padrão |
| --- | --- | --- |
| `badRequest(msg)` | 400 | específica do caso, ex.: `Esta ONG não aceita a categoria escolhida.` |
| `unauthorized()` | 401 | `Sessão inválida ou expirada. Faça login novamente.` |
| `forbidden()` | 403 | `Você não tem permissão para esta ação.` |
| `notFound(msg)` | 404 | `<Recurso> não encontrado(a).`, ex.: `Doação não encontrada.` |
| `conflict(msg)` | 409 | `E-mail já cadastrado.` ou `CNPJ já cadastrado.` |
| (erro inesperado) | 500 | `Erro interno no servidor.` (sem stack trace na resposta) |

Erros de validação do `express-openapi-validator` viram `400` com `Dados inválidos: <campo e motivo>`.

**Autenticação.** `requireAuth` valida o token e preenche `req.user = { accountId, userType, profileId }`. `requireRole('donor' | 'ong' | 'admin')` responde `403` para outro perfil. Use sempre os dois nessa ordem; não leia o header `Authorization` em outro lugar.

**Saída.** Toda resposta passa por um serializer de `src/shared/serializers.ts` (`serializeDonor`, `serializeOng`, `serializeAdmin`, `serializeItemDonation`, `serializeOngSummary`). Nunca devolva um objeto do Prisma direto: é assim que vazam hash de senha e campos internos.

**Escrita em várias tabelas.** Use `prisma.$transaction` (ex.: criar doação + registro de confirmação).

**Datas e mês corrente.** Grave e devolva em UTC (`toISOString()`). Para "no mês corrente", use `startOfCurrentMonth()` de `src/shared/dates.ts`, que calcula no fuso `America/Sao_Paulo`.

**Testes.** Um arquivo por história, um `it` por critério de aceite, com o ID no nome:

```ts
// test/ongs/US-13-perfil-ong.test.ts
describe('US-13 · Perfil da própria ONG', () => {
  it('CA-1 ONG pendente vê o próprio perfil', async () => {
    const ong = await createOng({ registrationStatus: 'pending' });
    const res = await request(app).get('/api/v1/ongs/me').set(authHeader(ong));
    expect(res.status).toBe(200);
    expect(res.body.registrationStatus).toBe('pending');
  });
});
```

Monte o cenário com as factories de `test/helpers` (`createDonor`, `createOng`, `createAdmin`, `createDonation`, `authHeader`), nunca com chamadas a rotas de outro módulo. O banco é zerado antes de cada teste.

Cada execução de testes, e cada worker do Vitest dentro dela, usa um schema próprio do Postgres, criado no setup e apagado no fim. Assim vários agentes podem rodar `npm test` ao mesmo tempo sem apagar os dados um do outro.

**Nomes.** Arquivos em kebab-case, código e identificadores em inglês, mensagens ao usuário em português. Campos JSON exatamente como no contrato.

## Regras de ouro

1. **Só altere os arquivos do seu módulo.** Precisa mudar algo em `prisma/`, `src/shared`, `src/db`, `src/app.ts`, `test/helpers` ou em outro módulo? Pare e reporte; isso é tarefa da fundação ou do orquestrador.
2. **Não altere `../openapi.yaml` nem nada em `../app/`.**
3. **Testes primeiro.** Escreva um teste por critério de aceite (`CA-n`) antes de implementar.
4. **Não mexa em teste de outra história** para fazer o seu passar.
5. **Siga os padrões acima** mesmo quando outro jeito parecer melhor; se achar que um padrão está errado, reporte.
6. **Pronto** = todos os CAs com teste passando, `npm test` inteiro passando, `npm run lint` sem erro e o workflow `Backend Quality` verde no PR.

## Convenções da API

- **Base URL:** `http://localhost:3000/api/v1`. O emulador Android acessa via `http://10.0.2.2:3000/api/v1`.
- **Formato:** JSON na entrada e na saída.
- **Erros:** sempre `{"message": "..."}` em português claro, porque o app mostra essa mensagem direto ao usuário.
- **Autenticação:** `Authorization: Bearer <token>`.
  - `401`: token ausente, inválido ou expirado.
  - `403`: token válido, mas o perfil não pode usar a rota ou o recurso é de outra pessoa.
- **Datas:** ISO 8601 em UTC, ex.: `2026-12-02T14:30:00.000Z`.
- **IDs:** strings únicas. O seed mantém os `id` de `docs/seed/ongs.json`.
- **Tempo de resposta:** bem abaixo de 12 s; o app desiste depois disso.
- **CORS:** liberado para qualquer origem em desenvolvimento (o app web do Flutter roda em outra porta).
- **Nunca devolver:** senha ou hash de senha, `codeHash`. O código em texto (`plainCodeForOng`) só sai como `confirmationCode` em `GET /ongs/me/donations` (US-15).

## Regras de negócio essenciais

1. ONG nasce `pending`. Só ONGs `approved` aparecem nas rotas públicas.
2. E-mail é único entre **todas** as contas (doador, ONG e admin). CNPJ (`taxID`) é único entre ONGs.
3. Toda doação de item nasce `pending` com um código de confirmação:
   - 4 caracteres do alfabeto `ABCDEFGHJKLMNPQRSTUVWXYZ23456789` (sem `0`, `O`, `1`, `I`);
   - validade de 7 dias e no máximo 5 tentativas erradas;
   - guardado como hash para validar e em texto só para o painel da ONG.
4. O doador **nunca** recebe o código pela API: ele o recebe da ONG na entrega.
5. Um cronjob diário cancela doações `pending` vencidas.

## Variáveis de ambiente

| Variável | Exemplo |
| --- | --- |
| `PORT` | `3000` |
| `POSTGRES_HOST_PORT` | `5432` (porta do host publicada pelo `docker compose`; mudar se já estiver ocupada, e mudar a `DATABASE_URL` junto) |
| `DATABASE_URL` | `postgresql://doafacil:doafacil@localhost:5432/doafacil` |
| `JWT_SECRET` | texto longo e aleatório (nunca commitado) |
| `JWT_EXPIRES_IN` | `7d` |
| `SEED_PASSWORD` | senha das contas de exemplo do seed |

O repositório traz um `.env.example`; o `.env` real não é commitado.

## Comandos

| Ação | Comando |
| --- | --- |
| Subir o Postgres | `docker compose up -d` |
| Instalar | `npm install` |
| Migrar banco | `npm run db:migrate` |
| Popular banco (seed) | `npm run db:seed` |
| Rodar em dev | `npm run dev` |
| Testes | `npm test` |
| Lint | `npm run lint` |
