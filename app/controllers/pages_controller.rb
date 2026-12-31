class PagesController < ApplicationController
  def policies
    @policies_html = Company::Markdown.render(Rails.root.join("docs/protocolo.md").read)
  end
end
