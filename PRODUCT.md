# PRODUCT.md — Company Factory

> **Aviso:** projeto experimental para estudo. Os agentes ainda não executam trabalho; a empresa é um organograma vivo com protocolo.

## O que é

Company Factory é uma **empresa de agentes de IA organizada por departamentos clássicos de ERP**. Ela existe para responder uma pergunta que a software factory sozinha não responde: quando uma empresa inteira é operada por agentes, quem faz o quê, com qual autonomia, mediante qual aprovação e com qual prova?

O setor de **Desenvolvimento** é a **Software Factory** (a esteira de seis estações do Fábrica Lab). O **Comercial** opera uma **máquina de vendas** adaptada do [sales-machine-scaffold](https://github.com/devton/sales-machine-scaffold): seis estágios mensuráveis, duas faixas, sinal de compra, loops que fecham, livro de fatos e auditoria de valor. Os outros onze departamentos — Marketing, Atendimento, Produto, Operações, Qualidade, Finanças, Suprimentos, Pessoas, Jurídico & Compliance, Tecnologia & Segurança e a Diretoria — cobrem o ciclo que um ERP clássico atende: receita, entrega, meio e governança.

## Para quem

- Quem está desenhando **empresas de agentes** e precisa de um organograma, estatutos e um protocolo de trabalho que possa ser inspecionado.
- Times pequenos que querem estudar como delegar trabalho a agentes **sem abrir mão de porteiras humanas** em dinheiro, contrato, pessoas, acesso, produção e comunicação externa.

## Trabalhos a realizar (jobs)

1. Ver, em uma tela só, **o que pede decisão humana** e como está o pulso da companhia.
2. Enxergar a **estrutura da empresa**: departamentos, módulo de ERP correspondente, autonomia, agentes e ordens abertas por setor.
3. **Ler o estatuto** de cada departamento: missão, entradas, saídas, fronteiras, porteiras, handoffs, rotina e indicadores.
4. **Abrir uma ordem de serviço** e ter o dono definido — por escolha explícita ou por triagem que explica os sinais.
5. **Acompanhar a ordem** do início ao fim: evidência, revisão, aprovação nomeada, devolução, bloqueio, cancelamento — tudo no livro de registro.
6. **Encaminhar trabalho entre departamentos** com contrato mínimo (entrada, saída esperada, aceite, prazo).
7. **Impedir atalhos**: sem evidência não vai para revisão; sem nome humano não conclui; porteira aberta exige justificativa.
8. **Operar a máquina de vendas** do Comercial: estágios mensuráveis, sinal de compra por faixa, loops e auditoria de valor — sem publicar afirmação sem fato rastreado.
9. Evoluir para agentes que **executam de verdade**, departamento por departamento, sem perder o protocolo.

## Princípios

- **A empresa é o produto.** O organograma, os estatutos e o protocolo importam tanto quanto o modelo que roda cada agente.
- **Porteira humana não é burocracia, é contrato.** Dinheiro, contrato, pessoas, acesso, produção e comunicação externa têm nome humano e justificativa no registro.
- **Sem prova, sem entrega.** Concluir exige evidência; a prova fica guardada com a ordem.
- **Estado explícito.** "Bloqueada", "em revisão" e "devolvida" são estados de primeira classe, não erros escondidos.
- **Explicar o encaminhamento.** A triagem mostra os sinais que pesaram e a Diretoria registra quando muda o dono.
- **Só dizer o que é verdade.** No Comercial, toda afirmação externa aponta para um fato do livro; o que não foi confirmado fica `[a confirmar]` e para na porteira de promessa comercial.
- **Configuração antes de código.** Departamento, agente, estatuto e sinal de triagem vivem em arquivos versionados.
- **Estudo, não produção.** Sem autenticação, sem sandbox, sem execução real neste recorte.

## Não-objetivos (por enquanto)

- Execução de trabalho por modelo de linguagem ou ferramentas conectadas (o desenho prevê o ponto de troca; ainda não existe).
- Autenticação, multiusuário e autorização por papéis.
- Contabilidade real, emissão de nota fiscal ou integração com ERP de verdade.
- Sandbox de containers, isolamento forte ou execução distribuída.
- Medição automática dos indicadores dos estatutos.

## Sinais de sucesso do estudo

- Qualquer pessoa entende o organograma e o papel de cada departamento só pela interface e pelos estatutos.
- Uma ordem nova é triada com dono e explicação em menos de um minuto, e a explicação faz sentido.
- Uma ordem com porteira aberta **não conclui** sem nome humano e justificativa — nem pela interface, nem pelo serviço.
- O livro de registro conta a história completa de qualquer ordem: por que avançou, por que parou e quem decidiu.
- Trocar a triagem por um modelo de linguagem exige mudar só um serviço, mantendo o contrato de saída.
