# frozen_string_literal: true

# ─── Markdown Mode ────────────────────────────────────────
# "Structured writing — headings, lists, code blocks, tasks"

class MarkdownMode < CleanWriter::DSL::Mode
  name          :markdown
  mode_type     :markdown
  purpose       "Structured writing with live syntax highlighting and preview rendering"
  file          "src/services/localSyntaxService.ts"

  depends_on    :local_syntax_service, for: :markdown_parsing
  depends_on    :syntax_worker,        for: :parts_of_speech_overlay

  feature :headings do
    levels     [:h1, :h2, :h3, :h4]
    syntax     "# through ####"
    rendering  :colored_prefix
  end

  feature :code_blocks do
    syntax     "``` fenced blocks"
    languages  "200+ via Shiki"
    highlight  :syntax_aware
  end

  feature :checklists do
    syntax     ["- [ ] unchecked", "- [x] checked"]
    toggle     :click_or_keyboard
    rendering  :interactive_checkbox
  end

  feature :strikethrough do
    syntax     "~~text~~"
    shortcut   "Mod+Shift+X"
  end

  feature :preview do
    renderer   :react_markdown
    plugins    [:remark_gfm]
    live       true
  end

  supports     :inline_code
  supports     :bold
  supports     :italic
  supports     :links
  supports     :blockquotes

  keyboard_shortcut "Mod+Shift+X", action: :toggle_strikethrough

  ui_behavior do
    overflow     :scroll, container: ".editor-content"
    content_count :lines, min: 0, renders: :live_highlighted
    empty_state   "Start writing..."
  end

  touches       :toolbar,         updates: [:word_count, :format_buttons]
  touches       :syntax_panel,    updates: :markdown_highlighting
  touches       :preview_pane,    updates: :rendered_html

  note "Markdown is parsed by localSyntaxService.ts with custom regex patterns"
  note "Preview uses React Markdown + remark-gfm for GitHub-flavored rendering"

  register!
end
