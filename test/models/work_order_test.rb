require "test_helper"

class WorkOrderTest < ActiveSupport::TestCase
  setup do
    @department = create_department
  end

  test "gera código sequencial ao criar" do
    first = create_work_order(@department, title: "Primeira")
    second = create_work_order(@department, title: "Segunda")

    assert_equal "OS-0001", first.code if WorkOrder.where.not(id: first.id).none?
    assert_match(/\AOS-\d{4}\z/, second.code)
    assert_not_equal first.code, second.code
  end

  test "abre com status aberta e prioridade normal" do
    order = create_work_order(@department)

    assert_equal "aberta", order.status
    assert_equal "normal", order.priority
    assert order.opened_at.present?
  end

  test "exige título, descrição e departamento" do
    order = WorkOrder.new

    assert_not order.valid?
    assert_includes order.errors[:title], "não pode ficar em branco"
    assert_includes order.errors[:description], "não pode ficar em branco"
    assert_includes order.errors[:department], "é obrigatório(a)"
  end

  test "aceita apenas porteiras conhecidas" do
    assert create_work_order(@department, gate: "despesa").valid?

    order = WorkOrder.new(title: "x", description: "y", department: @department, gate: "inventada")
    assert_not order.valid?
    assert_includes order.errors[:gate].join, "não está incluído"
  end

  test "ordem em revisão ou bloqueada pede decisão humana" do
    assert create_work_order(@department, status: "em_revisao").awaiting_decision?
    assert create_work_order(@department, status: "bloqueada").awaiting_decision?
    assert_not create_work_order(@department, status: "em_execucao").awaiting_decision?
    assert_not create_work_order(@department, status: "concluida").awaiting_decision?
  end

  test "open_orders exclui concluídas e canceladas" do
    open = create_work_order(@department, status: "em_execucao")
    create_work_order(@department, status: "concluida")
    create_work_order(@department, status: "cancelada")

    assert_equal [ open.id ], WorkOrder.open_orders.pluck(:id)
  end
end
