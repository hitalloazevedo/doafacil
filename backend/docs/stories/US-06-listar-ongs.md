---
id: US-06
titulo: Listar ONGs aprovadas
modulo: ongs
depende_de: [US-00]
rotas: [GET /ongs]
schemas: [Ong, Cause]
arquivos:
  - src/modules/ongs/**
  - test/ongs/US-06-listar-ongs.test.ts
status: a-fazer
---

# US-06 · Listar ONGs aprovadas

> Leia antes: [AGENTS.md](../../AGENTS.md) e [openapi.yaml](../../../openapi.yaml).

## História

Como doador, quero buscar ONGs por nome e causa, para encontrar quem precisa da minha ajuda.

A Home do app usa `featured=true` para os destaques; a busca usa `search` e `cause`.

## Critérios de aceite

### CA-1 · Só ONGs aprovadas
- **Dado** 2 ONGs `approved`, 1 `pending` e 1 `rejected`
- **Quando** `GET /ongs`
- **Então** `200` com as 2 aprovadas

### CA-2 · Rota pública
- **Quando** `GET /ongs` sem `Authorization`
- **Então** `200`

### CA-3 · Busca por trecho do nome
- **Dado** as ONGs aprovadas "Prato Cheio" e "Amigos de Patas"
- **Quando** `GET /ongs?search=prato` ou `GET /ongs?search=CHEIO`
- **Então** só "Prato Cheio" volta

### CA-4 · Filtro por causa
- **Dado** uma ONG com `causes = ["animals"]` e outra com `["hunger", "children"]`
- **Quando** `GET /ongs?cause=children`
- **Então** só a segunda volta

### CA-5 · Destaques
- **Dado** 2 ONGs aprovadas, só uma com `featured = true`
- **Quando** `GET /ongs?featured=true`
- **Então** só a destacada volta

### CA-6 · Filtros combinados
- **Quando** `search`, `cause` e `featured` vêm juntos
- **Então** só voltam ONGs que atendem a todos (E lógico)

### CA-7 · Sem resultado
- **Quando** nenhum filtro encontra ONG
- **Então** `200` com `[]` (não `404`)

### CA-8 · Causa inválida
- **Quando** `GET /ongs?cause=xyz`
- **Então** `400`

### CA-9 · Estatística e ordem
- **Então** cada ONG traz `monthlyCompletedDonations` (pelo `serializeOng`) e a lista vem ordenada por `name`, de A a Z

## Fora de escopo

- Paginação (o contrato não tem).
