---
id: US-02
titulo: Cadastro de doador
modulo: auth
depende_de: [US-00]
rotas: [POST /auth/register/donor]
schemas: [RegisterDonorRequest, AuthResponse, Donor, Address, ErrorResponse]
arquivos:
  - src/modules/auth/**
  - test/auth/US-02-cadastro-doador.test.ts
status: a-fazer
---

# US-02 · Cadastro de doador

> Leia antes: [AGENTS.md](../../AGENTS.md) e [openapi.yaml](../../../openapi.yaml).

## História

Como visitante, quero criar uma conta de doador, para começar a doar sem passar por aprovação.

## Critérios de aceite

### CA-1 · Cadastro válido já entra logado
- **Quando** `POST /auth/register/donor` com e-mail, senha de 6+ caracteres, `firstName`, `lastName`, `whatsappNumber` e `address` completo
- **Então** `201` com um `AuthResponse`: `token`, `userType = "donor"` e o `donor` criado
- **E** o token funciona em rotas protegidas

### CA-2 · Senha guardada com hash
- **Dado** o cadastro do CA-1
- **Então** o banco guarda só o hash `bcrypt`, e nenhuma resposta contém a senha nem o hash

### CA-3 · E-mail já usado por qualquer perfil
- **Dado** uma ONG ou admin com e-mail `contato@ong.org`
- **Quando** um doador tenta se cadastrar com `contato@ong.org`
- **Então** `409` com `{"message": "E-mail já cadastrado."}`

### CA-4 · Dados inválidos
- **Quando** falta um campo obrigatório, o e-mail é inválido, a senha tem menos de 6 caracteres ou falta `street`, `city`, `state` ou `zipCode`
- **Então** `400`, e nada é gravado

## Fora de escopo

- Confirmação de e-mail.
