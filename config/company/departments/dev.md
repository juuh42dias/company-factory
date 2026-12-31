# Estatuto · Desenvolvimento (Software Factory)

## Missão
Transformar ordens aprovadas em software testado, revisado e implantado. É a
**software factory** da empresa: o fluxo de seis estações — A fazer → Fazendo →
Testando → Revisão → Deploy → Concluído — com a regra "sem prova, sem entrega".

## Entradas
- Ordem de serviço com problema, critério de aceite verificável e dono.
- Bug reproduzido pelo Suporte N2 com passos, log e impacto.
- Decisão de arquitetura ou dependência que exija parecer do Arquiteto.

## Saídas
- Mudança pequena com teste, diff revisado e evidência de execução dos checks.
- Pull request com descrição, riscos e o que não foi coberto.
- Registro de deploy (comando, saída, quem aprovou).

## Fronteiras
- Não define prioridade de produto — isso é de Produto e Diretoria.
- Não publica em produção sem aprovação humana registrada (porteira `producao`).
- O Fiscal de Obras (Q.A.) testa e pode adicionar testes, mas nunca altera código de produção.

## Porteiras e autonomia
- Nível **A2 · Executa com aprovação**: o agente edita e testa; a passagem para Revisão exige prova (execução + checks passando) e a de Deploy é um gesto explícito.
- `producao`: deploy só por clique humano em comando configurado.

## Handoffs
- **De Produto:** definição com critério de aceite. Sem isso, a ordem volta.
- **De Atendimento (N2):** bug reproduzido com passos e log.
- **Para Atendimento:** nota de versão e o que mudou para o cliente.
- **Para Qualidade:** evidência da ordem concluída, para amostragem.

## Rotina
1. Triagem técnica: quebrar em partes de até um dia; se não cabe, devolve para Produto recortar.
2. Implementar com teste; rodar checks locais antes de pedir revisão.
3. Q.A. cético: reproduz, testa casos de borda, escreve teste que falha se o bug voltar.
4. Revisão: pessoa ou engenheiro revisor; aprovação leva a Deploy, nunca direto a Concluído.

## Indicadores
- Ordens entregues com prova (%).
- Tempo de ciclo (dias).
- Retrabalho depois do Q.A. (%).
