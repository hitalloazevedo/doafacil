---
id: US-08
titulo: Registrar doação de item
modulo: donations
depende_de: [US-00]
rotas: [POST /donations]
schemas: [CreateItemDonationRequest, DonorItemDonationView, ItemDonation, OngSummary, DeliveryConfirmationRecord, ErrorResponse]
arquivos:
  - src/modules/donations/**
  - test/donations/US-08-registrar-doacao.test.ts
status: a-fazer
---

# US-08 · Registrar doação de item

> Leia antes: [AGENTS.md](../../AGENTS.md) e [openapi.yaml](../../../openapi.yaml).

## História

Como doador, quero registrar o que vou levar a uma ONG, para que ela saiba o que esperar.

Ao criar a doação, o servidor gera o código que a ONG vai passar ao doador na entrega. O doador nunca recebe esse código pela API.

## Critérios de aceite

### CA-1 · Doação criada
- **Dado** um doador e a ONG aprovada `prato-cheio`, que aceita `food`
- **Quando** `POST /donations` com `{"ongId": "prato-cheio", "category": "food", "description": "3 pacotes de arroz 5kg"}`
- **Então** `201` com um `DonorItemDonationView`: `status = "pending"`, `donorId` do token, `createdAt` preenchido, `completedAt`, `canceledAt`, `canceledBy` e `cancelReason` nulos
- **E** o campo `ong` traz `id`, `name`, `whatsappNumber` e `coverImageUrl` da ONG

### CA-2 · Código de confirmação gerado
- **Dado** a doação do CA-1
- **Então** existe um registro de confirmação, gravado na **mesma transação**, com:
  - código em texto que casa com `^[ABCDEFGHJKLMNPQRSTUVWXYZ23456789]{4}$`;
  - `codeHash` que valida esse código com `verifyCode`;
  - `expiresAt` = `createdAt` + 7 dias;
  - `failedAttempts = 0`.

### CA-3 · Código sorteado com segurança
- **Então** o código usa `crypto.randomInt` (nunca `Math.random`), e 50 doações seguidas não geram todas o mesmo código

### CA-4 · Doador não vê o código
- **Então** a resposta não tem `confirmationCode`, `codeHash` nem o código em nenhum campo

### CA-5 · ONG inexistente ou não aprovada
- **Quando** `ongId` não existe, ou é de ONG `pending` ou `rejected`
- **Então** `404` com `{"message": "ONG não encontrada."}`, e nada é gravado

### CA-6 · Categoria não aceita
- **Dado** uma ONG com `acceptedCategories = ["clothing"]`
- **Quando** o doador envia `category = "food"`
- **Então** `400` com `{"message": "Esta ONG não aceita a categoria escolhida."}`

### CA-7 · Descrição curta
- **Quando** `description` tem menos de 3 caracteres
- **Então** `400`

### CA-8 · Perfis
- **Quando** a requisição vem sem token
- **Então** `401`
- **E** com token de ONG ou admin, `403`

## Fora de escopo

- Limite de doações por doador.
