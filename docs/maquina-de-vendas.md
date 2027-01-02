# Máquina de vendas do Comercial

O setor Comercial da Company Factory não opera por funil genérico nem por
"lead preencheu formulário". Ele opera uma **máquina de vendas** adaptada do
[sales-machine-scaffold](https://github.com/devton/sales-machine-scaffold) para
o protocolo da empresa.

> **Proveniência.** O scaffold é uma skill de agente (arquivos de método e
> prompts) sem licença declarada. Daqui saiu o **método**, não o texto: estágios,
> faixas, sinal de compra, loops, livro de fatos e auditoria de valor foram
> reescritos para a realidade de uma fábrica de software e para as porteiras
> desta empresa. A fonte executável é [`config/company/sales-machine.yml`](../config/company/sales-machine.yml);
> a página `/departamentos/com/maquina-de-vendas` renderiza essa mesma fonte.

## O que foi adotado

| Ideia do scaffold | Como ficou aqui |
| --- | --- |
| Seis estágios como eventos mensuráveis | **Alimentar → Atrair → Ativar → Qualificar → Converter → Retroalimentar**, cada um com evento de entrada, evento de saída, métrica e entrega de valor. Estágio sem métrica não entra no painel. |
| Duas faixas, divisão interna | **Diagnóstico (sem o time)** e **Assistida (com o time)**. A página do cliente nunca mostra faixa. |
| Sinal de compra | O time entra quando o sinal da faixa é registrado, não quando o formulário é preenchido. |
| Loops que fecham | **Casos**, **Indicações** e **Propostas**: cada um com quatro passos, dono e métrica. |
| Livro de fatos | Toda afirmação externa aponta para uma fonte; o que não foi confirmado fica `[a confirmar]`. |
| Auditoria de valor | Antes de publicar, a peça passa por fato rastreado, regras de nunca dizer e um único próximo passo. |
| Proposta antes de construir | A proposta aplica o produto ao negócio do prospect, com opções A/B/C, o que já existe e as lacunas que viram pedido para Produto. |
| Operador da máquina | O agente `com-machine` roda o spec: sinais do dia, conversão, tempo entre estágios, loops e lacunas — e para em publicação, preço e contrato. |

## O que foi adaptado

- **O produto é uma oferta em aberto.** A empresa vende desenvolvimento de software sob medida. A palavra do comprador para o que ele paga está marcada `[a confirmar]` e `confirmed_by_owner: false`: por isso a **porteira de promessa comercial** (`promessa`) bloqueia landing, artigo e campanha até a Diretoria confirmar. Isso é intencional — o scaffold diz para não inventar a promessa, e aqui isso virou uma porteira do protocolo.
- **Loops de serviço, não de produto.** Em vez de integrações/convites/conteúdo de um SaaS, os loops são casos, indicações e propostas — os três jeitos de um cliente de fábrica de software trazer o próximo.
- **Dois fatos ainda sem fonte (F-03 e F-04).** Aparecem no livro como "a confirmar" e derrubam a auditoria de valor se alguém tentar usá-los em texto externo.

## O que não foi importado (por enquanto)

- O spec em HCL que descreve a máquina para um agente executar (`system-spec`) — aqui o spec é YAML e o operador é um agente declarado no organograma; a execução real é Fase 1 do roadmap.
- Relatório HTML autocontido, `narrative` (história do produto) e geração de artigos/páginas — são saídas do scaffold, não do protocolo da empresa.
- Fluxos de "landing", "manual" e "proposal" como comandos: viraram responsabilidades dos agentes `com-posicionamento`, `com-valor`, `com-propostas` e `mkt-conteudo`.

## Onde aparece na empresa

- **Comercial** (`/departamentos/com`): estatuto reescrito em torno da máquina, seis agentes (`com-posicionamento`, `com-sdr`, `com-executivo`, `com-propostas`, `com-machine`, `com-valor`) e o convite para abrir a máquina.
- **Máquina de vendas** (`/departamentos/com/maquina-de-vendas`): linha de estágios, faixas, loops, personas, regras de nunca dizer, livro de fatos e como o agente opera.
- **Porteira `promessa`** (`WorkOrder::GATES`): qualquer ordem que dependa de afirmação comercial sem fato rastreado só conclui com nome humano e justificativa.
- **Ordens de exemplo:** OS-0014 (confirmar a palavra do comprador, porteira `promessa`) e OS-0015 (auditar a página de preços contra o livro de fatos, porteira `comunicacao_externa`).
