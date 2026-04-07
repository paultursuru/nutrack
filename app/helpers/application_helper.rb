module ApplicationHelper
  def render_markdown(text)
    markdown = Redcarpet::Markdown.new(
      Redcarpet::Render::HTML.new(hard_wrap: true),
      tables: true, fenced_code_blocks: true, autolink: true
    )
    markdown.render(text).html_safe
  end
end
