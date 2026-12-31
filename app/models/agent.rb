class Agent < ApplicationRecord
  MODEL_TIERS = {
    "raciocinio" => "Raciocínio",
    "equilibrio" => "Equilíbrio",
    "rapido" => "Rápido"
  }.freeze

  belongs_to :department
  belongs_to :reports_to, class_name: "Agent", optional: true
  has_many :subordinates, class_name: "Agent", foreign_key: :reports_to_id, dependent: :nullify
  has_many :assigned_work_orders, class_name: "WorkOrder", foreign_key: :assigned_agent_id, dependent: :nullify

  validates :key, presence: true, uniqueness: true, format: { with: /\A[a-z0-9-]+\z/ }
  validates :name, :mission, presence: true
  validates :autonomy_level, numericality: { only_integer: true }, inclusion: { in: Autonomy::VALID_LEVELS }
  validates :model_tier, inclusion: { in: MODEL_TIERS.keys }

  scope :ordered, -> { order(:position, :id) }

  def autonomy = Autonomy.label(autonomy_level)

  def model_tier_label = MODEL_TIERS.fetch(model_tier, model_tier)

  def reports_to_name = reports_to&.name || "Diretoria"
end
