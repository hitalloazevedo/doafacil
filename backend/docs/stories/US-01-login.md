---
id: US-01
titulo: Login
modulo: auth
depende_de: [US-00]
rotas: [POST /auth/login]
schemas: [LoginRequest, AuthResponse, MeResponse, ErrorResponse]
arquivos:
  - src/modules/auth/**
  - test/auth/US-01-login.test.ts
status: a-fazer
---

# US-01 · Login

> Leia antes: [AGENTS.md](../../AGENTS.md) e [openapi.yaml](../../../openapi.yaml).

## História

Como usuário cadastrado (doador, ONG ou admin), quero entrar com e-mail e senha, para acessar a área do meu perfil.

O app decide qual tela abrir pelo `userType` da resposta.

## Critérios de aceite

### CA-1 · Login de doador
- **Dado** o doador `maria@email.com` com senha `segredo123`
- **Quando** `POST /auth/login` com `{"email": "maria@email.com", "password": "segredo123"}`
- **Então** `200` com `token`, `userType = "donor"`, `donor` preenchido e `ong` e `admin` iguais a `null`

### CA-2 · Login de ONG em qualquer status
- **Dado** uma ONG `pending`, outra `approved` e outra `rejected`
- **Quando** cada uma faz login com as próprias credenciais
- **Então** todas recebem `200` com `userType = "ong"` e `ong.registrationStatus` correspondente

### CA-3 · Login de admin
- **Dado** o admin do seed
- **Quando** ele faz login
- **Então** `200` com `userType = "admin"` e `admin` preenchido (`id`, `email`, `name`)

### CA-4 · Token funciona nas rotas protegidas
- **Dado** o `token` devolvido no CA-1
- **Quando** é usado em `Authorization: Bearer <token>` numa rota com `requireAuth`
- **Então** a requisição é aceita

### CA-5 · Senha errada
- **Quando** `POST /auth/login` com e-mail existente e senha errada
- **Então** `401` com `{"message": "E-mail ou senha inválidos."}`

### CA-6 · E-mail inexistente
- **Quando** `POST /auth/login` com e-mail que não existe
- **Então** `401` com a **mesma** mensagem do CA-5 (não revelar qual dos dois falhou)

### CA-7 · Corpo inválido
- **Quando** falta `password` ou a senha tem menos de 6 caracteres
- **Então** `400`

## Fora de escopo

- Recuperação de senha e logout no servidor (o app só apaga o token).
