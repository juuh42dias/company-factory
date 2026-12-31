require "test_helper"

module Company
  class TriageTest < ActiveSupport::TestCase
    setup do
      @dir = create_department(code: "dir", name: "Diretoria", macro_process: "diretoria", position: 0)
      @pes = create_department(code: "pes", name: "Pessoas", macro_process: "meio", position: 1)
      @jur = create_department(code: "jur", name: "Jurídico & Compliance", macro_process: "meio", position: 2)
      @dev = create_department(code: "dev", name: "Desenvolvimento", macro_process: "entrega", position: 3)
    end

    test "encaminha folha de pagamento para Pessoas e explica os sinais" do
      result = Triage.call(title: "Fechar folha de pagamento de dezembro", description: "Processar horas extras e benefícios.")

      assert_equal @pes, result.department
      assert_operator result.score, :>=, 3
      assert_includes result.signals.map(&:first), "folha"
      assert_match(/folha \(\+3\)/, result.explanation)
    end

    test "encaminha notificação de titular para Jurídico" do
      result = Triage.call(title: "Responder notificação de titular", description: "Titular pede cópia de dados pessoais com base na LGPD.")

      assert_equal @jur, result.department
      assert_operator result.score, :>=, 9
    end

    test "encaminha bug de deploy para Desenvolvimento" do
      result = Triage.call(title: "Erro no deploy da API", description: "Bug derruba o sistema após integração.")

      assert_equal @dev, result.department
      assert_includes result.signals.map(&:first), "deploy"
    end

    test "sem sinal suficiente fica na Diretoria para triagem humana" do
      result = Triage.call(title: "Assunto diverso", description: "Algo que não casa com nenhum departamento.")

      assert_equal @dir, result.department
      assert_empty result.signals
      assert_match(/triagem humana/i, result.explanation)
    end

    test "ignora acentos e maiúsculas" do
      result = Triage.call(title: "LGPD: Notificação de TITULAR", description: "Dados Pessoais")

      assert_equal @jur, result.department
    end
  end
end
