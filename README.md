# Company Factory

[![CI](https://github.com/juuh42dias/company-factory/actions/workflows/ci.yml/badge.svg)](https://github.com/juuh42dias/company-factory/actions/workflows/ci.yml)
![Rails](https://img.shields.io/badge/Rails-8.1-CC0000?logo=rubyonrails&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-17-4169E1?logo=postgresql&logoColor=white)
![Ruby](https://img.shields.io/badge/Ruby-4.1-CC342D?logo=ruby&logoColor=white)
![Status](https://img.shields.io/badge/status-experimental-FF9F4A)
![License](https://img.shields.io/badge/license-MIT-5FE3A1)

> **Projeto experimental para estudo.** Os agentes ainda são fichas de papel (papel, estatuto, ferramentas declaradas e autonomia) — não há execução por modelo de linguagem nem autenticação. Veja [Limites](#limites-e-não-objetivos).

Uma **empresa de agentes de IA organizada como uma empresa de verdade**: departamentos clássicos de ERP, um estatuto por departamento, agentes especializados em cada setor e o trabalho andando por um protocolo de ordens de serviço com porteiras humanas. O setor de **Desenvolvimento** é a **Software Factory** — a esteira de seis estações (A fazer → Fazendo → Testando → Revisão → Deploy → Concluído) que já existe no [Fábrica Lab](https://github.com/juuh42dias/software-factory-lab) — tratada aqui como mais um departamento entre os outros do organograma.

<p align="center">
  <img src="docs/screenshots/painel.png" width="880" alt="Painel da Company Factory: headline com as ordens que pedem decisão humana, pulso da companhia e organograma com os treze departamentos agrupados em Receita, Entrega e Meio." />
</p>

## O que é

A Software Factory resolve o **como** uma ordem vira software. A Company Factory resolve a **empresa em volta**: quem pede, quem aprova, quem entrega, quem audita, o que é porteira humana e o que fica registrado no livro.

- **Organograma baseado em ERP clássico.** Treze departamentos, cada um mapeado ao módulo de ERP correspondente (CRM, FI/CO, MM, HCM, PLM, QM, GRC, IT/Basis…), com 51 agentes especializados e um estatuto em Markdown por departamento.
- **Ordem de serviço como unidade de trabalho.** Toda entrega tem código (`OS-0001`…), dono, critério de aceite, prioridade, porteira e um livro de registro com cada despacho.
- **Porteiras humanas explícitas.** Dinheiro, contrato, pessoas, acesso sensível, produção e comunicação externa só concluem com **nome humano e justificativa** registrados.
- **Sem prova, sem entrega.** Nenhuma ordem vai para revisão sem evidência de execução e checks; nenhuma conclusão acontece sem aprovação nomeada.
- **Triagem explicável.** O Chefe de Gabinete da Diretoria pontua o pedido pelos sinais de `config/company/routing.yml`, escolhe o departamento dono e **mostra quais sinais pesaram**. Sem sinal suficiente, a ordem fica na Diretoria para triagem humana.
- **Encaminhamento com contrato.** Quando o trabalho muda de dono, o handoff registra entrada, saída esperada, aceite e prazo.
- **Comercial com máquina de vendas.** Seis estágios mensuráveis (Alimentar → Atrair → Ativar → Qualificar → Converter → Retroalimentar), duas faixas, sinal de compra, loops que fecham, livro de fatos e auditoria de valor — adaptados do [sales-machine-scaffold](https://github.com/devton/sales-machine-scaffold).

## Organograma

Os três macroprocessos são os mesmos de qualquer ERP: **Receita**, **Entrega** e **Meio (back office)**, com a **Diretoria** acima.

| Macro | Código | Departamento | Módulo de ERP | Autonomia | Agentes |
| --- | --- | --- | --- | --- | --- |
| Diretoria | `dir` | Diretoria | EPM · Planejamento e portfólio | A1 · Rascunho | 3 |
| Receita | `com` | Comercial | CRM · Vendas e máquina de vendas | A1 · Rascunho | 6 |
| Receita | `mkt` | Marketing | CRM Marketing · Demanda e marca | A1 · Rascunho | 4 |
| Receita | `atd` | Atendimento | CRM Service · Atendimento e Sucesso | A2 · Executa com aprovação | 4 |
| Entrega | `prd` | Produto | PLM · Ciclo de vida do produto | A1 · Rascunho | 4 |
| Entrega | `dev` | **Desenvolvimento (Software Factory)** | PSA · Produção e Projetos | A2 · Executa com aprovação | 5 |
| Entrega | `ops` | Operações | Service & Operations · Entrega e processos | A2 · Executa com aprovação | 3 |
| Entrega | `qld` | Qualidade | QM · Qualidade | A2 · Executa com aprovação | 3 |
| Meio | `fin` | Finanças | FI/CO · Financeiro, Contabilidade e Fiscal | A2 · Executa com aprovação | 5 |
| Meio | `sup` | Suprimentos | MM · Compras e contratos | A1 · Rascunho | 3 |
| Meio | `pes` | Pessoas | HCM · Recursos Humanos e Folha | A1 · Rascunho | 4 |
| Meio | `jur` | Jurídico & Compliance | GRC · Riscos, contratos e conformidade | A1 · Rascunho | 3 |
| Meio | `tec` | Tecnologia & Segurança | IT/Basis · Infraestrutura, dados e segurança | A2 · Executa com aprovação | 4 |

Cada departamento tem seu estatuto em [`config/company/departments/`](config/company/departments): missão, entradas, saídas, fronteiras, porteiras, handoffs, rotina e indicadores. Exemplos:

- **Desenvolvimento (Software Factory)** — [`dev.md`](config/company/departments/dev.md): as seis estações, o Q.A. cético (Fiscal de Obras) que nunca altera código de produção e o deploy que só acontece por gesto humano.
- **Finanças** — [`fin.md`](config/company/departments/fin.md): nenhum pagamento sai sem nota, contrato e aprovação conferidos; quem pede não aprova a própria despesa.
- **Qualidade** — [`qld.md`](config/company/departments/qld.md): auditoria independente por amostragem em qualquer departamento, com ação corretiva de causa raiz.
- **Jurídico & Compliance** — [`jur.md`](config/company/departments/jur.md): emite parecer e sugere redação; assinar é ato humano.
- **Comercial** — [`com.md`](config/company/departments/com.md): opera a máquina de vendas; o time entra no sinal de compra, não no formulário, e nenhuma afirmação externa existe sem fato rastreado.

Os agentes de cada departamento estão em [`config/company/departments.yml`](config/company/departments.yml), com missão, ferramentas declaradas, nível de autonomia e modelo sugerido. Quem lidera o departamento é o primeiro agente da lista.

## Como o trabalho anda

```
Pedido ──► Triagem (Diretoria) ──► Ordem de serviço (dono + critério de aceite + porteira)
                                        │
                    ┌───────────────────┼────────────────────┐
                    ▼                   ▼                    ▼
              Aberta ──► Em execução ──► Em revisão ──► Concluída
                 │            │               │
                 └──► Bloqueada ◄────────────┘        (cancelar a qualquer momento)
```

1. **Abrir** ([`/ordens/nova`](http://localhost:3000/ordens/nova)): título, pedido, critério de aceite, prioridade, prazo, porteira (opcional) e departamento dono (opcional). Sem dono escolhido, o Chefe de Gabinete faz a triagem.
2. **Iniciar execução**: a ordem ganha um agente responsável.
3. **Enviar para revisão**: exige **evidência** (o que foi executado, quais checks rodaram, com qual resultado).
4. **Aprovar e concluir**: exige **nome humano**. Com porteira aberta, exige também **justificativa**. Alternativamente, **devolver** com motivo volta a ordem para execução.

Cada transição vira uma linha no **livro de registro** (autor, tipo, mensagem, horário). A máquina de estados e as porteiras vivem em [`Company::WorkOrders::Transition`](app/services/company/work_orders/transition.rb); o protocolo completo está em [`docs/protocolo.md`](docs/protocolo.md).

### Porteiras humanas

| Porteira | Quando se aplica |
| --- | --- |
| `despesa` | Qualquer saída de caixa: pagamento, compra, verba de mídia. |
| `contrato` | Assinatura ou renovação de contrato com cliente ou fornecedor. |
| `comunicacao_externa` | Publicação, comunicado a cliente, resposta a titular ou órgão. |
| `promessa` | Qualquer afirmação comercial externa sem fato rastreado no livro de fatos. |
| `acesso` | Concessão de acesso a sistema, ambiente ou dado sensível. |
| `pessoas` | Admissão, demissão, folha ou movimento salarial. |
| `producao` | Mudança em ambiente de produção. |

### Níveis de autonomia

| Nível | Nome | O que o agente faz |
| --- | --- | --- |
| A0 | Consultivo | Analisa e aconselha; não produz entrega final. |
| A1 | Rascunho | Produz rascunhos e propostas para revisão humana. |
| A2 | Executa com aprovação | Executa a esteira, mas para em toda porteira humana. |
| A3 | Autônomo auditado | Executa de ponta a ponta dentro do escopo; decisões ficam no livro. |

Nenhum departamento ou agente opera em A3 neste primeiro recorte.

## Setor Comercial: a máquina de vendas

O Comercial foi desenhado a partir do método do [sales-machine-scaffold](https://github.com/devton/sales-machine-scaffold) (devton), reescrito para o protocolo da empresa. A fonte executável é [`config/company/sales-machine.yml`](config/company/sales-machine.yml), renderizada em `/departamentos/com/maquina-de-vendas`.

- **Seis estágios como eventos mensuráveis:** Alimentar, Atrair, Ativar, Qualificar, Converter e Retroalimentar — cada um com entrada, saída, métrica e entrega de valor.
- **Duas faixas internas:** *Diagnóstico (sem o time)* e *Assistida (com o time)*, cada uma com seu **sinal de compra**. A página do cliente nunca mostra faixa.
- **Loops que fecham:** Casos, Indicações e Propostas — quatro passos, dono e métrica em cada um.
- **Livro de fatos + auditoria de valor:** toda afirmação externa aponta para uma fonte; o que não foi confirmado fica `[a confirmar]` e **não é publicado**. A promessa central da oferta está `[a confirmar]`, então a **porteira `promessa`** bloqueia landing, artigo e campanha até a Diretoria confirmar — o botão na página abre a ordem de confirmação já preenchida.
- **Seis agentes no Comercial:** Estrategista de Posicionamento, Pré-vendas (SDR), Executivo(a) de Contas, Arquiteto(a) de Propostas, Operador(a) da Máquina de Vendas e Auditor(a) de Valor.
- **Dois fatos a confirmar (F-03 e F-04)** aparecem no livro sem fonte e derrubam a auditoria se alguém tentar usá-los em texto externo.
- **Proveniência e adaptações:** o scaffold não declara licença, então ficou o método e não o texto. Detalhes em [`docs/maquina-de-vendas.md`](docs/maquina-de-vendas.md).

<p align="center">
  <img src="docs/screenshots/maquina-de-vendas.png" width="880" alt="Página da máquina de vendas do Comercial: porteira de promessa comercial em vermelho e a linha de seis estágios com entrada, saída, métrica e entrega de valor." />
</p>

## Telas

| Tela | O que responde |
| --- | --- |
| **Painel** (`/`) | O que pede decisão humana agora; pulso da companhia; organograma com ordens abertas por departamento; fila de protocolo; últimos despachos. |
| **Departamentos** (`/departamentos`, `/departamentos/:code`) | Estatuto, agentes, autonomia, indicadores, ordens e encaminhamentos de cada setor. No Comercial, o convite para abrir a máquina de vendas. |
| **Máquina de vendas** (`/departamentos/com/maquina-de-vendas`) | Estágios, faixas, loops, personas, o que nunca dizemos, livro de fatos e a porteira de promessa comercial. |
| **Ordens** (`/ordens`, `/ordens/:code`) | Fila com filtros por status e departamento; ficha da ordem, prova, livro de registro e despacho (iniciar, provar, aprovar, devolver, bloquear, cancelar). |
| **Políticas** (`/politicas`) | O protocolo da companhia renderizado de `docs/protocolo.md`. |

<p align="center">
  <img src="docs/screenshots/ordem.png" width="620" alt="Página da ordem OS-0003: prova registrada, livro de registro e formulário de aprovação com porteira de despesa." />
  &nbsp;
  <img src="docs/screenshots/painel-mobile.png" width="180" alt="Painel no celular: headline, pulso e organograma empilhados." />
</p>

## Começando

Pré-requisitos: Ruby 4.1, PostgreSQL rodando localmente e as gems do projeto (`bundle install`).

```bash
bin/setup          # instala dependências, prepara o banco e sobe o servidor
# ou, passo a passo:
bin/rails db:prepare db:seed
bin/dev
```

Acesse <http://localhost:3000>. O seed carrega os 13 departamentos, 51 agentes e 15 ordens de exemplo cobrindo todos os estados (abertas, em execução, em revisão com porteira, bloqueadas, concluída com aprovação, a confirmação da promessa comercial e a auditoria de valor da página de preços) e encaminhamentos entre Atendimento → Desenvolvimento e Comercial → Jurídico.

Para recarregar tudo do zero: `bin/rails db:reset`.

## Arquitetura

```
app/
  models/                 Organization, Department, Agent, WorkOrder, Handoff, Event
  services/company/
    markdown.rb           Markdown seguro (Redcarpet, sem HTML cru)
    triage.rb             Triagem determinística e explicável por sinais
    sales_machine.rb      Máquina de vendas do Comercial (estágios, faixas, loops, fatos)
    seeder.rb             Carrega organograma, estatutos e o dia de exemplo
    work_orders/
      transition.rb       Máquina de estados + porteiras + livro de registro
  controllers/            dashboard, departments, sales_machines, work_orders, pages
  views/                  ERB server-rendered (sem build de JS)
config/company/
  departments.yml         Organograma: 13 departamentos e 51 agentes
  departments/*.md        Estatuto de cada departamento
  routing.yml             Sinais e pesos da triagem
  sales-machine.yml       Máquina de vendas do Comercial (livro de fatos incluído)
docs/
  protocolo.md            Contrato de trabalho (também em /politicas)
  maquina-de-vendas.md    Método adaptado do sales-machine-scaffold
  roadmap.md              Próximos passos
```

Decisões que valem saber:

- **Conteúdo é configuração.** Departamento, agente, estatuto e regra de triagem vivem em `config/company/`; o seed é idempotente e atualiza o banco sem duplicar.
- **O model `Organization` evita colisão** com o namespace de serviços `Company::*` (o "Company" de Company Factory).
- **Banco é PostgreSQL** com `jsonb` para KPIs e ferramentas; sem filas, cache ou JS de aplicação neste recorte.
- **Interface em português do Brasil**, com `rails-i18n`, fuso `America/Sao_Paulo` e `IBM Plex Sans`/`IBM Plex Mono`.

## Testes e qualidade

```bash
bin/rails test     # 43 testes: modelos, triagem, transições, máquina de vendas, fluxo HTTP e telas
bin/rubocop
bin/brakeman
bin/ci             # roda estilo, auditorias de gems/importmap e testes
```

O CI no GitHub Actions roda `brakeman`, `bundler-audit`, `importmap audit`, `rubocop` e a suíte de testes contra PostgreSQL.

## Limites e não-objetivos

- **Agentes são fichas de papel.** Papel, estatuto, ferramentas declaradas e autonomia existem; execução por modelo de linguagem e ferramentas conectadas ainda não. A triagem é determinística por palavras-chave.
- **Aprovação é um nome digitado.** Não há login, papéis nem RBAC; quem digita o nome é tratado como a pessoa.
- **Indicadores dos estatutos são manuais.** Não há medição automática de KPIs nem SLA de encaminhamentos.
- **Sem isolamento de execução.** Não há sandbox, containers ou execução de comandos.
- **Um recorte só.** Não há multiempresa, nem banco por departamento; a empresa é uma só e cada ordem tem um dono.

## Roadmap

O plano de evolução está em [`docs/roadmap.md`](docs/roadmap.md): motor de execução para os agentes, integração da esteira de seis estações do Fábrica Lab no Desenvolvimento, proposta comercial gerada a partir do livro de fatos e do registro de lacunas, ferramentas por departamento, medição de KPIs, identidade e portarias reais, e auditoria automática da Qualidade.

## Licença

MIT — veja [LICENSE](LICENSE).
