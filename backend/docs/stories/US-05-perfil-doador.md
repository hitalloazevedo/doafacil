---
id: US-05
titulo: Perfil do doador
modulo: donors
depende_de: [US-00]
rotas: [GET /donors/me, PATCH /donors/me]
schemas: [Donor, UpdateDonorRequest, Address, ErrorResponse]
arquivos:
  - src/modules/donors/**
  - test/donors/US-05-perfil-doador.test.ts
status: a-fazer
---

# US-05 · Perfil do doador

> Leia antes: [AGENTS.md](../../AGENTS.md) e [openapi.yaml](../../../openapi.yaml).

## História

Como doador, quero ver e editar meus dados, para manter contato e endereço corretos.

## Critérios de aceite

### CA-1 · Ver o próprio perfil
- **Dado** um doador autenticado
- **Quando** `GET /donors/me`
- **Então** `200` com o `Donor` do token

### CA-2 · Edição parcial
- **Dado** o doador `Maria Silva`
- **Quando** `PATCH /donors/me` com `{"lastName": "Souza"}`
- **Então** `200` com `lastName = "Souza"`, e os demais campos sem mudança

### CA-3 · Trocar endereço
- **Quando** `PATCH /donors/me` com um `address` completo
- **Então** o endereço é substituído inteiro e devolvido na resposta

### CA-4 · Trocar e-mail
- **Quando** `PATCH /donors/me` com um e-mail livre
- **Então** `200`, e a conta de acesso no banco passa a ter o e-mail novo (é ele que o login usa; o fluxo completo é coberto no teste e2e)

### CA-5 · E-mail de outra conta
- **Dado** uma ONG com e-mail `contato@ong.org`
- **Quando** o doador tenta trocar o e-mail para `contato@ong.org`
- **Então** `409` com `{"message": "E-mail já cadastrado."}`, e nada muda

### CA-6 · Dados inválidos
- **Quando** o e-mail é inválido ou o `address` vem incompleto
- **Então** `400`

### CA-7 · Outros perfis
- **Dado** um token de ONG ou admin
- **Quando** ele chama `GET` ou `PATCH /donors/me`
- **Então** `403`

## Fora de escopo

- Troca de senha (não está no contrato).
