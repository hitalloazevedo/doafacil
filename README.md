# doafacil

Monorepo do projeto doafacil.

## Estrutura

- `app/` — aplicativo mobile em Flutter.
- `backend/` — API/serviço backend (NestJS).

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

### Workflow de build (GitHub Actions)

O workflow em `.github/workflows/code-quality.yml` roda a cada push e pull request, garantindo que o projeto pelo menos compila corretamente. As etapas rodam dentro de `app/` e são: `dart format` (formatação), `flutter analyze` (lint), `flutter test` (testes) e `flutter build web` (build).

### Pre-commit hook de lint

O hook em `.githooks/pre-commit` roda localmente antes de cada commit: formata os arquivos `.dart` staged em `app/` com `dart format` e executa `flutter analyze`, bloqueando o commit caso existam erros de análise.

Para habilitar o hook após clonar o repositório, execute:

```
git config core.hooksPath .githooks
```
