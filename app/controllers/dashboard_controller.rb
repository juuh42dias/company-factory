class DashboardController < ApplicationController
  def show
    @departments = Department.ordered.includes(:agents).to_a
    @open_orders = WorkOrder.open_orders.includes(:department, :assigned_agent).to_a
    @attention = @open_orders.select(&:awaiting_decision?)
    @blocked = @open_orders.count { |o| o.status == "bloqueada" }
    @in_review = @open_orders.count { |o| o.status == "em_revisao" }
    @gated = @open_orders.count { |o| o.status == "em_revisao" && o.gate? }
    @in_progress = @open_orders.count { |o| o.status == "em_execucao" }
    @completed_this_month = WorkOrder.where(status: "concluida").where(completed_at: Time.current.all_month).count
    @queue = @open_orders.sort_by { |o| [ priority_rank(o), o.opened_at ] }
    @recent_events = Event.includes(:work_order, :department).recent.limit(8)
    @orders_by_department = @open_orders.group_by(&:department_id)
    @bands = @departments_by_macro = @departments.group_by(&:macro_process)
    @directorate = @bands.delete("diretoria") || []
  end

  private

  def priority_rank(order)
    { "urgente" => 0, "alta" => 1, "normal" => 2, "baixa" => 3 }.fetch(order.priority, 2)
  end
end
