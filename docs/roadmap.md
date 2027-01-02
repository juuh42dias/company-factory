# Roadmap

O primeiro recorte entrega a **empresa como estrutura**: organograma de ERP, estatutos, agentes, protocolo de ordens de serviço, porteiras humanas, triagem explicável e livro de registro. O que vem depois é dar **motor** a essa estrutura sem abrir mão do protocolo.

## Fase 0 — Organograma e protocolo (este repositório)

- [x] 13 departamentos mapeados a módulos de ERP, 51 agentes, 13 estatutos em Markdown.
- [x] Máquina de vendas do Comercial adaptada do sales-machine-scaffold: 6 estágios, 2 faixas, 3 loops, livro de fatos, auditoria de valor e porteira `promessa`.
- [x] Ordem de serviço com estados, critério de aceite, prioridade, prazo e porteira.
- [x] Transições guardadas por `Company::WorkOrders::Transition`: prova obrigatória, aprovação nomeada, justificativa em porteira aberta.
- [x] Livro de registro por ordem e feed de últimos despachos no painel.
- [x] Triagem determinística e explicável por sinais (`config/company/routing.yml`).
- [x] Painel com organograma, pulso, fila de protocolo e despachos.
- [x] Encaminhamentos (handoffs) com contrato mínimo.
- [x] 43 testes, RuboCop, Brakeman e CI.

## Fase 1 — Motor de execução dos agentes

O agente deixa de ser ficha de papel e passa a executar dentro do próprio departamento.

- [ ] Contrato `Company::AgentRuntime`: recebe ordem + estatuto + autonomia e devolve resultado + evidência, ou pede porteira.
- [ ] Adaptador inicial para modelo de linguagem, com prompt montado a partir do estatuto e do livro da ordem.
- [ ] Registro de execução por ordem (passos, ferramentas, custo), no mesmo livro de registro.
- [ ] Limite de escopo: agente só transiciona a própria ordem até `em_revisao`; aprovação continua humana.
- [ ] Execução em segundo plano com estado explícito (ocioso, executando, aguardando porteira, falhou).

Critério de saída: uma ordem de um departamento simples (ex.: Marketing) sai de `aberta` até `em_revisao` com evidência, sem intervenção manual, e para na porteira quando houver.

## Fase 2 — Desenvolvimento como Software Factory

Portar a esteira de seis estações do [Fábrica Lab](https://github.com/juuh42dias/software-factory-lab) para dentro do departamento `dev`.

- [ ] Estações do Desenvolvimento (A fazer → Fazendo → Testando → Revisão → Deploy → Concluído) como subestados da ordem.
- [ ] Agentes `dev-tech-lead`, `dev-arquiteto`, `dev-engenheiro`, `dev-qa` e `dev-plataforma` executando papéis reais (sessão OpenCode supervisionada, como no Fábrica Lab).
- [ ] Check obrigatório por ordem de Desenvolvimento antes de `em_revisao` (prova = execução + checks).
- [ ] Deploy como porteira `producao`, por clique humano.
- [ ] Handoff automático de Atendimento N2 (bug reproduzido) e de Produto (critério de aceite) para o Desenvolvimento.

## Fase 3 — Ferramentas por departamento

Cada departamento ganha as ferramentas que o estatuto já declara.

- [ ] Comercial: confirmar a promessa central com a Diretoria e gerar proposta a partir do livro de fatos, do registro de lacunas e das opções A/B/C; operador rodando o spec da máquina em rotina diária.
- [ ] Finanças: contas a pagar/receber em sandbox, conciliação e faturamento — pagamento sempre em porteira `despesa`.
- [ ] Suprimentos: mapa de cotações com comparação e recomendação; contrato em porteira `contrato`.
- [ ] Pessoas: vaga, triagem e folha (porteira `pessoas`).
- [ ] Atendimento: tickets e base de conhecimento; bug vira ordem no Desenvolvimento com passos e log.
- [ ] Tecnologia: acessos e mudanças com porteira `acesso` / `producao`.
- [ ] Qualidade: amostragem de ordens concluídas e relatório de auditoria.

## Fase 4 — Medição e gestão

- [ ] Indicadores dos estatutos calculados a partir do livro (travessia média, ordens com prova, retrabalho, SLA de handoff).
- [ ] Painel da Diretoria com desvios e ordens paradas em porteira por responsável.
- [ ] Revisão semanal gerada pelo Analista de Portfólio.
- [ ] Orçamento por departamento e alçadas de desconto/despesa configuráveis.

## Fase 5 — Identidade e portarias reais

- [ ] Autenticação e papéis (pessoa aprovadora, dono de departamento, auditor).
- [ ] Porteira só aceita aprovação de quem tem alçada (valor, tipo, departamento).
- [ ] Segregação de funções: quem pede não aprova; quem executa não aprova a própria entrega.
- [ ] Trilha de auditoria imutável (append-only) e exportável.

## Fase 6 — Qualidade automática e multiempresa

- [ ] Auditoria por amostragem disparada pelo calendário da Qualidade, com não conformidade e ação corretiva.
- [ ] Templates de empresa por indústria (software, serviços, e-commerce) a partir do mesmo organograma.
- [ ] Multiempresa com isolamento de dados por organização.

## Não-objetivos

- Virar ERP de verdade (contabilidade, fiscal, folha reais).
- Agentes em A3 fora de escopos sem porteira.
- Autonomia sobre dinheiro, contratos, pessoas ou comunicação externa.
- Substituir o julgamento humano nas porteiras.
