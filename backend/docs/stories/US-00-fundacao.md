---
id: US-00
titulo: Fundação do projeto
modulo: fundacao
depende_de: []
rotas: []
schemas: [Donor, Ong, Admin, ItemDonation, DeliveryConfirmationRecord, ErrorResponse]
arquivos:
  - package.json, tsconfig.json, .env.example, docker-compose.yml, configs de ESLint, Prettier e Vitest
  - prisma/** (schema, migrações, seed)
  - src/server.ts, src/app.ts, src/config/**, src/db/**, src/shared/**
  - src/jobs/index.ts (vazio)
  - src/modules/*/ (routers vazios) e src/modules/ongs/** (rota de referência)
  - test/helpers/**, test/fundacao/**, test/ongs/US-13-perfil-ong.test.ts
  - README.md (seção "Como rodar")
status: a-fazer
---

# US-00 · Fundação do projeto

> Leia antes: [AGENTS.md](../../AGENTS.md) e [openapi.yaml](../../../openapi.yaml).

## História

Como time que vai implementar o backend em paralelo, quero o projeto montado com tudo o que é compartilhado já pronto, para que cada agente só precise escrever o próprio módulo.

Esta é a única história que cria ou altera arquivos compartilhados. Tudo o que outros módulos vão precisar de `prisma/`, `src/db`, `src/shared`, `src/app.ts` e `test/helpers` tem que sair daqui.

## Critérios de aceite

### CA-1 · Projeto sobe com os comandos padrão
- **Dado** um clone limpo, dentro de `backend/`, com `.env` criado a partir do `.env.example`
- **Quando** rodo `docker compose up -d`, `npm install`, `npm run db:migrate`, `npm run db:seed` e `npm run dev`
- **Então** o servidor escuta na porta `3000` e `GET /api/v1/rota-inexistente` retorna `404` com `{"message": "Rota não encontrada."}`

### CA-2 · Dados persistem
- **Dado** um registro gravado no banco
- **Quando** o servidor e o container do Postgres são reiniciados
- **Então** o registro continua lá (o `docker-compose.yml` usa um volume nomeado)

### CA-3 · Esquema completo do contrato
- **Dado** o `prisma/schema.prisma`
- **Então** ele já tem todas as entidades que as outras histórias usam, e nenhuma outra história precisa criar migração:
  - os enums do contrato (`UserType`, `RegistrationStatus`, `Cause`, `ItemDonationCategory`, `PixKeyType`, `DonationStatus`, `CancelActor`) como `enum` do Prisma;
  - conta de acesso com `email` **único entre todos os perfis**, `passwordHash` e `userType`, ligada a um perfil;
  - `Donor`, `Admin` e `Ong` com todos os campos do contrato; `Ong.taxID` único, `registrationStatus` padrão `pending`, `featured` padrão `false`, `causes` e `acceptedCategories` como listas nativas;
  - `ItemDonation` com todos os campos do contrato;
  - `DeliveryConfirmation` com `donationId`, `codeHash`, `plainCodeForOng`, `expiresAt`, `failedAttempts` (padrão 0) e `createdAt`;
  - `createdAt` e `updatedAt` internos em todas as entidades (a US-16 ordena ONGs por `createdAt`), sem aparecer nas respostas que o contrato não prevê.

### CA-4 · Autenticação
- **Dado** uma rota protegida por `requireAuth`
- **Quando** a requisição vem sem header, com token malformado, assinado com outro segredo ou expirado
- **Então** a resposta é `401` com a mensagem padrão do `AGENTS.md`
- **E** com token válido, `req.user` traz `accountId`, `userType` e `profileId`

### CA-5 · Perfil da rota
- **Dado** uma rota com `requireRole('ong')`
- **Quando** chega um token válido de `donor` ou `admin`
- **Então** a resposta é `403` com a mensagem padrão

### CA-6 · Validação pelo contrato
- **Dado** o `express-openapi-validator` carregando o `../openapi.yaml` (raiz do monorepo)
- **Quando** chega `POST /api/v1/auth/login` com `{"email": "nao-e-email"}`
- **Então** a resposta é `400` com `message` começando por `Dados inválidos:`
- **E** com `NODE_ENV=test`, uma resposta fora do contrato faz o teste falhar

### CA-7 · Erro inesperado
- **Dado** um handler que lança um erro comum (não `AppError`)
- **Então** a resposta é `500` com `{"message": "Erro interno no servidor."}`, sem stack trace

### CA-8 · CORS
- **Quando** chega um preflight `OPTIONS` vindo de `http://localhost:5000`
- **Então** a resposta libera a origem, os métodos `GET`, `POST`, `PATCH` e o header `Authorization`

### CA-9 · Seed
- **Quando** rodo `npm run db:seed`
- **Então** o banco tem:
  - 1 admin `admin@doafacil.com`;
  - as 7 ONGs de `docs/seed/ongs.json`, com os mesmos `id`, `registrationStatus` e `featured` (5 aprovadas, 2 em destaque, 2 pendentes);
  - 1 doador de exemplo `maria@email.com`;
  - todas as contas com a senha de `SEED_PASSWORD`, guardada com `bcrypt`.
- **E** rodar o seed duas vezes não duplica nada

### CA-10 · Serializers
- **Dado** `src/shared/serializers.ts`
- **Então** existem `serializeDonor`, `serializeOng`, `serializeAdmin`, `serializeItemDonation` e `serializeOngSummary`, cada um devolvendo exatamente os campos do schema do contrato
- **E** `serializeOng` preenche `monthlyCompletedDonations` com as doações `completed` da ONG cujo `completedAt` cai no mês corrente
- **E** nenhum serializer devolve hash de senha ou `codeHash`

### CA-11 · Segurança
- **Dado** `src/shared/security.ts`
- **Então** existem `hashPassword`, `verifyPassword`, `hashCode` e `verifyCode`, todos com `bcrypt`

### CA-12 · Mês corrente no fuso de São Paulo
- **Dado** o relógio em `2026-12-01T02:00:00Z` (ainda 30/11 em São Paulo)
- **Quando** chamo `startOfCurrentMonth()`
- **Então** o resultado é `2026-11-01T03:00:00.000Z`

### CA-13 · Helpers de teste
- **Dado** `test/helpers`
- **Então** existem `createDonor`, `createOng` (aceita `registrationStatus`, `featured`, `acceptedCategories`), `createAdmin`, `createDonation` (aceita `status`, `code`, `expiresAt`, `failedAttempts`, `completedAt`) e `authHeader(usuario)`
- **E** o banco de teste é zerado antes de cada teste

### CA-14 · Testes isolados entre execuções
- **Dado** duas execuções de `npm test` ao mesmo tempo, em pastas diferentes, apontando para o mesmo Postgres
- **Então** as duas passam: cada execução e cada worker do Vitest usa um schema próprio (ex.: `test_<pid>_<VITEST_POOL_ID>`), criado no setup e apagado no fim

### CA-15 · Montagem dos módulos
- **Dado** o `app.ts`
- **Então** ele monta em `/api/v1` os routers `auth`, `donors`, `ongs`, `donations` e `admin`, cada um exportado do seu `*.routes.ts`
- **E** o `server.ts` chama `startJobs()` de `src/jobs/index.ts`, que começa vazia

### CA-16 · Rota de referência
- **Dado** a [US-13](US-13-perfil-ong.md)
- **Então** ela está implementada em `src/modules/ongs/` seguindo todos os padrões do `AGENTS.md`, com os testes dos seus CAs passando

### CA-17 · Qualidade
- **Então** `npm test` e `npm run lint` passam, e o README tem a seção "Como rodar" com os comandos e as contas do seed
- **E** o workflow `.github/workflows/backend-quality.yml` passa no PR: o `package-lock.json` está commitado (o CI usa `npm ci`) e os testes usam o Postgres indicado por `DATABASE_URL`, sem depender do `docker compose`

## Fora de escopo

- Qualquer rota além da US-13.
- O cronjob de vencimento (US-12): aqui `startJobs()` fica vazia.

## Notas

- A busca por nome sem diferenciar maiúsculas (US-06) usa `mode: 'insensitive'` do Prisma no Postgres; nenhuma extensão é necessária.
- Os routers vazios existem para que os agentes da onda 1 nunca precisem editar o `app.ts`.
