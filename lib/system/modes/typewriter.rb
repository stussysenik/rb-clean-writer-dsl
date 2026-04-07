# frozen_string_literal: true

# ─── Typewriter Mode ──────────────────────────────────────
# "Forward-only text entry — write, don't edit"
# The soul of clean-writer: everything else is a layer on top of this

class TypewriterMode < CleanWriter::DSL::Mode
  name          :typewriter
  mode_type     :typewriter
  purpose       "Forward-only text entry for uninterrupted flow — no backspace, no delete, just write"
  file          "src/components/Typewriter.tsx"

  depends_on    :text_stats_service,   for: :character_counting
  depends_on    :syntax_worker,        for: :real_time_highlighting
  depends_on    :local_storage,        for: :auto_save

  constraint :no_backspace do
    disables   [:Backspace, :Delete]
    reason     "Forces forward momentum — write, don't edit"
  end

  constraint :no_selection do
    disables   [:select_all, :shift_click, :drag_select]
    reason     "Can't select = can't delete"
  end

  feature :ime_composition do
    supports   [:chinese, :japanese, :korean]
    mechanism  "compositionstart/compositionend events"
    note       "CJK input requires buffering until composition completes"
  end

  feature :auto_save do
    trigger    :on_change
    backend    :local_storage
    debounce   "500ms"
  end

  supports     :real_time_syntax_highlighting
  supports     :character_count
  supports     :word_count

  ui_behavior do
    overflow     :scroll, container: ".typewriter-input"
    input        :append_only
    cursor       :end_of_text, always: true
    selection    :disabled
  end

  touches       :toolbar,         updates: [:word_count, :char_count]
  touches       :syntax_panel,    updates: :highlighting
  touches       :analysis_drawer, updates: :text_stats

  note "The soul of clean-writer — everything else is a layer on top of this"
  note "Typewriter.tsx is the core text input component with forward-only enforcement"

  register!
end
