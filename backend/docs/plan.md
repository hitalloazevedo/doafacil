# Plano de implementação

O trabalho paralelo é dividido por **módulo**, não por história. Cada agente é dono de um módulo e implementa as histórias dele em sequência. Assim dois agentes nunca editam o mesmo arquivo.

Caminhos de arquivo neste plano e nas histórias são relativos a `backend/`. O contrato fica na raiz do monorepo (`../openapi.yaml`).

## Ondas

```mermaid
flowchart LR
  F[US-00 Fundação<br/>+ US-13 referência] --> A[auth<br/>US-01..04]
  F --> D[donors<br/>US-05]
  F --> O[ongs<br/>US-06, 07, 14]
  F --> N[donations<br/>US-08..12, 15]
  F --> M[admin<br/>US-16, 17]
  A --> I[Integração<br/>e2e + revisão]
  D --> I
  O --> I
  N --> I
  M --> I
```

| Onda | O que roda | Agentes | Libera a próxima quando |
| --- | --- | --- | --- |
| 0 | US-00 Fundação, incluindo a US-13 como rota de referência | 1 | US-00 mergeada, `npm test` e `npm run lint` passando |
| 1 | Os 5 módulos, em paralelo | 5 | Todos os módulos mergeados com a suíte passando |
| 2 | Integração | 1 | Teste e2e passando e revisão de contrato sem pendências |

## Módulos

| Módulo | Histórias, nesta ordem | Pode alterar |
| --- | --- | --- |
| auth | US-01, US-02, US-03, US-04 | `src/modules/auth/**`, `test/auth/**` |
| donors | US-05 | `src/modules/donors/**`, `test/donors/**` |
| ongs | US-06, US-07, US-14 (a US-13 já vem pronta da fundação) | `src/modules/ongs/**`, `test/ongs/**` |
| donations | US-08, US-09, US-10, US-11, US-12, US-15 | `src/modules/donations/**`, `src/jobs/**`, `test/donations/**` |
| admin | US-16, US-17 | `src/modules/admin/**`, `test/admin/**` |

O módulo donations é o maior; se quiser equilibrar, comece por ele.

## Índice das histórias

| ID | História | Rota | Módulo |
| --- | --- | --- | --- |
| [US-00](stories/US-00-fundacao.md) | Fundação do projeto | — | fundação |
| [US-01](stories/US-01-login.md) | Login | `POST /auth/login` | auth |
| [US-02](stories/US-02-cadastro-doador.md) | Cadastro de doador | `POST /auth/register/donor` | auth |
| [US-03](stories/US-03-cadastro-ong.md) | Cadastro de ONG | `POST /auth/register/ong` | auth |
| [US-04](stories/US-04-sessao-atual.md) | Sessão atual | `GET /auth/me` | auth |
| [US-05](stories/US-05-perfil-doador.md) | Perfil do doador | `GET`, `PATCH /donors/me` | donors |
| [US-06](stories/US-06-listar-ongs.md) | Listar ONGs aprovadas | `GET /ongs` | ongs |
| [US-07](stories/US-07-detalhe-ong.md) | Detalhe da ONG | `GET /ongs/{id}` | ongs |
| [US-08](stories/US-08-registrar-doacao.md) | Registrar doação de item | `POST /donations` | donations |
| [US-09](stories/US-09-historico-doador.md) | Histórico do doador | `GET /donations/me` | donations |
| [US-10](stories/US-10-editar-doacao.md) | Editar doação pendente | `PATCH /donations/{id}` | donations |
| [US-11](stories/US-11-confirmar-entrega.md) | Confirmar entrega com código | `POST /donations/{id}/confirm` | donations |
| [US-12](stories/US-12-cancelar-doacao.md) | Cancelar doação e cronjob de vencimento | `POST /donations/{id}/cancel` | donations |
| [US-13](stories/US-13-perfil-ong.md) | Perfil da própria ONG (rota de referência) | `GET /ongs/me` | fundação |
| [US-14](stories/US-14-editar-perfil-ong.md) | Editar perfil da ONG | `PATCH /ongs/me` | ongs |
| [US-15](stories/US-15-painel-doacoes-ong.md) | Painel de doações recebidas | `GET /ongs/me/donations` | donations |
| [US-16](stories/US-16-listar-cadastros-admin.md) | Listar cadastros para revisão | `GET /admin/ongs` | admin |
| [US-17](stories/US-17-aprovar-rejeitar-ong.md) | Aprovar ou rejeitar ONG | `PATCH /admin/ongs/{id}/status` | admin |

## Protocolo do agente de módulo

Para cada história do módulo, na ordem da tabela:

1. Leia `AGENTS.md`, a história e os schemas que ela cita no `openapi.yaml`.
2. Mude o `status` do frontmatter para `em-andamento`.
3. Escreva os testes dos critérios de aceite (um por `CA-n`) e faça commit: `test(US-XX): critérios de aceite`.
4. Implemente até os testes passarem. Commit: `feat(US-XX): <título>`.
5. Rode a suíte inteira e o lint.
6. Mude o `status` para `em-revisao` e siga para a próxima história do módulo.

Trabalhe numa branch por módulo (`mod/<modulo>`) e abra um PR por módulo.

Se travar (contrato ambíguo, precisa alterar arquivo compartilhado, teste de outra história quebrando), pare e reporte com o motivo. Não contorne.

## Protocolo do orquestrador

- Só inicie a onda 1 depois da US-00 mergeada.
- Um agente por módulo; dentro do módulo, histórias em sequência.
- Antes de aceitar uma história, confira se os testes cobrem os CAs como estão escritos (o agente pode ter escrito testes fáceis demais).
- Pedidos de mudança em arquivo compartilhado são resolvidos por você, num PR separado, e os módulos fazem rebase.
- Ao aceitar, mude o `status` da história para `concluida`.

## Onda 2 · Integração

- [ ] Teste e2e em `test/e2e/` percorrendo: cadastro de ONG → aprovação pelo admin → ONG aparece em `GET /ongs` → doador cadastra → registra doação → ONG vê o código no painel → doador confirma com o código → estatísticas da ONG e `monthlyCompletedDonations` atualizados.
- [ ] Revisão de contrato: toda rota do `openapi.yaml` implementada, com todos os status documentados cobertos por pelo menos um teste.
- [ ] Teste manual com o app Flutter apontando para o servidor local, usando as contas do seed.
