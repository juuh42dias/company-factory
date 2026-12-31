require "test_helper"

module Company
  module WorkOrders
    class TransitionTest < ActiveSupport::TestCase
      setup do
        @department = create_department
        @agent = create_agent(@department)
        @order = create_work_order(@department, status: "aberta")
      end

      test "caminho feliz: iniciar, provar, aprovar e registrar tudo no livro" do
        Transition.new(@order, action: "iniciar", agent_id: @agent.id).call
        assert_equal "em_execucao", @order.reload.status
        assert_equal_agent

        Transition.new(@order, action: "enviar_para_revisao", evidence: "Execução #1 ok; checks verdes.").call
        assert_equal "em_revisao", @order.reload.status
        assert_includes @order.evidence, "checks verdes"

        Transition.new(@order, action: "aprovar", approval_name: "Ana Souza").call
        assert_equal "concluida", @order.reload.status
        assert_equal "Ana Souza", @order.approval_name
        assert @order.completed_at.present?
        assert_equal %w[inicio evidencia aprovacao], @order.events.pluck(:kind)
        assert_equal "Ana Souza", @order.events.last.actor
      end

      test "não envia para revisão sem prova" do
        Transition.new(@order, action: "iniciar").call

        error = assert_raises(Transition::Invalid) do
          Transition.new(@order, action: "enviar_para_revisao", evidence: "  ").call
        end

        assert_match(/Sem prova, sem entrega/, error.message)
        assert_equal "em_execucao", @order.reload.status
      end

      test "não conclui sem nome humano" do
        @order.update!(status: "em_revisao", evidence: "prova")

        error = assert_raises(Transition::Invalid) do
          Transition.new(@order, action: "aprovar", approval_name: "").call
        end

        assert_match(/quem aprovou/, error.message)
        assert_equal "em_revisao", @order.reload.status
      end

      test "porteira aberta exige justificativa na aprovação" do
        @order.update!(status: "em_revisao", evidence: "prova", gate: "despesa")

        error = assert_raises(Transition::Invalid) do
          Transition.new(@order, action: "aprovar", approval_name: "Ana Souza").call
        end
        assert_match(/Porteira aberta/, error.message)

        Transition.new(@order, action: "aprovar", approval_name: "Ana Souza", note: "Três cotações conferidas.").call
        assert_equal "concluida", @order.reload.status
        assert_equal "Três cotações conferidas.", @order.approval_note
      end

      test "devolver exige motivo e volta para execução" do
        @order.update!(status: "em_revisao", evidence: "prova")

        assert_raises(Transition::Invalid) { Transition.new(@order, action: "devolver", note: "").call }

        Transition.new(@order, action: "devolver", note: "Falta teste de regressão.").call
        assert_equal "em_execucao", @order.reload.status
        assert_equal "devolucao", @order.events.last.kind
      end

      test "bloquear, desbloquear e cancelar" do
        assert_raises(Transition::Invalid) { Transition.new(@order, action: "bloquear", note: "").call }

        Transition.new(@order, action: "bloquear", note: "Aguardando janela.").call
        assert_equal "bloqueada", @order.reload.status

        Transition.new(@order, action: "desbloquear", note: "Janela aberta.").call
        assert_equal "em_execucao", @order.reload.status

        assert_raises(Transition::Invalid) { Transition.new(@order, action: "cancelar", note: "").call }
        Transition.new(@order, action: "cancelar", note: "Pedido duplicado.").call
        assert_equal "cancelada", @order.reload.status
        assert @order.completed_at.present?
      end

      test "não pula etapas" do
        assert_raises(Transition::Invalid) { Transition.new(@order, action: "aprovar", approval_name: "Ana").call }
        assert_raises(Transition::Invalid) { Transition.new(@order, action: "devolver", note: "x").call }
      end

      test "ação desconhecida é rejeitada" do
        assert_raises(Transition::Invalid) { Transition.new(@order, action: "voar").call }
      end

      test "registra evento também quando a ordem é bloqueada" do
        Transition.new(@order, action: "bloquear", note: "Sem insumo.", actor: "Chefe de Gabinete").call

        event = @order.events.last
        assert_equal "bloqueio", event.kind
        assert_equal "Chefe de Gabinete", event.actor
        assert_equal @department, event.department
      end

      private

      def assert_equal_agent
        assert_equal @agent, @order.assigned_agent
      end
    end
  end
end
