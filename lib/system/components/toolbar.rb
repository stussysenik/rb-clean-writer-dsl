# frozen_string_literal: true

# ─── Toolbar ──────────────────────────────────────────────
# "The status bar — counts, modes, actions"

class Toolbar < CleanWriter::DSL::Component
  name          :toolbar
  purpose       "Bottom toolbar showing word count, mode indicator, and action buttons"
  file          "src/components/Toolbar/"

  depends_on    :text_stats_service,   for: :live_counts
  depends_on    :typewriter,           for: :current_mode

  has_child     :word_count_display,   purpose: "Live word/character/line count"
  has_child     :mode_indicator,       purpose: "Current writing mode badge"
  has_child     :syntax_toggle,        purpose: "Toggle syntax highlighting on/off"
  has_child     :theme_toggle,         purpose: "Quick theme switcher"
  has_child     :action_buttons,       purpose: "Copy, clear, settings"

  ui_behavior do
    overflow      :none, fixed: :bottom
    content_count :na
    rendering     :always_visible
    touch_target  "44px", min: true
    accessibility :aria_role, value: "toolbar"
  end

  touches       :syntax_panel,         updates: :highlighting_state
  touches       :theme_selector,       updates: :theme_state

  note "The toolbar is the persistent UI anchor — always visible, never scrolls"
  note "Word count updates on every keystroke via textStatsService subscription"

  register!
end
