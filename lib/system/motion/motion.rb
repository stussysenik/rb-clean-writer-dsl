# frozen_string_literal: true

# ─── Motion System ────────────────────────────────────────
# "Nothing moves without purpose — and everything respects reduced motion"

class MotionSystem < CleanWriter::DSL::Motion
  name          :motion_system
  purpose       "All transitions, animations, and gesture responses — toggleable and accessible"
  file          "src/App.tsx"

  # ── Timing Tokens ──────────────────────────────────

  timing :instant,  "50ms"     # micro-feedback: toggle, checkbox
  timing :fast,     "120ms"    # hover states, focus rings
  timing :normal,   "220ms"    # panel opens, drawer slides
  timing :slow,     "400ms"    # page transitions, stage changes

  # ── Easing Curves ──────────────────────────────────

  easing :default,  "cubic-bezier(0.4, 0, 0.2, 1)"        # material design standard
  easing :out,      "cubic-bezier(0.16, 1, 0.3, 1)"       # decelerating — enters/reveals
  easing :bounce,   "cubic-bezier(0.34, 1.56, 0.64, 1)"   # playful overshoot
  easing :spring,   "GSAP spring physics"                   # harmonica snap-back

  # ── Animation Layers ───────────────────────────────

  animation :harmonica_gesture do
    trigger    :vertical_drag
    stages     [40, 120, 220]  # px thresholds
    spring     :snap_to_nearest_stage
    duration   :normal
    easing     :spring
  end

  animation :drag_to_trash do
    trigger    :long_press_then_drag
    trash_lid  :opens_on_hover
    drop       :scale_down_and_fade
    duration   :fast
    library    :gsap
  end

  animation :syntax_glow do
    trigger    :word_classified
    effect     :colored_background_glow
    duration   :instant
    easing     :default
  end

  animation :theme_switch do
    trigger    :theme_selected
    effect     :css_transition_on_custom_properties
    duration   :normal
    easing     :default
  end

  animation :toast_notification do
    enter      :slide_up_and_fade_in
    exit       :fade_out
    auto_dismiss "3000ms"
    duration   :normal
    easing     :out
  end

  animation :fold_tab do
    trigger    :corner_pull
    effect     :paper_fold_reveal
    duration   :normal
    easing     :out
  end

  # ── Kill Switches ──────────────────────────────────

  kill_switch "prefers-reduced-motion: reduce → simplifies all animations to instant opacity transitions"
  kill_switch "Per-animation GSAP .pause() for individual control"

  disables_when do
    prefers_reduced_motion  true
    save_data               true
  end

  depends_on    :gsap,               for: :spring_physics_and_timelines
  depends_on    :css_transitions,    for: :theme_and_color_animation

  touches       :harmonica_gesture,  updates: :gesture_spring
  touches       :animated_trash_bin, updates: :lid_animation
  touches       :syntax_panel,       updates: :fold_animation

  note "GSAP 3.14.2 handles complex timelines and spring physics"
  note "CSS transitions handle simple property changes (colors, opacity, transforms)"
  note "prefers-reduced-motion kills all non-essential motion — accessibility first"

  register!
end
