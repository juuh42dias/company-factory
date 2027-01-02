class WorkOrdersController < ApplicationController
  STATUS_FILTERS = WorkOrder::STATUSES.keys.freeze

  def index
    @departments = Department.ordered.to_a
    @status = params[:status].presence_in(STATUS_FILTERS)
    @department = @departments.find { |d| d.code == params[:departamento] }

    scope = WorkOrder.includes(:department, :assigned_agent).order(opened_at: :desc)
    scope = scope.where(status: @status) if @status
    scope = scope.where(department: @department) if @department
    @work_orders = scope.to_a
    @counts = WorkOrder.group(:status).count
  end

  def new
    @departments = Department.ordered.to_a
    @work_order = WorkOrder.new(
      title: params[:title],
      description: params[:description],
      acceptance_criteria: params[:acceptance_criteria],
      gate: params[:gate].presence_in(WorkOrder::GATES.keys),
      priority: "normal"
    )
    @selected_department = params[:department_code].presence_in(@departments.map(&:code))
  end

  def create
    @departments = Department.ordered.to_a
    attrs = order_params
    @work_order = WorkOrder.new(
      title: attrs[:title],
      description: attrs[:description],
      requester: attrs[:requester].presence || "Diretoria",
      priority: attrs[:priority].presence || "normal",
      gate: attrs[:gate].presence,
      acceptance_criteria: attrs[:acceptance_criteria].presence,
      due_on: attrs[:due_on].presence
    )

    chosen = @departments.find { |d| d.code == attrs[:department_code].presence }
    if chosen
      @work_order.department = chosen
      @work_order.triage_rationale = "Departamento escolhido manualmente na abertura da ordem."
    else
      triage = Company::Triage.call(title: @work_order.title.to_s, description: @work_order.description.to_s, departments: @departments)
      @work_order.department = triage.department
      @work_order.triage_rationale = "Triagem automática — #{triage.explanation}"
    end

    if @work_order.save
      @work_order.events.create!(actor: @work_order.requester, kind: "abertura", message: "Ordem aberta: #{@work_order.title}", department: @work_order.department)
      @work_order.events.create!(actor: "Chefe de Gabinete", kind: "triagem", message: "Dono definido: #{@work_order.department.name}. #{@work_order.triage_rationale}", department: @work_order.department)
      redirect_to work_order_path(@work_order), notice: "Ordem #{@work_order.code} aberta e encaminhada para #{@work_order.department.name}."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @work_order = WorkOrder.includes(:department, :assigned_agent).find_by!(code: params[:code])
    @events = @work_order.events.includes(:department).to_a
    @handoffs = @work_order.handoffs.includes(:from_department, :to_department).to_a
    @agents = @work_order.department.agents.ordered.to_a
    @description_html = Company::Markdown.render(@work_order.description)
  end

  def transition
    work_order = WorkOrder.find_by!(code: params[:code])
    Company::WorkOrders::Transition.new(
      work_order,
      action: params[:action_name],
      actor: params[:actor].presence || "Painel humano",
      note: params[:note],
      approval_name: params[:approval_name],
      evidence: params[:evidence],
      agent_id: params[:agent_id]
    ).call
    redirect_to work_order_path(work_order), notice: transition_notice(params[:action_name])
  rescue Company::WorkOrders::Transition::Invalid => e
    redirect_to work_order_path(work_order), alert: e.message
  end

  private

  def transition_notice(action)
    {
      "iniciar" => "Execução iniciada.",
      "enviar_para_revisao" => "Prova registrada; ordem em revisão.",
      "aprovar" => "Ordem aprovada e concluída.",
      "devolver" => "Ordem devolvida para execução.",
      "bloquear" => "Ordem bloqueada.",
      "desbloquear" => "Ordem desbloqueada.",
      "cancelar" => "Ordem cancelada."
    }.fetch(action.to_s, "Ordem atualizada.")
  end

  def order_params
    params.require(:work_order).permit(:title, :description, :requester, :priority, :gate, :acceptance_criteria, :due_on, :department_code)
  end
end
