# frozen_string_literal: true

# ─── Design System ────────────────────────────────────────
# "The visual language — golden ratio spacing, OKLCH colors, fluid typography"

class DesignSystem < CleanWriter::DSL::Theme
  name          :design_system
  purpose       "Complete design token system — colors, typography, spacing, effects"
  file          "tailwind.config.ts"

  # ── Color System ─────────────────────────────────────

  colors do
    model        :oklch
    fallback     :hex

    semantic do
      bg           "#FDFBF7"    # warm cream
      text         "#1a1a1a"    # near-black
      accent       "#2563EB"    # blue
      surface      "#FFFFFF"    # pure white
      muted        "#6b7280"    # gray-500
    end

    contrast do
      minimum      "2.08:1"     # WCAG minimum for UI
      text         "4.5:1"      # WCAG AA for body text
      large_text   "3:1"        # WCAG AA for headings
    end
  end

  # ── Typography ───────────────────────────────────────

  typography do
    scale        :fluid_clamp
    ratio        :golden

    fonts do
      sans       "system-ui, -apple-system, sans-serif"
      mono       "'JetBrains Mono', 'Fira Code', monospace"
      serif      "'Crimson Pro', Georgia, serif"
    end

    switchable   [:system, :inter, :crimson, :jetbrains, :fira]

    sizes do
      xs         "0.75rem"
      sm         "0.875rem"
      base       "1rem"
      lg         "1.125rem"
      xl         "1.25rem"
      _2xl       "1.5rem"
      _3xl       "1.875rem"
      _4xl       "2.25rem"
    end

    weights do
      normal     400
      medium     500
      semibold   600
      bold       700
    end
  end

  # ── Spacing (Golden Ratio) ──────────────────────────

  spacing do
    system       :golden_ratio
    base         "8px"
    scale        [8, 13, 21, 34, 55, 89]

    tokens do
      _xs        "8px"     # base
      sm         "13px"    # base * phi^1
      md         "21px"    # base * phi^2
      lg         "34px"    # base * phi^3
      xl         "55px"    # base * phi^4
      _2xl       "89px"    # base * phi^5
    end
  end

  # ── Effects ─────────────────────────────────────────

  effects do
    borders do
      radius_sm  "4px"
      radius_md  "8px"
      radius_lg  "12px"
      width      "1px"
    end

    shadows do
      sm         "0 1px 2px rgba(0,0,0,0.05)"
      md         "0 4px 6px rgba(0,0,0,0.07)"
      lg         "0 10px 15px rgba(0,0,0,0.10)"
    end
  end

  # ── Preset Themes ───────────────────────────────────

  preset :classic,    bg: "#FDFBF7", text: "#1a1a1a", accent: "#2563EB"
  preset :blueprint,  bg: "#1e293b", text: "#e2e8f0", accent: "#38bdf8"
  preset :midnight,   bg: "#0f172a", text: "#f1f5f9", accent: "#818cf8"
  preset :paper,      bg: "#faf9f6", text: "#374151", accent: "#059669"
  preset :sepia,      bg: "#f5f0e8", text: "#44403c", accent: "#b45309"
  preset :terminal,   bg: "#0a0a0a", text: "#00ff41", accent: "#00ff41"
  preset :ocean,      bg: "#0c1222", text: "#a5b4fc", accent: "#6366f1"
  preset :forest,     bg: "#0f1a0f", text: "#86efac", accent: "#22c55e"
  preset :flexoki,    bg: "#FFFCF0", text: "#100F0F", accent: "#205EA6"

  depends_on    :tailwind,         for: :utility_classes
  depends_on    :css_variables,    for: :runtime_switching

  touches       :typewriter,       updates: :editor_colors
  touches       :toolbar,          updates: :toolbar_colors
  touches       :theme_selector,   updates: :theme_previews

  note "Golden-ratio spacing: 8 → 13 → 21 → 34 → 55 → 89 — each step is previous * 1.618"
  note "OKLCH for perceptual uniformity — colors that LOOK equally spaced ARE equally spaced"
  note "9 presets cover the spectrum: light(4), dark(4), special(1-Flexoki)"

  register!
end
