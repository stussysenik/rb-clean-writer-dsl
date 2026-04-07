# frozen_string_literal: true

# ─── Mobile Interaction Components ────────────────────────
# "Touch-first — every interaction designed for thumbs"

class HarmonicaGesture < CleanWriter::DSL::Component
  name          :harmonica_gesture
  purpose       "3-stage drag interaction pattern — progressive reveal on vertical pull"
  file          "src/hooks/"

  depends_on    :gsap,                 for: :spring_animation

  prop          :stages,               type: :array, shape: [:threshold_px, :reveals]
  prop          :on_stage_change,      type: :callback

  emits         :stage_entered,        payload: :stage_index
  emits         :stage_exited,         payload: :stage_index

  ui_behavior do
    gesture      :vertical_drag, spring_back: true
    touch_target "44px", min: true
    interaction  :haptic_feedback, vibration: "50ms", on: :stage_transition
    accessibility :reduced_motion, fallback: :tap_to_toggle
  end

  touches       :syntax_panel,         updates: :panel_state
  touches       :analysis_drawer,      updates: :drawer_state

  note "40px → compact, 120px → full, 220px → expanded — the 3 harmonica stages"
  note "Spring-back animation returns to nearest stage on release"

  register!
end

class DragToTrash < CleanWriter::DSL::Component
  name          :drag_to_trash
  purpose       "Drag-and-drop deletion pattern with animated trash bin feedback"
  file          "src/components/AnimatedTrashBin.tsx"

  depends_on    :dnd_kit,              for: :drag_source_and_target
  depends_on    :animated_trash_bin,   for: :visual_feedback
  depends_on    :gsap,                 for: :drop_animation

  ui_behavior do
    interaction   :drag, :drop
    gesture       :long_press_to_initiate, duration: "200ms"
    touch_target  "44px", min: true
    accessibility :aria_label, value: "Drag to delete"
  end

  touches       :theme_selector,       updates: :theme_list

  note "Drag-to-trash only works for custom themes — preset themes are protected"
  note "The trash bin lid opens on drag-over — a delightful physical metaphor"

  register!
end
