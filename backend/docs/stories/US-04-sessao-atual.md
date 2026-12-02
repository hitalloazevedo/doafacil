---
id: US-04
titulo: Sessão atual
modulo: auth
depende_de: [US-00]
rotas: [GET /auth/me]
schemas: [MeResponse, Donor, Ong, Admin, ErrorResponse]
arquivos:
  - src/modules/auth/**
  - test/auth/US-04-sessao-atual.test.ts
status: a-fazer
---

# US-04 · Sessão atual

> Leia antes: [AGENTS.md](../../AGENTS.md) e [openapi.yaml](../../../openapi.yaml).

## História

Como usuário que reabre o app, quero continuar logado, para não digitar a senha a cada acesso.

Ao abrir, o app chama `GET /auth/me` com o token salvo. Se der `401`, ele apaga o token e volta para o login.

## Critérios de aceite

### CA-1 · Sessão de cada perfil
- **Dado** um token válido de doador, de ONG e de admin
- **Quando** cada um chama `GET /auth/me`
- **Então** `200` com `userType` correto, o objeto do perfil preenchido e os outros dois `null`

### CA-2 · Dados atuais, não os do login
- **Dado** um doador que fez login e depois mudou o `firstName` no banco
- **Quando** ele chama `GET /auth/me` com o token antigo
- **Então** a resposta traz o `firstName` novo

### CA-3 · Status atual da ONG
- **Dado** uma ONG que fez login `pending` e depois foi aprovada
- **Quando** ela chama `GET /auth/me`
- **Então** `ong.registrationStatus = "approved"`

### CA-4 · Token inválido
- **Quando** o token está ausente, malformado ou expirado
- **Então** `401`

## Fora de escopo

- Renovação automática de token.
