---
id: US-13
titulo: Perfil da própria ONG
modulo: fundacao
depende_de: []
rotas: [GET /ongs/me]
schemas: [Ong, ErrorResponse]
arquivos:
  - src/modules/ongs/**
  - test/ongs/US-13-perfil-ong.test.ts
status: a-fazer
---

# US-13 · Perfil da própria ONG

> Leia antes: [AGENTS.md](../../AGENTS.md) e [openapi.yaml](../../../openapi.yaml).
>
> Esta história é a **rota de referência** e é implementada dentro da [US-00](US-00-fundacao.md). Os outros módulos copiam os padrões dela: router, service, serializer, erro e teste.

## História

Como ONG, quero ver meu perfil e meu status de cadastro, para saber se já posso receber doações.

## Critérios de aceite

### CA-1 · ONG pendente vê o próprio perfil
- **Dado** uma ONG com `registrationStatus = "pending"`
- **Quando** ela chama `GET /ongs/me` com o próprio token
- **Então** a resposta é `200` com a `Ong` completa e `registrationStatus = "pending"`

### CA-2 · ONG rejeitada também vê o perfil
- **Dado** uma ONG `rejected`
- **Quando** ela chama `GET /ongs/me`
- **Então** a resposta é `200` com `registrationStatus = "rejected"`

### CA-3 · Estatística do mês
- **Dado** uma ONG aprovada com 2 doações `completed` neste mês e 1 no mês passado
- **Quando** ela chama `GET /ongs/me`
- **Então** `monthlyCompletedDonations = 2`

### CA-4 · Sem token
- **Quando** a requisição vem sem `Authorization`
- **Então** a resposta é `401`

### CA-5 · Outro perfil
- **Dado** um token de doador ou de admin
- **Quando** ele chama `GET /ongs/me`
- **Então** a resposta é `403`

## Fora de escopo

- Editar o perfil (US-14).
