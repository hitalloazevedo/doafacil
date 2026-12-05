<div align="center">

<img src="app/assets/icons/doa-facil-icon.svg" alt="DoaFácil" width="88" />

# DoaFácil

**Doe para ONGs verificadas perto de você.**

Aplicativo mobile que conecta doadores a instituições sociais aprovadas: descubra o que cada ONG precisa, apoie via Pix ou agende a entrega de itens com confirmação por código.


![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)
![NestJS](https://img.shields.io/badge/NestJS-10-E0234E?logo=nestjs&logoColor=white)
![Prisma](https://img.shields.io/badge/Prisma-ORM-2D3748?logo=prisma&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-17-4169E1?logo=postgresql&logoColor=white)
![GitHub Actions](https://img.shields.io/badge/CI-GitHub%20Actions-2088FF?logo=githubactions&logoColor=white)

<img src="docs/screenshots/home.png" width="230" alt="Tela inicial" />
<img src="docs/screenshots/detalhe-ong.png" width="230" alt="Detalhe da ONG" />
<img src="docs/screenshots/minhas-doacoes.png" width="230" alt="Minhas doações" />

</div>

---

## Sumário

- [O problema](#o-problema)
- [A solução](#a-solução)
- [Telas](#telas)
- [Funcionalidades por perfil](#funcionalidades-por-perfil)
- [Como funciona a doação de itens](#como-funciona-a-doação-de-itens)
- [Arquitetura](#arquitetura)
- [Stack](#stack)
- [Qualidade e processo](#qualidade-e-processo)
- [Como rodar](#como-rodar)

## O problema

Quem quer doar costuma esbarrar em três dúvidas: **para quem doar**, **o que a instituição realmente precisa** e **se a doação chegou ao destino**. Do lado das ONGs, falta um canal simples para divulgar necessidades e acompanhar as entregas combinadas.

## A solução

O DoaFácil reúne essas pontas em um único app:

- **Só ONGs verificadas.** Toda instituição passa pela aprovação de um administrador antes de aparecer para os doadores.
- **Necessidades explícitas.** Cada ONG informa as causas que apoia (animais, fome, crianças, educação…) e as categorias de itens que aceita (alimentos, higiene, medicamentos…). O app só oferece ao doador as categorias aceitas.
- **Entrega rastreável.** Cada doação de item gera um código de confirmação que a ONG entrega ao doador no momento da coleta. A doação só é concluída quando o doador informa esse código.
- **Transparência.** A página da ONG mostra o impacto do mês (doações de itens concluídas), e o painel da instituição consolida o que está pendente e o que já foi recebido.

## Telas

### Descoberta (visitante e doador)

| Início | Busca por causa | Detalhe da ONG |
|:---:|:---:|:---:|
| <img src="docs/screenshots/home.png" width="240" /> | <img src="docs/screenshots/busca.png" width="240" /> | <img src="docs/screenshots/detalhe-ong.png" width="240" /> |
| Destaques e atalhos por causa, acessíveis sem login. | Busca por nome com filtro de causas. | Categorias aceitas, causas, impacto do mês, localização e ações de doação. |

### Doação

| Doação de itens | Intenção registrada | Doação via Pix |
|:---:|:---:|:---:|
| <img src="docs/screenshots/doacao-item.png" width="240" /> | <img src="docs/screenshots/doacao-registrada.png" width="240" /> | <img src="docs/screenshots/doacao-pix.png" width="240" /> |
| Só aparecem as categorias que a ONG aceita. | Próximos passos e atalho para combinar a entrega pelo WhatsApp. | Valores sugeridos ou livres; o app exibe a chave Pix da ONG. |

### Acompanhamento e conta

| Minhas doações | Perfil do doador | Cadastro |
|:---:|:---:|:---:|
| <img src="docs/screenshots/minhas-doacoes.png" width="240" /> | <img src="docs/screenshots/perfil-doador.png" width="240" /> | <img src="docs/screenshots/cadastro.png" width="240" /> |
| Status de cada doação, confirmação por código, edição e cancelamento. | Dados de contato e endereço, com edição. | Conta de doador ou de ONG, com endereço preenchido pelo CEP (ViaCEP). |

### Painel da ONG e administração

| Minha ONG | Painel de doações | Gestão de cadastros (admin) |
|:---:|:---:|:---:|
| <img src="docs/screenshots/minha-ong.png" width="240" /> | <img src="docs/screenshots/painel-recebidas.png" width="240" /> | <img src="docs/screenshots/admin-cadastros.png" width="240" /> |
| Perfil público da instituição, editável pela própria ONG. | Indicadores do mês, doações a receber e o código de confirmação de cada entrega. | Aprovação ou rejeição de ONGs, com filtro por status. |

## Funcionalidades por perfil

O app tem navegação própria para cada tipo de usuário, decidida a partir da sessão autenticada:

| Perfil | O que pode fazer |
|---|---|
| **Visitante** | Navegar pela home, buscar ONGs por nome ou causa e ver os detalhes de cada instituição. O login só é pedido nas áreas pessoais. |
| **Doador** | Registrar doações de itens, doar via Pix, acompanhar o histórico, confirmar entregas com o código da ONG, editar ou cancelar doações pendentes e manter o próprio perfil. |
| **ONG** | Editar o perfil público (causas, categorias aceitas, chave Pix, WhatsApp e endereço), acompanhar doações ativas e recebidas, fornecer o código de entrega e cancelar coletas. |
| **Administrador** | Revisar cadastros de ONGs e aprová-los ou rejeitá-los. Só ONGs aprovadas ficam visíveis para os doadores. |

## Como funciona a doação de itens

```mermaid
sequenceDiagram
    actor Doador
    participant App
    participant API
    actor ONG

    Doador->>App: Escolhe a ONG, a categoria e descreve os itens
    App->>API: POST /donations
    API-->>API: Gera um código de 4 caracteres (guardado com hash bcrypt)
    API-->>App: Doação "Aguardando coleta"
    Doador->>ONG: Combina a entrega pelo WhatsApp
    ONG->>App: Consulta o código no painel
    ONG-->>Doador: Informa o código na entrega
    Doador->>App: Digita o código
    App->>API: POST /donations/{id}/confirm
    API-->>App: Doação "Concluída" e impacto do mês atualizado
```

Regras aplicadas pelo backend:

- O código expira em **7 dias** e é bloqueado após **5 tentativas erradas**.
- A ONG só recebe doações das categorias que declarou aceitar.
- Doador e ONG podem cancelar uma doação enquanto ela estiver pendente.
- "Mês corrente" nas estatísticas usa o fuso `America/Sao_Paulo`.

## Arquitetura

O repositório é um **monorepo** com o app, a API e o contrato que os une:

```
doafacil/
├── openapi.yaml      contrato da API (fonte da verdade entre app e backend)
├── app/              app Flutter
├── backend/          API REST em NestJS + Prisma + PostgreSQL
└── docs/screenshots/ imagens deste README
```

### App (Flutter)

O app segue o padrão **BLoC** em camadas:

```
UI (pages e widgets)  →  BLoC (estado e eventos)  →  Data Providers  →  API REST / ViaCEP
```

- **`lib/bloc/`**: um BLoC por contexto (`auth`, `ongs`, `donor_donations`, `my_ong`, `ong_received`, `admin_ongs`, `cep`).
- **`lib/core/data_providers/`**: cliente HTTP centralizado (`ApiClient`) com token JWT persistido em `shared_preferences`, mais um provider por recurso e um para o ViaCEP.
- **`lib/core/models/`**: modelos tipados (usuários, ONG, doações, causas, categorias, tipos de chave Pix).
- **`lib/core/theme/`**: cores, estilos de botão, inputs e a identidade visual de causas e categorias.
- **Navegação por papel:** o `AppShell` monta as abas conforme o perfil autenticado (visitante, doador, ONG ou admin).
- **Injeção de dependências:** os data providers são injetáveis no `MainApp`, o que permite testar as telas com fakes, sem rede.

### Backend (NestJS)

- Módulos por domínio: `auth`, `donors`, `ongs`, `donations`, `admin`.
- Autenticação com **JWT** e senhas com **bcrypt**; autorização por papel com `@Roles()` e `RolesGuard`.
- Validação de entrada com `class-validator` e um filtro global que padroniza as respostas de erro.
- **Prisma ORM** com migrações e seed das ONGs de exemplo.
- Documentação interativa via **Swagger** em `/api/docs`.

### Contrato primeiro

O `openapi.yaml` na raiz define todos os endpoints e foi escrito antes da implementação. O backend foi especificado em **histórias de usuário com critérios de aceite** ([`backend/docs/stories/`](backend/docs/stories/)), da fundação (US-00) à aprovação de ONGs (US-17).

## Stack

| Camada | Tecnologias |
|---|---|
| Mobile | Flutter, Dart, `flutter_bloc`, `http`, `shared_preferences`, `flutter_svg` |
| Backend | NestJS 10, TypeScript (strict), Prisma, PostgreSQL 17, JWT, bcrypt, Swagger |
| Integrações | ViaCEP (endereço pelo CEP), WhatsApp (contato entre doador e ONG) |
| Infra e qualidade | Docker Compose, GitHub Actions, ESLint, Prettier, `flutter analyze`, hook de pre-commit |

## Qualidade e processo

- **Testes:** cerca de 90 testes de unidade e de widget no app, cobrindo validadores, formatação de valores, data providers e as principais telas (login, busca, detalhe da ONG, doações, painel da ONG, admin e navegação), com data providers falsos.
- **CI com GitHub Actions:**
  - `code-quality.yml`: `dart format`, `flutter analyze`, `flutter test` e `flutter build web` a cada push e pull request.
  - `backend-quality.yml`: sobe um PostgreSQL de serviço e roda `npm ci`, `prisma generate`, lint e testes sempre que `backend/` ou o contrato mudam.
- **Pre-commit hook** (`.githooks/pre-commit`): formata os arquivos `.dart` alterados e bloqueia o commit se o `flutter analyze` apontar erros.
- **Fluxo de branches:** `feat/*` e `bug/*` → `staging` → `main`, com pelo menos uma aprovação por pull request.

## Como rodar

### Pré-requisitos

- Flutter SDK (Dart ^3.13)
- Node.js 22 (a versão usada no CI) e npm
- Docker (para o PostgreSQL)

### 1. Backend

```bash
cd backend
cp .env.example .env
docker compose up -d          # PostgreSQL na porta 5432
npm install
npm run prisma:generate
npm run prisma:migrate
npm run prisma:seed           # ONGs, doadores e admin de exemplo
npm run start:dev             # http://localhost:3000 (Swagger em /api/docs)
```

> Se a porta 5432 já estiver em uso, ajuste `POSTGRES_HOST_PORT` e a `DATABASE_URL` no `.env`. Veja [`backend/README.md`](backend/README.md).

### 2. App

```bash
cd app
flutter pub get
flutter run                   # emulador Android usa http://10.0.2.2:3000/api/v1 automaticamente
```

Para apontar para outra API:

```bash
flutter run --dart-define=API_URL=http://<host>:<porta>/api/v1
```

### Contas de demonstração

Todas usam a senha definida em `SEED_PASSWORD` (padrão: `doafacil123`).

| Perfil | E-mail |
|---|---|
| Doador | `doador@teste.com` |
| ONG | `ong@teste.com` |
| Administrador | `admin@doafacil.com` |

### Hook de pre-commit

```bash
git config core.hooksPath .githooks
```

---

<div align="center">
Projeto acadêmico desenvolvido em equipe na disciplina SI700 (desenvolvimento mobile).
</div>
