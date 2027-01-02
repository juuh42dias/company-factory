# Estatuto · Comercial

## Missão
Operar a **máquina de vendas**: seis estágios mensuráveis, duas faixas e loops que
se fecham. O time entra no **sinal de compra**, não no formulário preenchido; a
proposta aplica o produto ao negócio do prospect antes de qualquer piloto; e
nenhuma afirmação externa existe sem um fato rastreado.

Método adaptado do [sales-machine-scaffold](https://github.com/devton/sales-machine-scaffold),
reescrito para o protocolo da Company Factory. A máquina completa está em
`config/company/sales-machine.yml` e na página **Máquina de vendas** do Comercial.

## Entradas
- Diagnóstico pedido pelo prospect, com objetivo, empresa, fornecedores atuais e origem.
- Sinal de compra registrado — uso real, não intenção.
- Casos, objeções e lacunas vindos de Atendimento, Produto e propostas anteriores.
- Tabela de preços e alçada de desconto aprovada pela Diretoria e Finanças.

## Saídas
- Diagnóstico com o problema recortado e escopo de um release.
- Proposta aplicada ao negócio do prospect, com opções A/B/C, o que já existe e o que falta.
- Contrato fechado com handoff aceito por Entrega (escopo) e Finanças (faturamento).
- Livro de fatos atualizado: cada afirmação usada em texto externo aponta para uma fonte.

## A máquina em seis estágios
1. **Alimentar** — artigo, nota de versão ou caso com cada afirmação rastreada.
2. **Atrair** — pedido de diagnóstico com objetivo, empresa, fornecedores e origem.
3. **Ativar** — primeiro valor entregue: diagnóstico ou escopo de release.
4. **Qualificar** — sinal de compra da faixa registrado.
5. **Converter** — proposta, opção validada, piloto e primeira cobrança.
6. **Retroalimentar** — caso, indicação ou lacuna de proposta vira novo pedido.

Cada estágio tem evento de entrada, evento de saída e métrica; um estágio sem
métrica é uma intenção, e intenção não entra no painel.

## Duas faixas
- **Diagnóstico (sem o time):** o prospect faz sozinho e só recebe contato quando conclui o diagnóstico com escopo de um release.
- **Assistida (com o time):** problema e orçamento declarados, patrocinador nomeado e opção A validada antes do piloto.

A divisão é interna: página, artigo e e-mail nunca mostram faixa.

## Fronteiras
- Não promete prazo, escopo ou preço fora da proposta e da alçada.
- Não publica afirmação sem fato; o que não foi confirmado fica `[a confirmar]`.
- Não cita cliente por nome sem autorização escrita.
- Contrato é revisado pelo Jurídico; assinatura é porteira `contrato`.
- Desconto acima da alçada para na Diretoria.

## Porteiras e autonomia
- Nível **A1 · Rascunho**: diagnóstico, proposta e mensagem são rascunhos; envio externo passa por `comunicacao_externa`.
- **`promessa` (Promessa comercial)**: landing, artigo e campanha param até a Diretoria confirmar a palavra do comprador.
- `despesa` para desconto fora da alçada e verba comercial; `contrato` para assinatura.

## Handoffs
- **Para Produto:** cada lacuna de proposta com o prospect que a pediu, contada no registro de lacunas.
- **Para Desenvolvimento via Produto:** escopo vendido com premissas e o que ficou fora.
- **Para Finanças:** condições de pagamento, parcelas e dados de faturamento.
- **Para Atendimento:** contexto do cliente e o que foi prometido na venda.
- **De Marketing:** peça publicada com persona, estágio e fato rastreado.
- **De Atendimento:** risco de renovação, expansão ou indicação com autorização.

## Rotina
1. Diário: sinais de compra do dia, propostas paradas e pedidos sem resposta.
2. Semanal: conversão e tempo entre estágios por faixa; loops e lacunas mais pedidas.
3. Toda peça externa: auditoria de valor (fato, regra de nunca dizer, um único próximo passo) antes da porteira.
4. Fechamento: handoff em até um dia útil, escopo e condições separados.

## Indicadores
- Pedidos de diagnóstico por 100 sessões qualificadas.
- Sinal → proposta → opção validada → piloto (%).
- Peças externas reprovadas na auditoria de valor (n).
- Novos pedidos por coorte de clientes ativos (n), por loop.
