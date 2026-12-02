---
id: US-15
titulo: Painel de doações recebidas
modulo: donations
depende_de: [US-08]
rotas: [GET /ongs/me/donations]
schemas: [OngDonationsDashboardResponse, OngDonationStats, OngReceivedDonationView, DonationStatus]
arquivos:
  - src/modules/donations/**
  - test/donations/US-15-painel-doacoes-ong.test.ts
status: a-fazer
---

# US-15 · Painel de doações recebidas

> Leia antes: [AGENTS.md](../../AGENTS.md) e [openapi.yaml](../../../openapi.yaml).

## História

Como ONG, quero ver as doações destinadas a mim com o código de cada uma, para passar o código ao doador na entrega.

A rota começa com `/ongs`, mas pertence ao módulo donations: declare-a no router de donations.

## Critérios de aceite

### CA-1 · Só doações desta ONG
- **Dado** a ONG A com 3 doações e a ONG B com 2
- **Quando** a ONG A chama `GET /ongs/me/donations`
- **Então** `200` com as 3 doações dela em `donations`, da mais recente para a mais antiga

### CA-2 · Dados do doador
- **Dado** uma doação da doadora Maria Silva, WhatsApp `+5519999991111`
- **Então** o item traz `donorName = "Maria Silva"` e `donorWhatsapp = "+5519999991111"`

### CA-3 · Código só enquanto pendente
- **Dado** uma doação `pending` com código `A4B2`, uma `completed` e uma `canceled`
- **Então** a pendente traz `confirmationCode = "A4B2"` e as outras duas trazem `confirmationCode = null`

### CA-4 · Filtro por status
- **Quando** `GET /ongs/me/donations?status=pending`
- **Então** `donations` só tem as pendentes

### CA-5 · Estatísticas ignoram o filtro
- **Dado** 3 doações `pending`, 2 `completed` neste mês, 1 `completed` no mês passado e 1 `canceled`
- **Quando** a ONG chama a rota com ou sem `?status=completed`
- **Então** `stats` é sempre `{"pendingCount": 3, "completedThisMonth": 2, "totalCompleted": 3}`

### CA-6 · Sem doações
- **Então** `200` com `stats` zerado e `donations = []`

### CA-7 · Status inválido
- **Quando** `?status=xyz`
- **Então** `400`

### CA-8 · Perfis
- **Dado** um token de doador ou admin
- **Então** `403`

## Notas

- O app também cancela doações por esta tela, usando a rota da US-12.
