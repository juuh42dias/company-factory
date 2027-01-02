class WorkOrder < ApplicationRecord
  STATUSES = {
    "aberta" => "Aberta",
    "em_execucao" => "Em execução",
    "em_revisao" => "Em revisão",
    "bloqueada" => "Bloqueada",
    "concluida" => "Concluída",
    "cancelada" => "Cancelada"
  }.freeze

  PRIORITIES = {
    "baixa" => "Baixa",
    "normal" => "Normal",
    "alta" => "Alta",
    "urgente" => "Urgente"
  }.freeze

  GATES = {
    "despesa" => "Despesa",
    "contrato" => "Contrato",
    "comunicacao_externa" => "Comunicação externa",
    "promessa" => "Promessa comercial",
    "acesso" => "Acesso sensível",
    "pessoas" => "Pessoas e folha",
    "producao" => "Produção"
  }.freeze

  FINAL_STATUSES = %w[concluida cancelada].freeze

  belongs_to :department
  belongs_to :assigned_agent, class_name: "Agent", optional: true
  has_many :events, -> { order(created_at: :asc, id: :asc) }, dependent: :destroy
  has_many :handoffs, dependent: :destroy

  enum :status, STATUSES.keys.index_with(&:itself), default: "aberta", validate: true
  enum :priority, PRIORITIES.keys.index_with(&:itself), default: "normal", validate: true

  validates :title, :description, presence: true
  validates :gate, inclusion: { in: GATES.keys }, allow_blank: true

  before_validation :assign_code, on: :create
  before_validation :set_opened_at, on: :create

  scope :open_orders, -> { where.not(status: FINAL_STATUSES) }
  scope :by_priority, -> { order(Arel.sql("CASE priority WHEN 'urgente' THEN 0 WHEN 'alta' THEN 1 WHEN 'normal' THEN 2 ELSE 3 END"), opened_at: :asc) }
  scope :recent, -> { order(updated_at: :desc) }

  def self.next_code
    "OS-%04d" % ((maximum(:id) || 0) + 1)
  end

  def to_param = code

  def final? = FINAL_STATUSES.include?(status)

  def gate? = gate.present?

  def status_label = STATUSES.fetch(status, status)

  def priority_label = PRIORITIES.fetch(priority, priority)

  def gate_label = gate.present? ? GATES.fetch(gate, gate) : nil

  # Ordem que pede decisão humana agora: porteira aberta em revisão ou bloqueio.
  def awaiting_decision? = status == "em_revisao" || status == "bloqueada"

  def age_in_days
    ((Time.current - (opened_at || created_at)) / 1.day).floor
  end

  private

  def assign_code
    self.code = self.class.next_code if code.blank?
  end

  def set_opened_at
    self.opened_at ||= Time.current
  end
end
