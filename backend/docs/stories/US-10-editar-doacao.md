---
id: US-10
titulo: Editar doação pendente
modulo: donations
depende_de: [US-08]
rotas: [PATCH /donations/{id}]
schemas: [UpdateItemDonationRequest, DonorItemDonationView, ErrorResponse]
arquivos:
  - src/modules/donations/**
  - test/donations/US-10-editar-doacao.test.ts
status: a-fazer
---

# US-10 · Editar doação pendente

> Leia antes: [AGENTS.md](../../AGENTS.md) e [openapi.yaml](../../../openapi.yaml).

## História

Como doador, quero corrigir a categoria ou a descrição antes da entrega, para não precisar cancelar e refazer a doação.

## Critérios de aceite

### CA-1 · Editar descrição
- **Dado** uma doação `pending` da Maria
- **Quando** ela chama `PATCH /donations/{id}` com `{"description": "5 pacotes de arroz"}`
- **Então** `200` com o `DonorItemDonationView` atualizado

### CA-2 · Editar categoria aceita
- **Dado** uma ONG que aceita `food` e `hygiene`
- **Quando** a categoria muda de `food` para `hygiene`
- **Então** `200` com `category = "hygiene"`

### CA-3 · Categoria não aceita
- **Quando** a nova categoria não está em `acceptedCategories` da ONG
- **Então** `400` com `{"message": "Esta ONG não aceita a categoria escolhida."}`

### CA-4 · Só doação pendente
- **Dado** uma doação `completed` ou `canceled`
- **Quando** o dono tenta editar
- **Então** `400` com `{"message": "Só doações pendentes podem ser editadas."}`

### CA-5 · Código não muda
- **Dado** uma doação editada
- **Então** o registro de confirmação (código, validade e tentativas) continua o mesmo

### CA-6 · Dono e existência
- **Quando** outro doador tenta editar a doação
- **Então** `403`
- **E** com `id` inexistente, `404` com `{"message": "Doação não encontrada."}`
- **E** com token de ONG ou admin, `403`
