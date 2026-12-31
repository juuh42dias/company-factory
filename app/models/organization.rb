class Organization < ApplicationRecord
  validates :name, presence: true

  def self.current
    first || create!(
      name: "Company Factory",
      legal_name: "Company Factory Estudos Ltda.",
      mission: "Uma empresa de agentes de IA organizada como uma empresa de verdade: " \
               "departamentos clássicos de ERP, estatutos explícitos e trabalho que anda no protocolo."
    )
  end
end
