class SalesMachinesController < ApplicationController
  def show
    raise ActiveRecord::RecordNotFound unless params[:code] == "com"

    @department = Department.includes(:agents).find_by!(code: "com")
    @machine = Company::SalesMachine
    @orders = @department.work_orders.includes(:assigned_agent).order(updated_at: :desc)
    @stages = @machine.stages
    @lanes = @machine.lanes
    @loops = @machine.loops
    @facts = @machine.facts
    @pending_facts = @machine.pending_facts
  end
end
