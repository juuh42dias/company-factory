require "test_helper"

class WorkOrdersFlowTest < ActionDispatch::IntegrationTest
  setup do
    Company::Seeder.run!
  end

  test "abre ordem sem departamento e a triagem encaminha para Pessoas" do
    assert_difference -> { WorkOrder.count }, 1 do
      post work_orders_path, params: {
        work_order: {
          title: "Fechar folha de pagamento de janeiro",
          description: "Processar folha, benefícios e encargos.",
          requester: "Pessoas",
          priority: "alta",
          gate: "pessoas",
          acceptance_criteria: "Folha conferida e aprovada.",
          department_code: ""
        }
      }
    end

    order = WorkOrder.order(:id).last
    assert_redirected_to work_order_path(order)
    assert_equal "pes", order.department.code
    assert_equal "pessoas", order.gate
    assert_match(/folha/, order.triage_rationale)
    assert_equal %w[abertura triagem], order.events.pluck(:kind)

    follow_redirect!
    assert_response :success
    assert_select "h1", text: order.title
  end

  test "departamento escolhido manualmente ignora a triagem" do
    post work_orders_path, params: {
      work_order: {
        title: "Revisar texto institucional",
        description: "Sem sinais claros.",
        department_code: "jur"
      }
    }

    order = WorkOrder.order(:id).last
    assert_equal "jur", order.department.code
    assert_match(/escolhido manualmente/, order.triage_rationale)
  end

  test "ordem inválida volta para o formulário" do
    assert_no_difference -> { WorkOrder.count } do
      post work_orders_path, params: { work_order: { title: "", description: "" } }
    end

    assert_response :unprocessable_entity
    assert_select "form"
  end

  test "fluxo completo pela interface com porteira humana" do
    order = WorkOrder.find_by!(code: "OS-0003")
    assert_equal "em_revisao", order.status

    post transition_work_order_path(order), params: { action_name: "aprovar", approval_name: "Ana Souza" }
    assert_redirected_to work_order_path(order)
    follow_redirect!
    assert_select ".flash-alert", text: /Porteira aberta/

    post transition_work_order_path(order), params: { action_name: "aprovar", approval_name: "Ana Souza", note: "Cotações conferidas." }
    follow_redirect!
    assert_response :success
    assert_equal "concluida", order.reload.status
    assert_select ".flash-notice", text: /aprovada/
    assert_select ".stamp.st-concluida"
  end

  test "não avança sem evidência pela interface" do
    order = WorkOrder.find_by!(code: "OS-0002")
    assert_equal "em_execucao", order.status

    post transition_work_order_path(order), params: { action_name: "enviar_para_revisao", evidence: "" }
    follow_redirect!
    assert_select ".flash-alert", text: /Sem prova, sem entrega/
    assert_equal "em_execucao", order.reload.status
  end

  test "filtra ordens por status e departamento" do
    get work_orders_path(status: "bloqueada", departamento: "tec")

    assert_response :success
    codes = css_select("table.registry tbody tr td.code").map { |node| node.text.strip }
    assert_includes codes, "OS-0009"
    assert_includes codes, "OS-0013"
    assert codes.all? { |code| WorkOrder.find_by!(code: code).status == "bloqueada" }
  end
end
