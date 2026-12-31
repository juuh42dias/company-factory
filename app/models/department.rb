class Department < ApplicationRecord
  MACRO_PROCESSES = {
    "diretoria" => "Diretoria",
    "receita" => "Receita",
    "entrega" => "Entrega",
    "meio" => "Meio · back office"
  }.freeze

  MACRO_PROCESS_ORDER = MACRO_PROCESSES.keys.freeze

  has_many :agents, -> { order(:position) }, dependent: :destroy
  has_many :work_orders, dependent: :restrict_with_error
  has_many :events, dependent: :nullify
  has_many :outgoing_handoffs, class_name: "Handoff", foreign_key: :from_department_id, dependent: :restrict_with_error
  has_many :incoming_handoffs, class_name: "Handoff", foreign_key: :to_department_id, dependent: :restrict_with_error

  validates :code, presence: true, uniqueness: true, format: { with: /\A[a-z]{2,5}\z/ }
  validates :name, :purpose, :erp_module, presence: true
  validates :macro_process, inclusion: { in: MACRO_PROCESSES.keys }
  validates :autonomy_level, numericality: { only_integer: true }, inclusion: { in: Autonomy::VALID_LEVELS }

  scope :ordered, -> { order(:position, :code) }
  scope :by_macro, -> { ordered.group_by(&:macro_process) }

  def to_param = code

  def lead = agents.first

  def open_work_orders = work_orders.open_orders

  def autonomy = Autonomy.label(autonomy_level)

  def macro_label = MACRO_PROCESSES.fetch(macro_process, macro_process)
end
