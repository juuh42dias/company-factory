require "test_helper"

class DashboardTest < ActionDispatch::IntegrationTest
  setup do
    Company::Seeder.run!
  end

  test "painel mostra organograma, pulso e fila de protocolo" do
    get root_path

    assert_response :success
    assert_select "h1", text: /pede(m)? decisão humana/
    assert_select ".org .band", count: 3
    assert_select ".slip", minimum: 13
    assert_select "table.registry tbody tr", minimum: 5
    assert_select ".pulse-item", count: 4
  end

  test "headline aponta as ordens que pedem decisão" do
    get root_path

    attention = WorkOrder.open_orders.to_a.count(&:awaiting_decision?)
    assert_select "h1", text: /#{attention} ordens? pede/
  end
end
