---
id: US-16
titulo: Listar cadastros para revisão
modulo: admin
depende_de: [US-00]
rotas: [GET /admin/ongs]
schemas: [Ong, RegistrationStatus]
arquivos:
  - src/modules/admin/**
  - test/admin/US-16-listar-cadastros-admin.test.ts
status: a-fazer
---

# US-16 · Listar cadastros para revisão

> Leia antes: [AGENTS.md](../../AGENTS.md) e [openapi.yaml](../../../openapi.yaml).

## História

Como admin, quero ver as ONGs aguardando análise, para decidir quem pode receber doações.

## Critérios de aceite

### CA-1 · Padrão é pendentes
- **Dado** 2 ONGs `pending`, 1 `approved` e 1 `rejected`
- **Quando** o admin chama `GET /admin/ongs` sem parâmetro
- **Então** `200` com as 2 pendentes, da cadastrada há mais tempo para a mais recente

### CA-2 · Outros status
- **Quando** `?status=approved` ou `?status=rejected`
- **Então** só voltam ONGs daquele status

### CA-3 · Dados completos
- **Então** cada item é a `Ong` completa (incluindo `taxID`, `email` e chave Pix), para o admin analisar o cadastro

### CA-4 · Status inválido
- **Quando** `?status=xyz`
- **Então** `400`

### CA-5 · Perfis
- **Quando** a requisição vem sem token
- **Então** `401`
- **E** com token de doador ou ONG, `403`

## Notas

- A ordem usa a data de cadastro interna da ONG (`createdAt` no banco, criado na US-00), que não aparece na resposta.
