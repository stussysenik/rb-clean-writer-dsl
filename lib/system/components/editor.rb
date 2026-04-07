# frozen_string_literal: true

# ─── Editor Components ────────────────────────────────────
# "The writing surface and its syntax controls"

class Typewriter < CleanWriter::DSL::Component
  name          :typewriter
  purpose       "Core text input component — renders the writing surface for all modes"
  file          "src/components/Typewriter.tsx"

  depends_on    :syntax_worker,        for: :real_time_highlighting
  depends_on    :local_syntax_service, for: :markdown_highlighting
  depends_on    :text_stats_service,   for: :character_counting

  prop          :mode,                 type: :enum, values: [:typewriter, :markdown, :code, :song]
  prop          :content,              type: :string
  prop          :on_change,            type: :callback

  emits         :text_changed,         payload: :string
  emits         :stats_updated,        payload: [:words, :chars, :lines]

  has_child     :syntax_glow,          purpose: "Colored overlay for highlighted words"
  has_child     :cursor,               purpose: "Blinking cursor positioned at end of text"
  has_child     :line_numbers,         purpose: "Gutter line numbers in code mode"

  ui_behavior do
    overflow     :scroll, container: ".typewriter-input", max_height: "100vh"
    input        :mode_dependent  # append-only in typewriter, full in code
    cursor       :end_of_text
    font         :mode_dependent  # monospace in code, proportional otherwise
    accessibility :aria_role, value: "textbox"
    touch_target "44px", min: true
  end

  touches       :toolbar,             updates: [:word_count, :char_count]
  touches       :syntax_panel,        updates: :syntax_state
  touches       :analysis_drawer,     updates: :text_content

  note "Typewriter.tsx is the single source of text input across all 4 modes"
  note "Mode prop changes which constraints and features are active"

  register!
end

class UnifiedSyntaxPanel < CleanWriter::DSL::Component
  name          :syntax_panel
  purpose       "Markdown syntax controls with corner fold tabs — format buttons for the active mode"
  file          "src/components/UnifiedSyntaxPanel/"

  depends_on    :typewriter,           for: :text_selection
  depends_on    :local_syntax_service, for: :syntax_state

  has_child     :fold_tab,             purpose: "Corner fold that reveals syntax buttons on pull"
  has_child     :format_buttons,       purpose: "H1-H4, bold, italic, code, strikethrough, checklist"
  has_child     :mode_switcher,        purpose: "Toggle between writing modes"

  ui_behavior do
    gesture      :harmonica, stages: [
      { threshold: "40px",  reveals: :compact_toolbar },
      { threshold: "120px", reveals: :full_toolbar },
      { threshold: "220px", reveals: :stats_panel }
    ]
    overflow     :hidden, collapses_when: :not_active
    touch_target "44px", haptic: "50ms vibration"
    rendering    :conditional, visible_on_mobile: "< 1024px as fold-tab",
                               visible_on_desktop: ">= 1024px as persistent panel"
  end

  touches       :typewriter,           updates: :formatting_commands

  note "Mobile: fold-tab in corner, pull to reveal. Desktop: persistent side panel"
  note "Harmonica gesture has 3 stages — 40px/120px/220px drag thresholds"

  register!
end
