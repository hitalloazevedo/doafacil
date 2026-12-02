# Backend DoaFácil

Backend do monorepo do DoaFácil. O app Flutter (`app/`) consome a API descrita em `openapi.yaml`, na raiz do monorepo (fonte da verdade do contrato).

A especificação para implementação (por pessoas e/ou agentes em paralelo) está em `AGENTS.md` e `docs/`.

## Stack

- **NestJS 10** + TypeScript (modo `strict`)
- **Prisma ORM** + **PostgreSQL 17** (via `docker compose`)
- `@nestjs/jwt` + `bcrypt` (custo 10) para autenticação e códigos
- `class-validator` + `class-transformer` para validação de DTOs
- `@nestjs/swagger` — Swagger UI em `/api/docs`
- Prefixo global: `/api/v1`

## Estrutura do repositório

```
openapi.yaml          contrato da API (fonte da verdade, compartilhado)
app/                  app Flutter
backend/
  AGENTS.md           contexto de implementação: stack, padrões, regras de ouro
  CLAUDE.md           faz o Claude Code carregar o AGENTS.md
  docs/plan.md        ordem, dependências, módulos e protocolo dos agentes
  docs/stories/       uma história por arquivo, com critérios de aceite testáveis
  docs/seed/ongs.json as 7 ONGs que o app usa como dados de exemplo
  prisma/             schema, migrações e seed
  src/                código do servidor NestJS
```

## Como rodar

```bash
# 1. Subir o PostgreSQL
docker compose up -d

# 2. Instalar dependências e preparar o ambiente
npm install
cp .env.example .env

# 3. Gerar o client, migrar e popular o banco
npm run prisma:generate
npm run prisma:migrate
npm run prisma:seed

# 4. Rodar em desenvolvimento
npm run start:dev
```

A API sobe em `http://localhost:3000` com Swagger em `http://localhost:3000/api/docs`.

### Porta do Postgres

O `docker compose` publica o Postgres na porta `5432` do host por padrão. Se essa porta
já estiver ocupada por outro projeto, defina `POSTGRES_HOST_PORT` no `.env` (por exemplo
`5433`) e use a mesma porta na `DATABASE_URL`:

```
POSTGRES_HOST_PORT=5433
DATABASE_URL="postgresql://doafacil:doafacil@localhost:5433/doafacil"
```

Sem isso, o container não sobe (`Bind for :::5432 failed: port is already allocated`) e
o Prisma acaba conectando no Postgres errado — o erro aparece como
`P1000: Authentication failed against database server at localhost`.

## Testar com o app

O app Flutter aponta para `http://localhost:3000/api/v1` (no emulador Android, `http://10.0.2.2:3000/api/v1`). Para outra URL, de dentro de `app/`:

```
flutter run --dart-define=API_URL=http://<host>:<porta>/api/v1
```

## Credenciais de seed

| Tipo    | E-mail               | Senha               | Observação              |
|---------|----------------------|---------------------|-------------------------|
| Admin   | `admin@doafacil.com` | `SEED_PASSWORD`     | Administrador           |
| ONGs    | e-mail de cada ONG   | `SEED_PASSWORD`     | de `docs/seed/ongs.json`|
| Doador  | `maria@email.com`    | `SEED_PASSWORD`     | doador de exemplo       |
| Doador  | `doador@teste.com`   | `SEED_PASSWORD`     | João Teste (demo)       |
| ONG     | `ong@teste.com`      | `SEED_PASSWORD`     | ONG Teste (aprovada)    |

## Endpoints

- **Auth**: `POST /auth/login`, `POST /auth/register/donor`, `POST /auth/register/ong`, `GET /auth/me`
- **Donors**: `GET /donors/me`, `PATCH /donors/me`
- **ONGs**: `GET /ongs`, `GET /ongs/:id`, `GET /ongs/me`, `PATCH /ongs/me`, `GET /ongs/me/donations`
- **Donations**: `POST /donations`, `GET /donations/me`, `PATCH /donations/:id`, `POST /donations/:id/confirm`, `POST /donations/:id/cancel`
- **Admin**: `GET /admin/ongs`, `PATCH /admin/ongs/:id/status`

Todos os caminhos têm o prefixo `/api/v1`.

## Decisões de contrato já tomadas

Definidas com o time do app, já no contrato ou nas histórias:

- A US-13 (`GET /ongs/me`) é a rota de referência que os demais módulos copiam.
- Confirmar entrega de doação que não está `pending` retorna `400` (US-11).
- Trocar o e-mail para um já usado por outra conta retorna `409` em `PATCH /donors/me` e `PATCH /ongs/me` (US-05, US-14).
- Um cronjob diário cancela doações `pending` vencidas, com `canceledBy = "system"` (US-12).
- `GET /ongs/{id}` de ONG não aprovada retorna `404` (US-07).
- `name` e `taxID` enviados em `PATCH /ongs/me` são ignorados (US-14).
- "Mês corrente" nas estatísticas usa o fuso `America/Sao_Paulo`.
- O `confirmationCode` em texto só aparece em `GET /ongs/me/donations` enquanto a doação está `pending`; o doador nunca recebe o código pela API.

Se o contrato parecer errado ou incompleto, não altere o `openapi.yaml` por conta própria: fale com o time do app.
