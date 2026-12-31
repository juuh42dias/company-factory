# Níveis de autonomia de um departamento ou agente.
# A0 só aconselha; A1 rascunha para revisão; A2 executa com aprovação humana;
# A3 executa e é auditado depois. Dinheiro, contratos, pessoas e comunicação
# externa nunca passam de A2 — ver Company::Policy e docs/protocolo.md.
module Autonomy
  LEVELS = {
    0 => { code: "A0", label: "Consultivo", description: "Analisa e aconselha; não produz entregas finais." },
    1 => { code: "A1", label: "Rascunho", description: "Produz rascunhos e propostas para revisão humana." },
    2 => { code: "A2", label: "Executa com aprovação", description: "Executa a esteira, mas para em toda porteira humana." },
    3 => { code: "A3", label: "Autônomo auditado", description: "Executa de ponta a ponta dentro do próprio escopo; decisions ficam no livro." }
  }.freeze

  VALID_LEVELS = LEVELS.keys.freeze

  def self.valid?(level)
    VALID_LEVELS.include?(level.to_i)
  end

  def self.label(level)
    LEVELS.fetch(level.to_i, LEVELS[0])
  end

  def self.code(level)
    label(level)[:code]
  end
end
