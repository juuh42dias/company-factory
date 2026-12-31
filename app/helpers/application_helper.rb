module ApplicationHelper
  STATUS_CLASSES = {
    "aberta" => "st-aberta",
    "em_execucao" => "st-execucao",
    "em_revisao" => "st-revisao",
    "bloqueada" => "st-bloqueada",
    "concluida" => "st-concluida",
    "cancelada" => "st-cancelada"
  }.freeze

  def md(text)
    Company::Markdown.render(text)
  end

  def status_tag(work_order)
    css = STATUS_CLASSES.fetch(work_order.status, "st-aberta")
    tag.span(work_order.status_label, class: "stamp #{css}")
  end

  def gate_tag(work_order)
    return "".html_safe unless work_order.gate?

    tag.span("Porteira · #{work_order.gate_label}", class: "gate-tag")
  end

  def autonomy_tag(level)
    autonomy = Autonomy.label(level)
    tag.span("#{autonomy[:code]} · #{autonomy[:label]}", class: "mono-tag", title: autonomy[:description])
  end

  def days_in_words(count)
    return "hoje" if count <= 0
    return "1 dia" if count == 1

    "#{count} dias"
  end

  def short_datetime(time)
    return "—" if time.blank?

    I18n.l(time, format: "%d/%m %H:%M")
  end

  def nav_link(label, path, active)
    link_to label, path, class: ("active" if active), aria: { current: ("page" if active) }
  end
end
