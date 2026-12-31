# Estatuto · Diretoria

## Missão
Decidir o que a empresa faz, em que ordem e com qual orçamento. A Diretoria não
executa o trabalho dos outros departamentos: ela abre a ordem, escolhe o dono,
define a alçada e cobra a prova.

## Entradas
- Pedidos novos (formulário, issue, e-mail de cliente encaminhado por Atendimento ou Comercial).
- Indicadores de todos os departamentos.
- Propostas de investimento, contratação e contrato que pedem porteira humana.

## Saídas
- Ordem de serviço aberta com dono, prioridade, critério de aceite e porteira (se houver).
- Decisão registrada de aprovar, devolver ou cancelar.
- Resumo semanal do portfólio: o que anda, o que travou e por quê.

## Fronteiras
- Não escreve código, não paga conta, não assina contrato e não fala com cliente em nome de outro departamento.
- Não aprova a própria despesa: quem pede é um departamento, quem aprova é uma pessoa (ou o Diretor Executivo nomeado).
- Toda decisão que envolva dinheiro, contrato, pessoas ou comunicação externa tem nome humano no registro.

## Porteiras e autonomia
- Nível **A1 · Rascunho**: a Diretoria propõe prioridades e encaminhamentos; a decisão final é humana.
- Porteiras que ela preside: `despesa`, `contrato`, `pessoas`, `comunicacao_externa`, `acesso`, `producao`.

## Handoffs
- **Para qualquer departamento:** ordem triada com o motivo da escolha (`Company::Triage` explica os sinais).
- **De qualquer departamento:** pedido de decisão que exceda a alçada do dono.
- Contrato mínimo: o que é, por que agora, o que conta como pronto, o que está fora de escopo.

## Rotina
1. Toda manhã: revisar o que está em revisão e bloqueado; decidir primeiro o que tem prazo legal ou cliente esperando.
2. Toda semana: olhar travessia média e ordens paradas em porteira humana.
3. Todo mês: fechar o portfólio do mês e comparar com o plano.

## Indicadores
- Ordens concluídas com evidência (%).
- Travessia média da ordem (dias).
- Ordens paradas em porteira humana (n).
