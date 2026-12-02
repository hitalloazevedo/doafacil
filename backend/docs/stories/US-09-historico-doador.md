---
id: US-09
titulo: Histórico do doador
modulo: donations
depende_de: [US-08]
rotas: [GET /donations/me]
schemas: [DonorItemDonationView, OngSummary]
arquivos:
  - src/modules/donations/**
  - test/donations/US-09-historico-doador.test.ts
status: a-fazer
---

# US-09 · Histórico do doador

> Leia antes: [AGENTS.md](../../AGENTS.md) e [openapi.yaml](../../../openapi.yaml).

## História

Como doador, quero ver minhas doações, para acompanhar o que está pendente e o que já entreguei.

## Critérios de aceite

### CA-1 · Só as minhas, mais recentes primeiro
- **Dado** a doadora Maria com 3 doações criadas em dias diferentes e o doador João com 1
- **Quando** Maria chama `GET /donations/me`
- **Então** `200` com as 3 doações dela, da mais recente para a mais antiga

### CA-2 · Todos os status
- **Dado** doações `pending`, `completed` e `canceled`
- **Então** todas aparecem, com `completedAt`, `canceledAt`, `canceledBy` e `cancelReason` preenchidos quando se aplicam

### CA-3 · Resumo da ONG
- **Então** cada item traz `ong` com `id`, `name`, `whatsappNumber` e `coverImageUrl`

### CA-4 · Nenhum código
- **Então** nenhum item traz `confirmationCode` ou qualquer dado do código

### CA-5 · Sem doações
- **Dado** um doador novo
- **Então** `200` com `[]`

### CA-6 · Perfis
- **Dado** um token de ONG ou admin
- **Então** `403`
