class DepartmentsController < ApplicationController
  def index
    @departments = Department.ordered.includes(:agents).to_a
    @bands = @departments.group_by(&:macro_process)
    @open_counts = WorkOrder.open_orders.group(:department_id).count
  end

  def show
    @department = Department.includes(:agents).find_by!(code: params[:code])
    @agents = @department.agents.ordered.to_a
    @work_orders = @department.work_orders.includes(:assigned_agent).order(updated_at: :desc)
    @charter = Company::Markdown.render(@department.charter.sub(/\A# .*\n+/, ""))
    @outgoing = @department.outgoing_handoffs.includes(:work_order, :to_department)
    @incoming = @department.incoming_handoffs.includes(:work_order, :from_department)
  end
end
