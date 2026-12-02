---
id: US-17
titulo: Aprovar ou rejeitar ONG
modulo: admin
depende_de: [US-00]
rotas: [PATCH /admin/ongs/{id}/status]
schemas: [Ong, RegistrationStatus, ErrorResponse]
arquivos:
  - src/modules/admin/**
  - test/admin/US-17-aprovar-rejeitar-ong.test.ts
status: a-fazer
---

# US-17 · Aprovar ou rejeitar ONG

> Leia antes: [AGENTS.md](../../AGENTS.md) e [openapi.yaml](../../../openapi.yaml).

## História

Como admin, quero aprovar ou rejeitar um cadastro e escolher os destaques da Home, para manter o catálogo confiável.

## Critérios de aceite

### CA-1 · Aprovar
- **Dado** uma ONG `pending`
- **Quando** o admin chama `PATCH /admin/ongs/{id}/status` com `{"registrationStatus": "approved"}`
- **Então** `200` com a `Ong` e `registrationStatus = "approved"`, gravado no banco

### CA-2 · Rejeitar
- **Quando** o corpo é `{"registrationStatus": "rejected"}`
- **Então** `200` com `registrationStatus = "rejected"`

### CA-3 · Aprovar já em destaque
- **Quando** o corpo é `{"registrationStatus": "approved", "featured": true}`
- **Então** `featured = true`

### CA-4 · Destaque não enviado
- **Dado** uma ONG com `featured = true`
- **Quando** o corpo traz só `registrationStatus`
- **Então** `featured` continua `true`

### CA-5 · Qualquer transição
- **Dado** uma ONG `rejected`
- **Quando** o admin envia `approved`
- **Então** `200` (o admin pode rever uma decisão)

### CA-6 · Status inválido
- **Quando** `registrationStatus` é `pending` ou outro valor fora de `approved` e `rejected`
- **Então** `400`

### CA-7 · ONG inexistente
- **Então** `404` com `{"message": "ONG não encontrada."}`

### CA-8 · Perfis
- **Dado** um token de doador ou ONG
- **Então** `403`

## Notas

- O efeito no catálogo público (ONG aprovada aparece em `GET /ongs`) é testado na US-06 e no e2e, não aqui.
