module Company
  # Carrega o organograma (config/company/departments.yml + estatutos em markdown)
  # e, na primeira execução, um dia realista de ordens de serviço. Idempotente:
  # rodar de novo atualiza estatutos e agentes sem duplicar nada.
  class Seeder
    DEPARTMENTS_PATH = Rails.root.join("config/company/departments.yml")
    CHARTERS_PATH = Rails.root.join("config/company/departments")

    def self.run!
      new.run!
    end

    def run!
      company = Organization.current
      load_org!
      load_sample_orders! if WorkOrder.none?
      company
    end

    private

    def load_org!
      YAML.load_file(DEPARTMENTS_PATH).each_with_index do |attrs, index|
        charter = CHARTERS_PATH.join("#{attrs.fetch('code')}.md").read
        department = Department.find_or_initialize_by(code: attrs.fetch("code"))
        department.assign_attributes(
          name: attrs.fetch("name"),
          purpose: attrs.fetch("purpose"),
          erp_module: attrs.fetch("erp_module"),
          macro_process: attrs.fetch("macro_process"),
          autonomy_level: attrs.fetch("autonomy_level"),
          kpis: attrs.fetch("kpis"),
          position: index,
          charter: charter
        )
        department.save!

        lead = nil
        attrs.fetch("agents").each_with_index do |agent_attrs, agent_index|
          agent = Agent.find_or_initialize_by(key: agent_attrs.fetch("key"))
          agent.assign_attributes(
            department: department,
            reports_to: agent_index.zero? ? nil : lead,
            name: agent_attrs.fetch("name"),
            mission: agent_attrs.fetch("mission"),
            tools: agent_attrs.fetch("tools"),
            autonomy_level: agent_attrs.fetch("autonomy_level"),
            model_tier: agent_attrs.fetch("model_tier"),
            position: agent_index
          )
          agent.save!
          lead ||= agent
        end
      end
    end

    def load_sample_orders!
      now = Time.current
      dev_team = Agent.where(department: Department.find_by!(code: "dev")).index_by(&:key)

      order!(
        code: "OS-0001",
        title: "Publicar página de preços do plano Pro",
        description: "Marketing preparou o rascunho da página de preços. Precisa de revisão de texto, link de checkout e publicação no site.",
        department: "mkt", agent: "mkt-growth", status: "em_execucao", priority: "alta",
        gate: "comunicacao_externa", requester: "Diretoria", opened_at: now - 3.days,
        acceptance_criteria: "Página no ar em /precos, com os três planos, link de checkout testado e texto aprovado.",
        triage: [ "Triagem automática — mkt (6): pagina de precos (+2), publicacao (+2), publicar (+2)." ],
        events: [
          [ "abertura", "Diretoria", "Ordem aberta a partir do plano de canais do trimestre.", now - 3.days ],
          [ "triagem", "Chefe de Gabinete", "Sinais de marketing e publicação; dono: Marketing.", now - 3.days + 10.minutes ],
          [ "inicio", "mkt-growth", "Rascunho da página em revisão de texto; aguardando aprovação de comunicação externa.", now - 2.days ]
        ]
      )

      order!(
        code: "OS-0002",
        title: "Erro 500 ao gerar boleto para cliente com mais de 1 CNPJ",
        description: "Clientes com dois CNPJs no mesmo cadastro recebem erro 500 ao gerar o segundo boleto. Reproduzido pelo Suporte N2 em produção.",
        department: "dev", agent: "dev-engenheiro", status: "em_execucao", priority: "urgente",
        requester: "Atendimento (N2)", source: "handoff", opened_at: now - 2.days,
        acceptance_criteria: "Boleto gerado para os dois CNPJs, com teste de regressão cobrindo o caso.",
        triage: [ "Triagem sugeriu Atendimento (5: suporte +3, cliente +1, clientes +1).", "Encaminhamento do Suporte N2 aceito pelo Desenvolvimento; dono definido pelo Tech Lead." ],
        events: [
          [ "abertura", "Atendimento (N2)", "Bug reproduzido com passos, log e impacto; handoff aceito pelo Desenvolvimento.", now - 2.days ],
          [ "triagem", "Tech Lead", "Prioridade urgente; dono: Engenheiro de Software.", now - 2.days + 15.minutes ],
          [ "inicio", "dev-engenheiro", "Investigando o cálculo do segundo CNPJ; teste de regressão em escrita.", now - 1.day ]
        ]
      )

      order!(
        code: "OS-0003",
        title: "Contratar licença anual de observabilidade",
        description: "A ferramenta atual não cobre as três APIs. Precisamos de licença anual com retenção de 30 dias e alertas. Duas cotações já pedidas.",
        department: "tec", agent: "tec-sre", status: "em_revisao", priority: "normal",
        gate: "despesa", requester: "Tecnologia & Segurança", opened_at: now - 6.days,
        acceptance_criteria: "Contrato anual assinado, com três cotações comparadas e aprovação de despesa registrada.",
        evidence: "Mapa de cotações com três fornecedores; recomendação da opção de menor custo total; parecer do Jurídico pendente de assinatura.",
        triage: [ "Triagem sugeriu Suprimentos (5: cotacoes +3, licenca +2).", "Diretoria manteve Tecnologia como dona; Suprimentos apoia a cotação." ],
        events: [
          [ "abertura", "Tecnologia & Segurança", "Requisição de compra aberta com especificação técnica.", now - 6.days ],
          [ "triagem", "Chefe de Gabinete", "Dono: Tecnologia; Suprimentos apoia a cotação.", now - 6.days + 20.minutes ],
          [ "evidencia", "tec-sre", "Mapa de cotações e recomendação registrados; aguardando aprovação da Diretoria (porteira de despesa).", now - 2.days ]
        ]
      )

      order!(
        code: "OS-0004",
        title: "Fechar folha de pagamento de dezembro",
        description: "Processar a folha de dezembro com horas extras, benefícios e 13º da segunda parcela. Conferência dupla antes da aprovação humana.",
        department: "pes", agent: "pes-folha", status: "aberta", priority: "alta",
        gate: "pessoas", requester: "Pessoas", opened_at: now - 1.day, due_on: Date.new(2027, 1, 5),
        acceptance_criteria: "Folha conferida por duas pessoas, encargos calculados e pagamento aprovado até 05/01.",
        triage: [ "Triagem automática — pes (6): beneficios (+3), folha (+3)." ],
        events: [
          [ "abertura", "Pessoas", "Fechamento de dezembro aberto; prazo legal em 05/01.", now - 1.day ],
          [ "triagem", "Chefe de Gabinete", "Dono: Pessoas. Porteira humana de pessoas obrigatória.", now - 1.day + 8.minutes ]
        ]
      )

      order!(
        code: "OS-0005",
        title: "Responder notificação de titular sobre dados pessoais",
        description: "Titular pede confirmação de tratamento e cópia de dados pessoais. Prazo legal de resposta em 15 dias.",
        department: "jur", agent: "jur-privacidade", status: "em_revisao", priority: "urgente",
        gate: "comunicacao_externa", requester: "Atendimento", opened_at: now - 4.days, due_on: now.to_date + 11.days,
        acceptance_criteria: "Resposta redigida pelo DPO, revisada e enviada ao titular dentro do prazo legal.",
        evidence: "Resposta redigida com base no registro de tratamento; revisada pelo Jurídico; aguardando aprovação para envio ao titular.",
        triage: [ "Triagem automática — jur (8): dados pessoais (+3), titular (+3), notificacao (+2)." ],
        events: [
          [ "abertura", "Atendimento", "Notificação de titular encaminhada ao encarregado de privacidade.", now - 4.days ],
          [ "triagem", "Chefe de Gabinete", "Sinais de LGPD; dono: Jurídico & Compliance.", now - 4.days + 12.minutes ],
          [ "evidencia", "jur-privacidade", "Resposta redigida e revisada; envio depende de aprovação de comunicação externa.", now - 1.day ]
        ]
      )

      order!(
        code: "OS-0006",
        title: "Auditar três ordens concluídas em dezembro",
        description: "Amostra aleatória de ordens concluídas em dezembro em três departamentos diferentes. Conferir prova, porteira e registro.",
        department: "qld", agent: "qld-auditor", status: "em_execucao", priority: "normal",
        requester: "Diretoria", opened_at: now - 2.days,
        acceptance_criteria: "Relatório de auditoria com classificação por ordem e ação corretiva para cada não conformidade.",
        triage: [ "Triagem automática — qld (5): auditar (+3), amostra (+2)." ],
        events: [
          [ "abertura", "Diretoria", "Amostragem mensal da Qualidade.", now - 2.days ],
          [ "triagem", "Chefe de Gabinete", "Dono: Qualidade.", now - 2.days + 5.minutes ],
          [ "inicio", "qld-auditor", "Duas ordens conferidas; uma aguardando evidência do Deploy.", now - 1.day ]
        ]
      )

      order!(
        code: "OS-0007",
        title: "Emitir notas fiscais de serviços de dezembro",
        description: "Emitir as notas dos contratos recorrentes e conferir os valores contra o faturamento do mês.",
        department: "fin", agent: "fin-fiscal", status: "aberta", priority: "alta",
        requester: "Finanças", opened_at: now - 1.day,
        acceptance_criteria: "Todas as notas emitidas, valores conferidos e envio ao cliente registrado.",
        triage: [ "Triagem automática — fin (6): faturamento (+3), notas fiscais (+3)." ],
        events: [
          [ "abertura", "Finanças", "Fechamento de faturamento de dezembro.", now - 1.day ],
          [ "triagem", "Chefe de Gabinete", "Dono: Finanças.", now - 1.day + 6.minutes ]
        ]
      )

      order!(
        code: "OS-0008",
        title: "Definir roadmap de produto do primeiro trimestre",
        description: "Consolidar as hipóteses do trimestre com evidência de uso, reclamações recorrentes e capacidade do Desenvolvimento.",
        department: "prd", agent: "prd-gerente", status: "em_execucao", priority: "normal",
        requester: "Diretoria", opened_at: now - 5.days,
        acceptance_criteria: "Roadmap com três problemas priorizados, critério de aceite de cada um e o que foi descartado com motivo.",
        triage: [ "Triagem automática — prd (8): hipoteses (+3), roadmap (+3), produto (+2)." ],
        events: [
          [ "abertura", "Diretoria", "Planejamento do trimestre.", now - 5.days ],
          [ "triagem", "Chefe de Gabinete", "Dono: Produto.", now - 5.days + 10.minutes ],
          [ "inicio", "prd-gerente", "Consolidando evidências de Atendimento e dados de uso.", now - 3.days ]
        ]
      )

      order!(
        code: "OS-0009",
        title: "Renovar certificado TLS do portal do cliente",
        description: "O certificado do portal expira em 12 dias. Renovar, instalar e testar a cadeia completa em homologação antes de produção.",
        department: "tec", agent: "tec-sre", status: "bloqueada", priority: "alta",
        gate: "producao", requester: "Atendimento", opened_at: now - 3.days, due_on: now.to_date + 12.days,
        acceptance_criteria: "Certificado novo instalado, cadeia validada em homologação e produção com plano de volta.",
        triage: [ "Triagem automática — tec (6): certificado (+3), tls (+3)." ],
        events: [
          [ "abertura", "Atendimento", "Alerta de expiração do certificado.", now - 3.days ],
          [ "triagem", "Chefe de Gabinete", "Dono: Tecnologia & Segurança.", now - 3.days + 7.minutes ],
          [ "inicio", "tec-sre", "Certificado emitido e testado em homologação.", now - 2.days ],
          [ "bloqueio", "tec-sre", "Aguardando janela de produção e aprovador nomeado para a porteira de produção.", now - 1.day ]
        ]
      )

      order!(
        code: "OS-0010",
        title: "Revisar contrato de renovação do maior cliente",
        description: "Cliente pediu renovação anual com reajuste de 8% e cláusula de rescisão mais curta. Comercial aceitou a negociação; contrato precisa de parecer.",
        department: "jur", agent: "jur-contratos", status: "em_revisao", priority: "alta",
        gate: "contrato", requester: "Comercial", source: "handoff", opened_at: now - 5.days,
        acceptance_criteria: "Parecer de risco, redação ajustada para cláusula de rescisão e decisão registrada pela Diretoria antes da assinatura.",
        evidence: "Minuta revisada com cláusula de rescisão ajustada para 60 dias; risco classificado como médio por causa do reajuste.",
        triage: [ "Triagem sugeriu Comercial (6: negociacao +3, renovacao +2, cliente +1).", "Handoff do Comercial aceito pelo Jurídico; dono: Jurídico & Compliance." ],
        events: [
          [ "abertura", "Comercial", "Handoff da renovação: condições negociadas e minuta do cliente.", now - 5.days ],
          [ "triagem", "Chefe de Gabinete", "Dono: Jurídico; Comercial acompanha.", now - 5.days + 15.minutes ],
          [ "evidencia", "jur-contratos", "Parecer com risco médio e redação sugerida anexados; assinatura depende de aprovação da Diretoria.", now - 2.days ]
        ]
      )

      order!(
        code: "OS-0011",
        title: "Escrever política de uso de IA interna",
        description: "Definir o que pode e não pode ser feito com ferramentas de IA: dados de cliente, revisão humana, registro de decisões e propriedade do conteúdo.",
        department: "jur", agent: "jur-compliance", status: "aberta", priority: "normal",
        requester: "Diretoria", opened_at: now - 12.hours,
        acceptance_criteria: "Política com exemplos práticos de uso permitido e proibido, aprovada pela Diretoria e publicada para o time.",
        triage: [ "Triagem sugeriu Marketing (2: conteudo +2).", "Diretoria manteve Jurídico & Compliance como dono por ser política interna." ],
        events: [
          [ "abertura", "Diretoria", "Política interna pedida depois de incidente de uso indevido de ferramenta.", now - 12.hours ],
          [ "triagem", "Chefe de Gabinete", "Dono: Jurídico & Compliance.", now - 12.hours + 4.minutes ]
        ]
      )

      order!(
        code: "OS-0012",
        title: "Integrar webhook de confirmação de pagamento",
        description: "Receber confirmação do provedor de pagamento e baixar a fatura em aberto automaticamente, com idempotência e registro de erro.",
        department: "dev", agent: "dev-engenheiro", status: "concluida", priority: "alta",
        requester: "Finanças", opened_at: now - 9.days, completed_at: now - 3.days,
        acceptance_criteria: "Fatura baixada uma única vez por pagamento, com teste para reenvio duplicado e log de falha.",
        evidence: "Execução #412 concluída com resultado; checks (testes, rubocop, brakeman) passando; diff revisado pelo Tech Lead; deploy registrado por Ana Souza.",
        approval_name: "Ana Souza", approval_note: "Deploy em produção conferido; baixa automática validada em duas faturas de teste.",
        triage: [ "Triagem sugeriu Finanças (8: fatura +3, pagamento +3, receber +2).", "Diretoria manteve Desenvolvimento como dono; Finanças é a solicitante." ],
        events: [
          [ "abertura", "Finanças", "Pedido de baixa automática de fatura por webhook.", now - 9.days ],
          [ "triagem", "Chefe de Gabinete", "Dono: Desenvolvimento.", now - 9.days + 20.minutes ],
          [ "inicio", "dev-engenheiro", "Implementação com idempotência e teste de reenvio.", now - 8.days ],
          [ "evidencia", "dev-qa", "Testes de reenvio e falha passando; checks verdes.", now - 4.days ],
          [ "aprovacao", "Ana Souza", "Aprovou a conclusão e liberou a porteira de produção. Justificativa: deploy conferido, baixa validada em duas faturas.", now - 3.days ]
        ]
      )

      order!(
        code: "OS-0013",
        title: "Migrar dados de clientes para o novo data center",
        description: "Mover a base de clientes para o novo data center contratado. Janela negociada no fim de semana, com cópia de verificação.",
        department: "tec", agent: "tec-sre", status: "bloqueada", priority: "alta",
        gate: "acesso", requester: "Tecnologia & Segurança", opened_at: now - 8.days,
        acceptance_criteria: "Base migrada com contagem conferida, cópia de verificação legível e acessos antigos revogados.",
        triage: [ "Triagem automática — tec (4): data center (+3), dados (+1)." ],
        events: [
          [ "abertura", "Tecnologia & Segurança", "Projeto de migração aprovado no orçamento.", now - 8.days ],
          [ "triagem", "Chefe de Gabinete", "Dono: Tecnologia & Segurança.", now - 8.days + 12.minutes ],
          [ "inicio", "tec-sre", "Plano de migração e cópia de verificação prontos.", now - 6.days ],
          [ "bloqueio", "tec-sre", "Aguardando aprovação de acesso ao novo ambiente para o time de migração.", now - 4.days ]
        ]
      )

      order!(
        code: "OS-0014",
        title: "Confirmar a palavra do comprador antes da próxima campanha",
        description: "Marketing quer publicar a campanha do trimestre, mas a promessa central da oferta segue [a confirmar]. " \
                     "A Diretoria precisa escolher, na palavra do comprador, o que a empresa vende — sem isso, a porteira de promessa comercial fica fechada.",
        department: "com", agent: "com-posicionamento", status: "em_execucao", priority: "alta",
        gate: "promessa", requester: "Diretoria", opened_at: now - 2.days, due_on: now.to_date + 5.days,
        acceptance_criteria: "Palavra do comprador confirmada e registrada em config/company/sales-machine.yml " \
                             "(core_value.confirmed_by_owner = true), com o motivo da escolha e a persona principal.",
        triage: [ "Triagem sugeriu Marketing (5: campanha +3, publicar +2).", "Diretoria manteve Comercial como dono porque a decisão é a promessa central da oferta." ],
        events: [
          [ "abertura", "Diretoria", "Campanha do trimestre dependente da promessa central.", now - 2.days ],
          [ "triagem", "Chefe de Gabinete", "Dono: Comercial. Porteira de promessa comercial aberta.", now - 2.days + 9.minutes ],
          [ "inicio", "com-posicionamento", "Duas opções na mesa, com fatos do livro anexados; falta a escolha da Diretoria.", now - 1.day ]
        ]
      )

      order!(
        code: "OS-0015",
        title: "Auditar a página de preços contra o livro de fatos",
        description: "Marketing reescreveu a página de preços. Antes de publicar, a peça passa pela auditoria de valor: " \
                     "cada afirmação precisa apontar para um fato, nenhuma palavra da lista de nunca dizer e um único próximo passo.",
        department: "com", agent: "com-valor", status: "em_revisao", priority: "normal",
        gate: "comunicacao_externa", requester: "Marketing", opened_at: now - 1.day,
        acceptance_criteria: "Toda afirmação da página aponta para um fato; nenhuma palavra da lista de nunca dizer; um único próximo passo.",
        evidence: "Auditoria: 12 afirmações, 2 sem fonte (F-03 e F-04, ambas a confirmar), 1 palavra inflada (\"completo\") e 1 CTA duplicado. " \
                  "Correções sugeridas anexadas; aguardando a porteira de comunicação externa.",
        triage: [ "Triagem automática — com (6): auditoria de valor (+3), livro de fatos (+3); qld empatou em 6 e perdeu pela ordem do organograma." ],
        events: [
          [ "abertura", "Marketing", "Página de preços reescrita depois da campanha.", now - 1.day ],
          [ "triagem", "Chefe de Gabinete", "Dono: Comercial. A peça só publica com auditoria de valor.", now - 1.day + 6.minutes ],
          [ "evidencia", "com-valor", "Auditoria registrada com 4 achados e correções; envio depende de aprovação de comunicação externa.", now - 6.hours ]
        ]
      )

      Handoff.find_or_create_by!(work_order: WorkOrder.find_by!(code: "OS-0002"), from_department: Department.find_by!(code: "atd"), to_department: Department.find_by!(code: "dev")) do |handoff|
        handoff.reason = "Bug reproduzido em produção pelo Suporte N2 (dois CNPJs no mesmo cadastro)."
        handoff.contract = "Entrada: passos de reprodução, log e print. Saída esperada: correção com teste de regressão. Aceite: boleto gerado para os dois CNPJs."
        handoff.status = "aceito"
        handoff.accepted_at = now - 2.days + 10.minutes
      end

      Handoff.find_or_create_by!(work_order: WorkOrder.find_by!(code: "OS-0010"), from_department: Department.find_by!(code: "com"), to_department: Department.find_by!(code: "jur")) do |handoff|
        handoff.reason = "Renovação anual com reajuste de 8% e cláusula de rescisão mais curta."
        handoff.contract = "Entrada: minuta do cliente e condições negociadas. Saída: parecer de risco e redação ajustada. Aceite: decisão registrada antes da assinatura."
        handoff.status = "concluido"
        handoff.accepted_at = now - 5.days + 8.minutes
        handoff.completed_at = now - 2.days
      end
    end

    def order!(code:, title:, description:, department:, agent:, status:, priority:, requester:, opened_at:, acceptance_criteria:, triage: [], events: [], **extra)
      dept = Department.find_by!(code: department)
      work_order = WorkOrder.find_or_initialize_by(code: code)
      work_order.assign_attributes(
        title: title,
        description: description,
        requester: requester,
        department: dept,
        assigned_agent: agent && Agent.find_by(key: agent),
        status: status,
        priority: priority,
        due_on: extra[:due_on] || (opened_at.to_date + 7.days),
        acceptance_criteria: acceptance_criteria,
        evidence: extra[:evidence],
        gate: extra[:gate],
        approval_name: extra[:approval_name],
        approval_note: extra[:approval_note],
        source: extra[:source] || "manual",
        triage_rationale: Array(triage).join("\n").presence,
        opened_at: opened_at,
        completed_at: extra[:completed_at],
        created_at: opened_at,
        updated_at: extra[:completed_at] || opened_at
      )
      work_order.save!

      events.each do |kind, actor, message, at|
        work_order.events.find_or_create_by!(kind: kind, actor: actor, created_at: at) do |event|
          event.message = message
          event.department = dept
        end
      end
    end
  end
end
