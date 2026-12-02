# DoaFácil Backend

REST API em **NestJS 10 + TypeScript** para a plataforma de doações DoaFácil (SI700 — UNICAMP).

## Stack

- NestJS 10 (TypeScript strict)
- Prisma ORM + SQLite (`doafacil.db`)
- `@nestjs/jwt` + `bcrypt` para autenticação
- `class-validator` + `class-transformer` para validação de DTOs
- `@nestjs/swagger` — Swagger UI em `/api/docs`
- Prefixo global: `/api/v1`

## Setup

```bash
# 1. Instalar dependências
npm install

# 2. Copiar variáveis de ambiente
cp .env.example .env

# 3. Gerar o cliente Prisma e criar o banco
npm run prisma:generate
npm run prisma:migrate       # cria a migração inicial + doafacil.db

# 4. Popular o banco (admin + 7 ONGs)
npm run prisma:seed

# 5. Rodar em modo desenvolvimento
npm run start:dev
```

A API sobe em `http://localhost:3000` com documentação em `http://localhost:3000/api/docs`.

## Credenciais de seed

| Tipo  | E-mail                     | Senha      |
|-------|----------------------------|------------|
| Admin | `admin@doafacil.com`       | `admin123` |
| ONGs  | e-mail de cada ONG do seed | `ong12345` |

### Contas de teste (desenvolvimento/demo)

| Tipo    | E-mail             | Senha      | Observação                  |
|---------|--------------------|------------|-----------------------------|
| Doador  | `doador@teste.com` | `teste123` | João Teste                  |
| ONG     | `ong@teste.com`    | `teste123` | ONG Teste (já aprovada)     |

## Scripts

| Script               | Ação                                     |
|----------------------|------------------------------------------|
| `start:dev`          | Servidor com hot reload                  |
| `build`              | Compila para `dist/`                     |
| `start:prod`         | Executa a build de produção              |
| `prisma:generate`    | Gera o Prisma Client                     |
| `prisma:migrate`     | Aplica migrações de desenvolvimento      |
| `prisma:seed`        | Popula o banco com admin + ONGs          |

## Endpoints

- **Auth**: `POST /auth/login`, `POST /auth/register/donor`, `POST /auth/register/ong`, `GET /auth/me`
- **Donors**: `GET /donors/me`, `PATCH /donors/me`
- **ONGs**: `GET /ongs`, `GET /ongs/:id`, `GET /ongs/me`, `PATCH /ongs/me`, `GET /ongs/me/donations`
- **Donations**: `POST /donations`, `GET /donations/me`, `PATCH /donations/:id`, `POST /donations/:id/confirm`, `POST /donations/:id/cancel`
- **Admin**: `GET /admin/ongs`, `PATCH /admin/ongs/:id/status`

Todos os caminhos acima têm o prefixo `/api/v1`.

## Regras de negócio

1. Senhas com hash `bcrypt` (10 rounds).
2. JWT via `JWT_SECRET`, validade de 7 dias.
3. ONGs nascem `pending`; apenas `approved` aparecem na listagem pública.
4. Código de entrega: 4 caracteres do alfabeto `ABCDEFGHJKLMNPQRSTUVWXYZ23456789`, hash bcrypt, validade de 7 dias, máximo de 5 tentativas erradas.
5. O `confirmationCode` em texto puro é visível **apenas** para a ONG destinatária em `GET /ongs/me/donations` enquanto a doação está `pending`.
6. O doador **nunca** recebe o `confirmationCode` pela API.
7. `monthlyCompletedDonations`: doações concluídas pela ONG no mês civil corrente.
