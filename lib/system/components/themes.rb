# frozen_string_literal: true

# ─── Theme Components ─────────────────────────────────────
# "9 moods, infinite customization, drag-to-trash deletion"

class ThemeCustomizer < CleanWriter::DSL::Component
  name          :theme_customizer
  purpose       "Full color editing interface — hex input, color swatches, live preview"
  file          "src/components/ThemeCustomizer/"

  depends_on    :design_system,        for: :color_tokens
  depends_on    :dnd_kit,              for: :drag_reorder

  has_child     :hex_input,            purpose: "Manual hex color entry with validation"
  has_child     :color_swatch,         purpose: "Clickable color preview circles"
  has_child     :quick_color_picker,   purpose: "Preset color palette for fast selection"

  prop          :theme,                type: :object, shape: [:bg, :text, :accent, :surface]
  prop          :on_change,            type: :callback

  emits         :theme_updated,        payload: :theme_object
  emits         :theme_deleted,        payload: :theme_id

  ui_behavior do
    overflow      :scroll, container: ".theme-editor"
    interaction   :drag_reorder, :color_edit, :preview
    touch_target  "44px", min: true
    accessibility :color_contrast, minimum: "2.08:1"  # WCAG minimum
  end

  touches       :typewriter,           updates: :css_custom_properties
  touches       :toolbar,              updates: :theme_indicator

  note "ThemeCustomizer/ is 56KB — the largest component directory"
  note "Color contrast validation ensures readability across all custom themes"

  register!
end

class ThemeSelector < CleanWriter::DSL::Component
  name          :theme_selector
  purpose       "Theme switching with drag-to-delete — swipe a theme to the trash"
  file          "src/components/ThemeSelector.tsx"

  depends_on    :theme_customizer,     for: :custom_themes
  depends_on    :dnd_kit,              for: :drag_to_trash
  depends_on    :design_system,        for: :preset_themes

  has_child     :theme_card,           purpose: "Preview card showing theme colors"
  has_child     :animated_trash_bin,   purpose: "Trash icon that animates on drag-over"

  ui_behavior do
    overflow      :horizontal_scroll, container: ".theme-list"
    interaction   :drag_to_trash, :tap_to_select
    gesture       :swipe_delete, target: :custom_themes_only  # can't delete presets
    touch_target  "44px", haptic: "50ms"
    empty_state   "No custom themes — use the defaults or create one"
  end

  touches       :typewriter,           updates: :active_theme
  touches       :theme_customizer,     updates: :selected_theme

  note "9 preset themes: Classic, Blueprint, Midnight, Paper, Sepia, Terminal, Ocean, Forest, Flexoki"
  note "Preset themes can't be deleted — only custom themes can be dragged to trash"

  register!
end

class AnimatedTrashBin < CleanWriter::DSL::Component
  name          :animated_trash_bin
  purpose       "Visual feedback target for drag-to-delete — lid opens on hover"
  file          "src/components/AnimatedTrashBin.tsx"

  depends_on    :dnd_kit,              for: :drop_target
  depends_on    :gsap,                 for: :lid_animation

  ui_behavior do
    interaction   :drop_target
    gesture       :drag_over, responds_with: :lid_open_animation
    accessibility :aria_label, value: "Delete theme"
  end

  touches       :theme_selector,       updates: :deletion_state

  note "The lid physically opens when you drag a theme over it — delightful micro-interaction"

  register!
end
