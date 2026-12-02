# Especificação do backend DoaFácil

Esta pasta é o backend do monorepo do DoaFácil. O app Flutter (`app/`) já está pronto e consome a API descrita em `openapi.yaml`, na raiz. Falta implementar o servidor Node.js.

A especificação foi organizada para ser implementada por você e/ou por vários agentes de IA em paralelo, sem que um atrapalhe o outro.

## Estrutura do repositório

```
openapi.yaml          contrato da API (fonte da verdade, compartilhado)
app/                  app Flutter
backend/
  AGENTS.md           contexto para quem implementa: stack, padrões, regras de ouro
  CLAUDE.md           faz o Claude Code carregar o AGENTS.md
  README.md           este arquivo
  docs/plan.md        ordem, dependências, módulos e protocolo dos agentes
  docs/stories/       uma história por arquivo, com critérios de aceite testáveis
  docs/seed/ongs.json as 7 ONGs que o app usa como dados de exemplo
```

O workflow `.github/workflows/backend-quality.yml` roda `npm run lint` e `npm test` com um PostgreSQL de serviço sempre que `backend/` ou `openapi.yaml` mudam. Ele passa a valer assim que a US-00 criar o `package.json`.

## Como começar

1. Implemente a **US-00 (Fundação)** primeiro, sozinho ou com um único agente. Ela monta o projeto, o Postgres via Docker, o esquema completo do banco, os arquivos compartilhados e uma rota de referência.
2. Com a US-00 concluída, rode a **onda paralela**: um agente por módulo, conforme `docs/plan.md`.
3. Feche com a **integração**: teste ponta a ponta e revisão contra o contrato.

Ao usar agentes, abra cada um dentro de `backend/` para que ele carregue o `AGENTS.md`.

## Testar com o app

O app Flutter aponta para `http://localhost:3000/api/v1` (no emulador Android, `http://10.0.2.2:3000/api/v1`). Para outra URL, de dentro de `app/`:

```
flutter run --dart-define=API_URL=http://<host>:<porta>/api/v1
```

## Decisões já tomadas

Estas regras foram definidas com o time do app e já estão no contrato ou nas histórias:

- Stack fixa: Express 5 + TypeScript, Prisma + PostgreSQL 17, Vitest + Supertest. Detalhes e padrões de código no `AGENTS.md`.
- A US-00 implementa a US-13 (`GET /ongs/me`) como rota de referência, que os outros módulos copiam.
- Confirmar entrega de doação que não está `pending` retorna `400` (US-11).
- Trocar o e-mail para um já usado por outra conta retorna `409` em `PATCH /donors/me` e `PATCH /ongs/me` (US-05, US-14).
- Um cronjob diário cancela doações `pending` vencidas, com `canceledBy = "system"` (US-12).
- `GET /ongs/{id}` de ONG não aprovada retorna `404` (US-07).
- `name` e `taxID` enviados em `PATCH /ongs/me` são ignorados (US-14).
- "Mês corrente" nas estatísticas usa o fuso `America/Sao_Paulo`.

Se o contrato parecer errado ou incompleto, não altere o `openapi.yaml` por conta própria: fale com o time do app.
