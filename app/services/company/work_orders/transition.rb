module Company
  module WorkOrders
    # Máquina de estados da ordem de serviço com as porteiras da empresa.
    # Sem prova não vai para revisão; sem nome humano não conclui; porteira
    # aberta exige justificativa registrada. Toda transição vira Event no livro.
    class Transition
      class Invalid < StandardError; end

      ACTIONS = %w[iniciar enviar_para_revisao aprovar devolver bloquear desbloquear cancelar].freeze

      def initialize(work_order, action:, actor: "Painel humano", note: nil, approval_name: nil, evidence: nil, agent_id: nil)
        @work_order = work_order
        @action = action.to_s
        @actor = actor.to_s.strip.presence || "Painel humano"
        @note = note.to_s.strip
        @approval_name = approval_name.to_s.strip
        @evidence = evidence.to_s.strip
        @agent_id = agent_id.presence
      end

      def call
        raise Invalid, "Ação desconhecida: #{@action}" unless ACTIONS.include?(@action)

        WorkOrder.transaction do
          @work_order.lock!
          send("apply_#{@action}")
        end

        @work_order
      rescue ActiveRecord::RecordInvalid => e
        raise Invalid, e.record.errors.full_messages.to_sentence
      end

      private

      def apply_iniciar
        require_status!("aberta")
        assign_agent(@agent_id) if @agent_id
        @work_order.update!(status: "em_execucao")
        log("inicio", "#{@actor} iniciou a execução#{@work_order.assigned_agent ? " com #{@work_order.assigned_agent.name}" : ''}.")
      end

      def apply_enviar_para_revisao
        require_status!("em_execucao")
        evidence = @evidence.presence || @work_order.evidence.presence
        raise Invalid, "Sem prova, sem entrega: registre a evidência (execução e checks) antes de enviar para revisão." if evidence.blank?

        @work_order.update!(status: "em_revisao", evidence: evidence)
        log("evidencia", "#{@actor} registrou a prova e enviou para revisão: #{evidence.truncate(140)}")
      end

      def apply_aprovar
        require_status!("em_revisao")
        raise Invalid, "Registre quem aprovou: toda conclusão tem um nome humano responsável." if @approval_name.blank?
        if @work_order.gate? && @note.blank?
          raise Invalid, "Porteira aberta (#{@work_order.gate_label}): a aprovação precisa de justificativa registrada."
        end

        @work_order.update!(
          status: "concluida",
          approval_name: @approval_name,
          approval_note: @note.presence,
          completed_at: Time.current
        )
        @actor = @approval_name
        log("aprovacao", "#{@approval_name} aprovou a conclusão#{@work_order.gate? ? " e liberou a porteira #{@work_order.gate_label}" : ''}.#{@note.present? ? " Justificativa: #{@note}" : ''}")
      end

      def apply_devolver
        require_status!("em_revisao")
        raise Invalid, "Registre o motivo da devolução para o próximo ciclo." if @note.blank?

        @work_order.update!(status: "em_execucao")
        log("devolucao", "#{@actor} devolveu para execução: #{@note}")
      end

      def apply_bloquear
        require_status!("aberta", "em_execucao", "em_revisao")
        raise Invalid, "Diga o que está bloqueando a ordem." if @note.blank?

        @work_order.update!(status: "bloqueada")
        log("bloqueio", "#{@actor} bloqueou a ordem: #{@note}")
      end

      def apply_desbloquear
        require_status!("bloqueada")
        @work_order.update!(status: "em_execucao")
        log("desbloqueio", "#{@actor} desbloqueou a ordem#{@note.present? ? ": #{@note}" : ''}.")
      end

      def apply_cancelar
        raise Invalid, "Ordem já encerrada." if @work_order.final?
        raise Invalid, "Registre por que a ordem foi cancelada." if @note.blank?

        @work_order.update!(status: "cancelada", completed_at: Time.current)
        log("cancelamento", "#{@actor} cancelou a ordem: #{@note}")
      end

      def require_status!(*allowed)
        return if allowed.include?(@work_order.status)

        raise Invalid, "Transição não permitida a partir de \"#{@work_order.status_label}\"."
      end

      def assign_agent(agent_id)
        agent = Agent.find_by(id: agent_id)
        return if agent.nil?

        @work_order.assigned_agent = agent
      end

      def log(kind, message)
        @work_order.events.create!(actor: @actor, kind: kind, message: message, department: @work_order.department)
      end
    end
  end
end
