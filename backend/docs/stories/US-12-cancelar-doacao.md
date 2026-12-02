---
id: US-12
titulo: Cancelar doação e cronjob de vencimento
modulo: donations
depende_de: [US-08]
rotas: [POST /donations/{id}/cancel]
schemas: [ItemDonation, CancelActor, ErrorResponse]
arquivos:
  - src/modules/donations/**
  - src/jobs/**
  - test/donations/US-12-cancelar-doacao.test.ts
status: a-fazer
---

# US-12 · Cancelar doação e cronjob de vencimento

> Leia antes: [AGENTS.md](../../AGENTS.md) e [openapi.yaml](../../../openapi.yaml).

## História

Como doador ou ONG, quero cancelar uma doação pendente, para liberar quem não vai mais entregar ou receber.

Além disso, o sistema cancela sozinho as doações que passaram do prazo de 7 dias, para o painel da ONG não acumular pendências mortas.

## Critérios de aceite

### CA-1 · Doador cancela
- **Dado** uma doação `pending` da Maria
- **Quando** ela chama `POST /donations/{id}/cancel` com `{"cancelReason": "Mudança de planos"}`
- **Então** `200` com o `ItemDonation`: `status = "canceled"`, `canceledBy = "donor"`, `canceledAt` preenchido e `cancelReason = "Mudança de planos"`

### CA-2 · ONG destinatária cancela
- **Quando** a ONG destinatária cancela a mesma doação
- **Então** `canceledBy = "ong"`

### CA-3 · Sem motivo
- **Quando** o corpo vem vazio
- **Então** `200` com `cancelReason = null`

### CA-4 · Só doação pendente
- **Dado** uma doação `completed` ou `canceled`
- **Então** `400` com `{"message": "Só doações pendentes podem ser canceladas."}`

### CA-5 · Quem pode cancelar
- **Quando** cancela outro doador, outra ONG ou um admin
- **Então** `403`
- **E** com `id` inexistente, `404` com `{"message": "Doação não encontrada."}`

### CA-6 · Função de vencimento
- **Dado** 3 doações: `pending` vencida, `pending` dentro do prazo e `completed` vencida
- **Quando** chamo `expirePendingDonations(agora)` do service de donations
- **Então** só a primeira vira `canceled`, com `canceledBy = "system"`, `canceledAt = agora` e `cancelReason = "Prazo de entrega expirado."`
- **E** a função devolve quantas doações cancelou (`1`)

### CA-7 · Idempotente
- **Quando** `expirePendingDonations` roda de novo logo em seguida
- **Então** nada muda e ela devolve `0`

### CA-8 · Agendamento diário
- **Dado** `startJobs()` em `src/jobs/index.ts`
- **Então** ela agenda `expirePendingDonations` com `node-cron` para rodar 1 vez por dia, às 03:00 no fuso `America/Sao_Paulo` (expressão `0 3 * * *`)
- **E** falhas do job são registradas no log sem derrubar o servidor

## Notas

- A US-11 também verifica o prazo na hora da confirmação, porque uma doação pode vencer entre duas execuções do job.
- Os testes chamam `expirePendingDonations` direto; não esperam o relógio do cron.
