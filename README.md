# doafacil

## Estrutura do repositório

```
openapi.yaml   contrato da API, compartilhado entre app e backend
app/           app Flutter
backend/       API Node.js (especificação em backend/README.md)
```

Comandos do Flutter rodam dentro de `app/`; os do backend, dentro de `backend/`.

## Estratégia de branches

- **main**: código em produção.
- **staging**: código em validação.
- **feat/ticket-id**: branches de funcionalidades (uma por feature/ticket).
- **bug/ticket-id**: branches de correção de bugs (uma por bug/ticket).

Regras:

- Toda pull request precisa de pelo menos uma aprovação antes do merge.
- Toda pull request deve ser aberta primeiro contra a `staging` (feat/bug -> staging).
- Apenas a `staging` pode ser mergeada na `main` (staging -> main).

## Qualidade de código

### Workflows (GitHub Actions)

- `.github/workflows/code-quality.yml` roda a cada push e pull request sobre o app, dentro de `app/`: `dart format` (formatação), `flutter analyze` (lint), `flutter test` (testes) e `flutter build web` (build).
- `.github/workflows/backend-quality.yml` roda quando `backend/` ou `openapi.yaml` mudam: sobe um PostgreSQL de serviço e executa `npm run lint` e `npm test`. Enquanto o projeto Node não existir (`backend/package.json`), ele só registra que não há nada a verificar.

### Pre-commit hook de lint

O hook em `.githooks/pre-commit` roda localmente antes de cada commit: formata os arquivos `.dart` staged em `app/` com `dart format` e executa `flutter analyze` dentro de `app/`, bloqueando o commit caso existam erros de análise.

Para habilitar o hook após clonar o repositório, execute:

```
git config core.hooksPath .githooks
```
