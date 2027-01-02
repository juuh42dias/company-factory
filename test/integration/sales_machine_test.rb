require "test_helper"

class SalesMachineTest < ActionDispatch::IntegrationTest
  setup do
    Company::Seeder.run!
  end

  test "página da máquina de vendas mostra estágios, faixas, loops e livro de fatos" do
    get department_sales_machine_path("com")

    assert_response :success
    assert_select "h1", text: /Seis estágios/
    assert_select ".pipeline .stage", count: 6
    assert_select ".lanes .lane", count: 2
    assert_select ".loops .loop", count: 3
    assert_select ".gate-banner h2", text: /a confirmar/
    assert_select "table.registry tbody tr", minimum: 5
  end

  test "a máquina só existe para o Comercial" do
    get department_sales_machine_path("dev")

    assert_response :not_found
  end

  test "página do Comercial aponta para a máquina de vendas" do
    get department_path("com")

    assert_response :success
    assert_select "a[href='#{department_sales_machine_path("com")}']", text: "Abrir a máquina de vendas"
    assert_select "section[aria-labelledby='agents-title'] .agent-list li", count: 6
  end

  test "a ordem de confirmação abre com a porteira de promessa preenchida" do
    get new_work_order_path(
      title: "Confirmar a palavra do comprador",
      gate: "promessa",
      department_code: "com"
    )

    assert_response :success
    assert_select "input[name='work_order[title]'][value='Confirmar a palavra do comprador']"
    assert_select "select[name='work_order[gate]'] option[value='promessa'][selected]"
    assert_select "select[name='work_order[department_code]'] option[value='com'][selected]"
  end
end
