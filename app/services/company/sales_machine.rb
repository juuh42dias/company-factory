module Company
  # Máquina de vendas do Comercial: seis estágios mensuráveis, duas faixas,
  # sinais de compra, loops que fecham, livro de fatos e auditoria de valor.
  # Método adaptado do sales-machine-scaffold (devton), reescrito para o
  # protocolo da Company Factory. Fonte: config/company/sales-machine.yml.
  class SalesMachine
    STAGE_COUNT = 6
    FACT_STATUSES = %w[live internal to_confirm].freeze
    REQUIRED_STAGE_FIELDS = %w[number id name entry exit metric delivers].freeze
    REQUIRED_LOOP_STEPS = 4

    class << self
      def spec
        @spec ||= YAML.load_file(Rails.root.join("config/company/sales-machine.yml")).with_indifferent_access
      end

      def reset!
        @spec = nil
      end

      %i[lanes personas stages loops never_say say_instead internal_only facts
         audit review_gates operator].each do |key|
        define_method(key) { spec[key] }
      end

      def product = spec[:product]
      def core_value = product[:core_value]
      def promise = product[:promise]
    end

    def self.confirmed? = core_value.fetch(:confirmed_by_owner, false)

    def self.pending_facts = facts.select { |fact| fact[:status] == "to_confirm" }

    def self.facts_by_status
      facts.group_by { |fact| fact[:status] }.transform_values(&:size)
    end

    def self.blocked_claims? = !confirmed? || pending_facts.any?

    def self.lane_for(stage_number)
      lanes.select { |lane| lane[:enters_at] == stage_number }
    end

    def self.errors
      problems = []
      problems << "o produto não tem promessa central" if promise.blank?
      problems << "a palavra do comprador não foi confirmada pela Diretoria" unless confirmed?
      problems << "estágios: esperado #{STAGE_COUNT}, encontrado #{stages.size}" unless stages.size == STAGE_COUNT

      stages.each do |stage|
        missing = REQUIRED_STAGE_FIELDS.select { |field| stage[field].blank? }
        problems << "estágio #{stage[:number] || '?'} sem #{missing.join(', ')}" if missing.any?
      end

      numbers = stages.map { |stage| stage[:number] }
      problems << "estágios fora de ordem: #{numbers.join(', ')}" unless numbers == (1..STAGE_COUNT).map { |n| "%02d" % n }

      lanes.each do |lane|
        problems << "faixa #{lane[:id]} sem sinal de compra" if lane[:buying_signal].blank?
      end
      problems << "esperado ao menos duas faixas, encontrado #{lanes.size}" if lanes.size < 2

      loops.each do |loop|
        problems << "loop #{loop[:id]} não fecha em #{REQUIRED_LOOP_STEPS} passos" unless loop[:steps].size == REQUIRED_LOOP_STEPS
        problems << "loop #{loop[:id]} sem dono" if loop[:owner].blank?
        problems << "loop #{loop[:id]} sem métrica" if loop[:metric].blank?
      end

      facts.each do |fact|
        problems << "fato #{fact[:id] || '?'} sem afirmação" if fact[:claim].blank?
        problems << "fato #{fact[:id] || '?'} sem fonte" if fact[:source].blank?
        problems << "fato #{fact[:id] || '?'} com status inválido" unless FACT_STATUSES.include?(fact[:status])
      end

      problems
    end
  end
end
