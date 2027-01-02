# Protocolo da companhia

Este é o contrato de trabalho que vale para todos os departamentos da Company
Factory. Ele existe para que uma ordem de serviço possa atravessar a empresa
inteira sem depender da memória de ninguém.

## 1. A ordem de serviço é a unidade de trabalho

Toda entrega começa como uma **ordem de serviço** com código (`OS-0001`,
`OS-0002`…), dono, critério de aceite e — quando for o caso — uma porteira
humana. Nada anda "por fora": conversa que gera compromisso vira ordem.

Cada ordem tem:

- **Pedido**: o problema em texto livre, com o que já se sabe.
- **Critério de aceite**: o que precisa ser verdade para concluir.
- **Dono**: um departamento e um agente responsável.
- **Porteira**: uma decisão humana obrigatória, ou nenhuma.
- **Prova**: execução registrada e checks, quando houver.
- **Livro de registro**: cada despacho vira uma linha com autor, hora e motivo.

## 2. Estados e transições

| De | Para | Ação | Exige |
| --- | --- | --- | --- |
| Aberta | Em execução | Iniciar | Agente responsável |
| Em execução | Em revisão | Enviar para revisão | **Evidência** (prova) |
| Em revisão | Concluída | Aprovar | **Nome humano**; justificativa se houver porteira |
| Em revisão | Em execução | Devolver | Motivo registrado |
| Aberta, Em execução, Em revisão | Bloqueada | Bloquear | O que está bloqueando |
| Bloqueada | Em execução | Desbloquear | — |
| Qualquer não encerrada | Cancelada | Cancelar | Motivo registrado |

Não existe atalho: uma ordem não vai de **Aberta** para **Concluída** e não há
"concluir sem prova". O serviço `Company::WorkOrders::Transition` é a única
porta de entrada para essas mudanças e grava um evento a cada transição.

## 3. Porteiras humanas

Algumas decisões não são delegáveis a um agente. Quando a ordem envolve uma
delas, ela nasce com uma **porteira** e só conclui com nome humano e
justificativa no registro:

| Porteira | Quando se aplica |
| --- | --- |
| `despesa` | Qualquer saída de caixa: pagamento, compra, verba de mídia. |
| `contrato` | Assinatura ou renovação de contrato com cliente ou fornecedor. |
| `comunicacao_externa` | Publicação, comunicado a cliente, resposta a titular ou órgão. |
| `promessa` | Qualquer afirmação comercial externa (landing, campanha, proposta) sem fato rastreado no livro de fatos. |
| `acesso` | Concessão de acesso a sistema, ambiente ou dado sensível. |
| `pessoas` | Admissão, demissão, folha ou movimento salarial. |
| `producao` | Mudança em ambiente de produção. |

Regra de ouro: **quem pede não aprova a própria despesa**, e nenhum agente
aprova a própria entrega. A aprovação é sempre um ato nomeado.

## 4. Níveis de autonomia

| Nível | Nome | O que o agente faz |
| --- | --- | --- |
| A0 | Consultivo | Analisa e aconselha; não produz entrega final. |
| A1 | Rascunho | Produz rascunhos e propostas para revisão humana. |
| A2 | Executa com aprovação | Executa a esteira, mas para em toda porteira humana. |
| A3 | Autônomo auditado | Executa de ponta a ponta dentro do próprio escopo; decisions ficam no livro. |

Neste primeiro recorte, **nenhum departamento ou agente opera em A3**.
Financeiro, Suprimentos e Jurídico nascem em A1; Desenvolvimento, Atendimento,
Operações, Qualidade e Tecnologia nascem em A2.

## 5. Encaminhamento entre departamentos (handoff)

Quando o trabalho não pertence mais ao departamento dono, ele **encaminha**
com um contrato mínimo:

1. **Entrada**: o que o departamento que recebe precisa (documento, dado, acesso, bug reproduzido).
2. **Saída esperada**: o artefato que volta.
3. **Aceite**: como saber que está bom.
4. **Prazo**: quando precisa estar pronto.

O departamento que recebe aceita, recusa com motivo ou conclui o
encaminhamento. Exemplo real: Atendimento N2 reproduz um bug e encaminha ao
Desenvolvimento com passos, log e impacto; Desenvolvimento só aceita com
reprodução.

## 6. Triagem na Diretoria

O Chefe de Gabinete lê título e pedido, pontua cada departamento pelos sinais
de `config/company/routing.yml` e encaminha ao dono. A triagem é
**determinística e explicável**: o livro registra quais sinais pesaram
(`folha (+3)`, `lgpd (+3)`). Sem sinal suficiente, a ordem fica com a Diretoria
para triagem humana.

Trocar a triagem por um modelo de linguagem é um ponto de extensão previsto:
o contrato de saída é `departamento`, `pontuação`, `sinais` e `explicação`.

## 7. Sem prova, sem entrega

- Em **Desenvolvimento**, prova é execução concluída com resultado e checks
  passando; o Q.A. cético (Fiscal de Obras) testa e devolve o que não tem prova.
- Nos outros departamentos, prova é o artefato rastreável: parecer com risco,
  mapa de cotações, folha conferida, resposta revisada, nota emitida.
- O que não tem prova fica registrado como pendência — não como concluído.

## 8. Livro de registro

Todo departamento escreve no mesmo livro. Cada despacho guarda autor, tipo
(abertura, triagem, início, evidência, aprovação, devolução, bloqueio,
desbloqueio, cancelamento, encaminhamento), mensagem e horário. É a fonte de
verdade para auditar a Qualidade e para explicar por que uma ordem avançou ou
parou.

## 9. Limites deste primeiro recorte

- Os agentes são **fichas de papel**: papel, estatuto, ferramentas declaradas e
  autonomia. Ainda não há execução por modelo de linguagem nem ferramentas
  conectadas.
- A aprovação humana é um nome digitado no painel, não autenticação.
- Os indicadores dos estatutos ainda não têm medição automática.
- Não há banco de dados por departamento: a empresa é uma só, com donos
  diferentes para cada ordem.
