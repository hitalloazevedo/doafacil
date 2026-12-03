---
id: US-14
titulo: Editar perfil da ONG
modulo: ongs
depende_de: [US-00]
rotas: [PATCH /ongs/me]
schemas: [UpdateOngRequest, Ong, Address, Cause, ItemDonationCategory, PixKeyType, ErrorResponse]
arquivos:
  - src/modules/ongs/**
  - test/ongs/US-14-editar-perfil-ong.test.ts
status: a-fazer
---

# US-14 · Editar perfil da ONG

> Leia antes: [AGENTS.md](../../AGENTS.md) e [openapi.yaml](../../../openapi.yaml).

## História

Como ONG, quero atualizar descrição, contatos, causas, categorias aceitas e chave Pix, para manter os doadores bem informados.

No app, nome e CNPJ aparecem travados na tela de edição.

## Critérios de aceite

### CA-1 · Edição parcial
- **Quando** `PATCH /ongs/me` com `{"description": "Nova descrição"}`
- **Então** `200` com a `Ong` atualizada e os outros campos sem mudança

### CA-2 · Listas substituídas inteiras
- **Dado** uma ONG com `causes = ["hunger"]`
- **Quando** `PATCH /ongs/me` com `{"causes": ["animals", "health"]}`
- **Então** `causes = ["animals", "health"]`

### CA-3 · Chave Pix
- **Quando** `PATCH /ongs/me` com `{"pixKey": "contato@ong.org", "pixKeyType": "email"}`
- **Então** os dois campos mudam

### CA-4 · Campos protegidos são ignorados
- **Quando** o corpo traz `name`, `taxID`, `registrationStatus` ou `featured` junto com `description`
- **Então** `200`, a `description` muda e os campos protegidos continuam iguais

### CA-5 · ONG pendente também edita
- **Dado** uma ONG `pending`
- **Quando** ela edita o perfil
- **Então** `200`, e o status continua `pending`

### CA-6 · E-mail de outra conta
- **Dado** um doador com e-mail `maria@email.com`
- **Quando** a ONG tenta trocar o e-mail para `maria@email.com`
- **Então** `409` com `{"message": "E-mail já cadastrado."}`, e nada muda

### CA-7 · Dados inválidos
- **Quando** `causes` ou `acceptedCategories` vêm vazios, um valor está fora do enum ou o e-mail é inválido
- **Então** `400`, e nada muda

### CA-8 · Outros perfis
- **Dado** um token de doador ou admin
- **Então** `403`

## Fora de escopo

- Upload de imagem (`coverImageUrl` é uma URL informada).
- Efeito da mudança de `acceptedCategories` em doações já criadas: elas continuam como estão.
