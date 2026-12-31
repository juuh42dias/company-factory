class Event < ApplicationRecord
  KINDS = {
    "abertura" => "Abertura",
    "triagem" => "Triagem",
    "inicio" => "Início",
    "evidencia" => "Evidência",
    "aprovacao" => "Aprovação",
    "devolucao" => "Devolução",
    "bloqueio" => "Bloqueio",
    "desbloqueio" => "Desbloqueio",
    "cancelamento" => "Cancelamento",
    "handoff" => "Encaminhamento"
  }.freeze

  belongs_to :work_order, optional: true
  belongs_to :department, optional: true

  validates :actor, :kind, :message, presence: true
  validates :kind, inclusion: { in: KINDS.keys }

  scope :recent, -> { order(created_at: :desc, id: :desc) }

  def kind_label = KINDS.fetch(kind, kind)
end
