module Company
  # Renderiza Markdown de estatutos e pedidos sem permitir HTML cru.
  module Markdown
    def self.render(text)
      return "".html_safe if text.blank?

      renderer = Redcarpet::Render::HTML.new(
        filter_html: true,
        no_styles: true,
        safe_links_only: true,
        hard_wrap: false
      )
      markdown = Redcarpet::Markdown.new(renderer, autolink: true, tables: true, fenced_code_blocks: true, strikethrough: true, no_intra_emphasis: true)
      markdown.render(text.to_s).html_safe
    end
  end
end
