# frozen_string_literal: true

# ─── Code Mode ────────────────────────────────────────────
# "Write code with full syntax highlighting — 200+ languages"

class CodeMode < CleanWriter::DSL::Mode
  name          :code
  mode_type     :code
  purpose       "Code editing with Shiki-powered syntax highlighting for 200+ languages"
  file          "src/components/Typewriter.tsx"

  depends_on    :shiki,            for: :syntax_highlighting
  depends_on    :text_stats_service, for: :line_and_char_counting

  feature :syntax_highlighting do
    engine     :shiki
    version    "4.0.2"
    languages  "200+ programming languages"
    themes     :adaptive  # follows app theme
  end

  feature :line_numbers do
    display    :gutter
    updates    :on_every_keystroke
  end

  feature :language_selector do
    count      "200+"
    detection  :manual  # user selects, no auto-detect
  end

  supports     :monospace_font
  supports     :line_numbers
  supports     :language_display
  supports     :character_count

  ui_behavior do
    overflow     :scroll, container: ".code-editor"
    input        :standard  # backspace allowed in code mode
    cursor       :blinking_line
    font         :monospace, family: "JetBrains Mono, Fira Code, monospace"
    rendering    :pre_formatted
  end

  touches       :toolbar,         updates: [:language_label, :line_count, :char_count]

  note "Code mode unlocks backspace — it's the only mode where deletion is permitted"
  note "Shiki runs client-side with WASM for zero-latency highlighting"

  register!
end
