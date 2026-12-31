class Handoff < ApplicationRecord
  STATUSES = {
    "proposto" => "Proposto",
    "aceito" => "Aceito",
    "recusado" => "Recusado",
    "concluido" => "Concluído"
  }.freeze

  belongs_to :work_order
  belongs_to :from_department, class_name: "Department"
  belongs_to :to_department, class_name: "Department"

  validates :reason, :contract, presence: true
  validates :status, inclusion: { in: STATUSES.keys }
  validate :departments_must_differ

  def status_label = STATUSES.fetch(status, status)

  private

  def departments_must_differ
    errors.add(:to_department, "precisa ser diferente do departamento de origem") if from_department_id.present? && from_department_id == to_department_id
  end
end
