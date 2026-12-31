module Company
  # Triagem determinística da Diretoria: lê título e descrição, pontua cada
  # departamento pelos sinais de config/company/routing.yml e devolve o dono
  # com a explicação dos sinais que pesaram. Sem sinal suficiente, a ordem fica
  # com a Diretoria para triagem humana. É o ponto de troca para um modelo de
  # linguagem depois — o contrato de saída é este Result.
  class Triage
    CONFIG_PATH = Rails.root.join("config/company/routing.yml")
    FALLBACK_CODE = "dir".freeze

    Result = Struct.new(:department, :score, :signals, :explanation, keyword_init: true) do
      def explanation_lines
        return [ explanation ] if signals.blank?

        signals.map { |term, weight| "#{term} (+#{weight})" }
      end
    end

    def self.call(title:, description:, departments: nil)
      new(departments: departments).call(title: title, description: description)
    end

    def self.config
      @config ||= YAML.load_file(CONFIG_PATH, permitted_classes: [ Symbol ]).with_indifferent_access
    end

    def initialize(departments: nil)
      @departments = departments || Department.ordered.to_a
    end

    def call(title:, description:)
      text = normalize("#{title} #{description}")
      ranked = @departments.filter_map { |department| score_for(department, text) }
                          .sort_by { |result| [ -result.score, result.department.position ] }

      best = ranked.first
      minimum = self.class.config.fetch(:minimum_score, 2).to_i

      if best.nil? || best.score < minimum
        return Result.new(
          department: fallback_department,
          score: best&.score.to_i,
          signals: [],
          explanation: "Nenhum sinal passou do mínimo (#{minimum}). Encaminhado para triagem humana na Diretoria."
        )
      end

      best
    end

    private

    def score_for(department, text)
      terms = signals_for(department)
      return nil if terms.blank?

      matched = terms.each_with_object({}) do |(term, weight), hits|
        hits[term] = weight.to_i if match?(text, term)
      end
      return nil if matched.empty?

      Result.new(
        department: department,
        score: matched.values.sum,
        signals: matched.sort_by { |term, weight| [ -weight, term ] },
        explanation: "Sinais encontrados: #{matched.map { |term, weight| "#{term} (+#{weight})" }.join(', ')}."
      )
    end

    def signals_for(department)
      self.class.config.fetch(:signals, {}).fetch(department.code, nil)
    end

    def match?(text, term)
      normalized_term = normalize(term)
      return false if normalized_term.blank?

      text.match?(/(?<![a-z0-9])#{Regexp.escape(normalized_term)}(?![a-z0-9])/)
    end

    def normalize(value)
      I18n.transliterate(value.to_s).downcase.gsub(/[^a-z0-9]+/, " ").squish
    end

    def fallback_department
      @departments.find { |d| d.code == FALLBACK_CODE } || @departments.first
    end
  end
end
