---
id: US-11
titulo: Confirmar entrega com código
modulo: donations
depende_de: [US-08]
rotas: [POST /donations/{id}/confirm]
schemas: [ConfirmDeliveryResponse, DeliveryCodeResult, DonorItemDonationView, ErrorResponse]
arquivos:
  - src/modules/donations/**
  - test/donations/US-11-confirmar-entrega.test.ts
status: a-fazer
---

# US-11 · Confirmar entrega com código

> Leia antes: [AGENTS.md](../../AGENTS.md) e [openapi.yaml](../../../openapi.yaml).

## História

Como doador, quero digitar o código que a ONG me passou na entrega, para registrar que a doação foi concluída.

## Regras, nesta ordem

Para uma doação `pending` do doador do token:

1. `failedAttempts` já em 5 → `tooManyAttempts`, sem comparar o código.
2. Agora depois de `expiresAt` → `expired`; a doação vira `canceled` com `canceledBy = "system"`, `canceledAt` e `cancelReason = "Prazo de entrega expirado."`.
3. Código errado → `failedAttempts` + 1 e `wrongCode`.
4. Código certo → `confirmed`; a doação vira `completed` com `completedAt`.

Em todos os casos a resposta é `200` com `result` e `donation` (o estado atual da doação). `ongsHelpedThisMonth` só vem preenchido quando `result = "confirmed"`; nos outros casos é `null`.

## Critérios de aceite

### CA-1 · Código certo
- **Dado** uma doação `pending` com código `A4B2`
- **Quando** o dono envia `{"code": "A4B2"}`
- **Então** `200` com `result = "confirmed"`, `donation.status = "completed"` e `donation.completedAt` preenchido

### CA-2 · ONGs ajudadas no mês
- **Dado** um doador com 2 doações `completed` neste mês para a ONG A e 1 no mês passado para a ONG B
- **Quando** ele confirma uma doação para a ONG B
- **Então** `ongsHelpedThisMonth = 2` (ONGs distintas com doação concluída por ele neste mês, contando a que acabou de confirmar)

### CA-3 · Código errado
- **Quando** o código enviado está errado
- **Então** `200` com `result = "wrongCode"`, `ongsHelpedThisMonth = null`, a doação continua `pending` e `failedAttempts` aumenta 1

### CA-4 · Limite de tentativas
- **Dado** 4 tentativas erradas
- **Quando** chega a 5ª tentativa errada
- **Então** `result = "wrongCode"` e `failedAttempts = 5`
- **E** a tentativa seguinte, mesmo com o código certo, retorna `tooManyAttempts` e a doação continua `pending`

### CA-5 · Prazo vencido
- **Dado** uma doação com `expiresAt` no passado
- **Quando** o dono envia o código certo
- **Então** `result = "expired"`, e `donation` vem `canceled` com `canceledBy = "system"`, `canceledAt` preenchido e `cancelReason = "Prazo de entrega expirado."`

### CA-6 · Ordem das regras
- **Dado** uma doação vencida e com `failedAttempts = 5`
- **Então** `result = "tooManyAttempts"` (a regra 1 vem antes da 2)

### CA-7 · Normalização
- **Quando** o código chega como `" a4b2 "`
- **Então** ele é tratado como `A4B2` (o app já envia em maiúsculas, mas o servidor também normaliza)

### CA-8 · Só doação pendente
- **Dado** uma doação `completed` ou `canceled`
- **Então** `400` com `{"message": "Só doações pendentes podem ser confirmadas."}`

### CA-9 · Dono e existência
- **Quando** outro doador tenta confirmar
- **Então** `403`
- **E** com `id` inexistente, `404` com `{"message": "Doação não encontrada."}`
- **E** com token de ONG ou admin, `403`

### CA-10 · Tentativas simultâneas
- **Dado** 10 requisições com código errado enviadas ao mesmo tempo
- **Então** `failedAttempts` termina em exatamente 5, e as requisições excedentes recebem `tooManyAttempts`
- Use um incremento atômico condicional no banco (atualizar só onde `failedAttempts < 5`), nunca ler-somar-gravar

## Fora de escopo

- A ONG confirmar a entrega pelo lado dela (o fluxo é sempre o doador digitando o código).
