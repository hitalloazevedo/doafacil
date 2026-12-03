---
id: US-07
titulo: Detalhe da ONG
modulo: ongs
depende_de: [US-00]
rotas: [GET /ongs/{id}]
schemas: [Ong, ErrorResponse]
arquivos:
  - src/modules/ongs/**
  - test/ongs/US-07-detalhe-ong.test.ts
status: a-fazer
---

# US-07 · Detalhe da ONG

> Leia antes: [AGENTS.md](../../AGENTS.md) e [openapi.yaml](../../../openapi.yaml).

## História

Como doador, quero ver o perfil completo de uma ONG, para decidir o que doar, copiar a chave Pix e saber como chegar até ela.

## Critérios de aceite

### CA-1 · ONG aprovada
- **Dado** a ONG aprovada `prato-cheio`
- **Quando** `GET /ongs/prato-cheio`, sem token
- **Então** `200` com a `Ong` completa, incluindo `acceptedCategories`, `pixKey`, `pixKeyType`, `address` e `whatsappNumber`

### CA-2 · Doações concluídas no mês
- **Dado** a ONG com 3 doações `completed` neste mês, 1 no mês passado e 2 `pending`
- **Quando** `GET /ongs/{id}`
- **Então** `monthlyCompletedDonations = 3`

### CA-3 · ONG inexistente
- **Quando** `GET /ongs/nao-existe`
- **Então** `404` com `{"message": "ONG não encontrada."}`

### CA-4 · ONG não aprovada não é pública
- **Dado** uma ONG `pending` e outra `rejected`
- **Quando** `GET /ongs/{id}` de cada uma
- **Então** `404` com a mesma mensagem do CA-3

## Notas

- `GET /ongs/me` (US-13) já existe no mesmo router e precisa continuar declarada **antes** de `/ongs/:id`.
