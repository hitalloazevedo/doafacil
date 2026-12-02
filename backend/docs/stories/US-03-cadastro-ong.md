---
id: US-03
titulo: Cadastro de ONG
modulo: auth
depende_de: [US-00]
rotas: [POST /auth/register/ong]
schemas: [RegisterOngRequest, AuthResponse, Ong, Cause, ItemDonationCategory, PixKeyType, ErrorResponse]
arquivos:
  - src/modules/auth/**
  - test/auth/US-03-cadastro-ong.test.ts
status: a-fazer
---

# US-03 · Cadastro de ONG

> Leia antes: [AGENTS.md](../../AGENTS.md) e [openapi.yaml](../../../openapi.yaml).

## História

Como responsável por uma ONG, quero cadastrar a organização, para receber doações depois que o admin aprovar.

## Critérios de aceite

### CA-1 · Cadastro válido nasce pendente
- **Quando** `POST /auth/register/ong` com todos os campos de `RegisterOngRequest` válidos
- **Então** `201` com `token`, `userType = "ong"` e a `ong` com `registrationStatus = "pending"`, `featured = false` e `monthlyCompletedDonations = 0`

### CA-2 · Token da ONG pendente funciona
- **Dado** a ONG criada no CA-1
- **Quando** ela usa o token em `GET /ongs/me` (pronta desde a US-00)
- **Então** `200` com `registrationStatus = "pending"`

A exclusão de ONGs pendentes do catálogo é testada na US-06.

### CA-3 · E-mail repetido
- **Dado** qualquer conta (doador, ONG ou admin) com o e-mail informado
- **Então** `409` com `{"message": "E-mail já cadastrado."}`

### CA-4 · CNPJ repetido
- **Dado** uma ONG com `taxID = "12.345.678/0001-92"`
- **Quando** outra ONG tenta se cadastrar com o mesmo `taxID`
- **Então** `409` com `{"message": "CNPJ já cadastrado."}`

### CA-5 · Listas e enums
- **Quando** `causes` ou `acceptedCategories` vêm vazios, ou com valor fora do enum, ou `pixKeyType` é inválido
- **Então** `400`, e nada é gravado

### CA-6 · Senha protegida
- **Então** a senha é guardada com `bcrypt` e não aparece em nenhuma resposta

## Fora de escopo

- Validação dos dígitos do CNPJ e upload de imagem (`coverImageUrl` é uma URL informada).
