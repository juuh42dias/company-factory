require "test_helper"

module Company
  class SalesMachineTest < ActiveSupport::TestCase
    test "a máquina tem seis estágios numerados, com entrada, saída e métrica" do
      stages = SalesMachine.stages

      assert_equal 6, stages.size
      assert_equal %w[01 02 03 04 05 06], stages.map { |stage| stage[:number] }
      stages.each do |stage|
        %i[entry exit metric delivers name].each do |field|
          assert stage[field].present?, "estágio #{stage[:number]} sem #{field}"
        end
      end
    end

    test "duas faixas, cada uma com sinal de compra" do
      lanes = SalesMachine.lanes

      assert_equal 2, lanes.size
      assert_equal %w[diagnostico assistida], lanes.map { |lane| lane[:id] }
      lanes.each { |lane| assert lane[:buying_signal].present? }
    end

    test "todo loop fecha em quatro passos, com dono e métrica" do
      loops = SalesMachine.loops

      assert_equal 3, loops.size
      loops.each do |loop|
        assert_equal 4, loop[:steps].size, "loop #{loop[:id]}"
        assert loop[:owner].present?
        assert loop[:metric].present?
      end
    end

    test "o livro de fatos tem fonte e status válido" do
      facts = SalesMachine.facts

      assert facts.any?
      facts.each do |fact|
        assert_match(/\AF-\d{2}\z/, fact[:id])
        assert fact[:claim].present?
        assert fact[:source].present?
        assert_includes SalesMachine::FACT_STATUSES, fact[:status]
      end
    end

    test "a promessa central ainda não confirmada bloqueia afirmações externas" do
      assert_not SalesMachine.confirmed?
      assert SalesMachine.blocked_claims?
      assert_equal 2, SalesMachine.pending_facts.size
      assert_includes SalesMachine.errors, "a palavra do comprador não foi confirmada pela Diretoria"
    end

    test "não há erro estrutural além da confirmação pendente" do
      structural = SalesMachine.errors.reject { |error| error.include?("não foi confirmada") }

      assert_empty structural
    end

    test "regras de nunca dizer e substituições existem" do
      assert SalesMachine.never_say.any?
      assert SalesMachine.say_instead.all? { |pair| pair[:avoid].present? && pair[:use].present? }
      assert SalesMachine.internal_only.any?
    end
  end
end
