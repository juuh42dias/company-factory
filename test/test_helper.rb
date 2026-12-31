ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    private

    def create_department(code: "dev", name: "Desenvolvimento", macro_process: "entrega", autonomy_level: 2, position: 0)
      Department.create!(
        code: code, name: name, macro_process: macro_process, autonomy_level: autonomy_level,
        purpose: "Departamento de teste.", erp_module: "PSA", position: position,
        kpis: [ "Ordens entregues com prova (%)" ], charter: "# Estatuto de teste"
      )
    end

    def create_agent(department, key: "#{department.code}-agente", name: "Agente de Teste", autonomy_level: 2, position: 0, reports_to: nil)
      Agent.create!(
        department: department, key: key, name: name, mission: "Missão de teste.",
        tools: [ "teste" ], autonomy_level: autonomy_level, model_tier: "equilibrio",
        position: position, reports_to: reports_to
      )
    end

    def create_work_order(department, **attrs)
      WorkOrder.create!({
        title: "Ordem de teste",
        description: "Descrição de teste.",
        requester: "Diretoria",
        department: department
      }.merge(attrs))
    end
  end
end
