require "test_helper"

class DepartmentsTest < ActionDispatch::IntegrationTest
  setup do
    Company::Seeder.run!
  end

  test "lista os treze departamentos agrupados por macroprocesso" do
    get departments_path

    assert_response :success
    assert_select "table.registry tbody tr", count: 13
    %w[Receita Entrega Diretoria].each do |macro|
      assert_select "h2", text: /#{macro}/
    end
  end

  test "página do departamento mostra estatuto, agentes e ordens" do
    get department_path("dev")

    assert_response :success
    assert_select "h1", text: "Desenvolvimento"
    assert_select ".prose h2", text: "Missão"
    assert_select "section[aria-labelledby='agents-title'] .agent-list li", count: 5
    assert_select "table.registry"
    assert_select "a[href='#{work_order_path('OS-0002')}']"
  end

  test "departamento inexistente responde 404" do
    get department_path("naoexiste")

    assert_response :not_found
  end

  test "página de políticas renderiza o protocolo" do
    get policies_path

    assert_response :success
    assert_select ".prose h2", text: /Porteiras humanas/
  end
end
