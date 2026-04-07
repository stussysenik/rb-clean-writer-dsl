# frozen_string_literal: true

# ─── Analysis Drawer ──────────────────────────────────────
# "The deep stats panel — pull to reveal"

class AnalysisDrawer < CleanWriter::DSL::Component
  name          :analysis_drawer
  purpose       "Content analysis panel with text stats, rhyme maps, and syntax breakdowns"
  file          "src/components/AnalysisDrawer.tsx"

  depends_on    :text_stats_service,     for: :detailed_statistics
  depends_on    :song_analysis_service,  for: :rhyme_visualization
  depends_on    :syntax_worker,          for: :parts_of_speech_breakdown

  has_child     :stats_panel,            purpose: "Words, characters, paragraphs, reading time"
  has_child     :syntax_breakdown,       purpose: "Parts of speech distribution chart"
  has_child     :rhyme_map,              purpose: "Visual rhyme scheme (song mode only)"

  ui_behavior do
    gesture      :harmonica, stages: [
      { threshold: "40px",  reveals: :summary_stats },
      { threshold: "120px", reveals: :full_breakdown },
      { threshold: "220px", reveals: :visualizations }
    ]
    overflow      :scroll, container: ".analysis-content"
    rendering     :mode_dependent  # different panels per writing mode
    touch_target  "44px", haptic: "50ms"
  end

  touches       :toolbar,               updates: :analysis_indicator

  note "The harmonica gesture (3-stage drag) is the signature mobile interaction pattern"
  note "In song mode, this is where the rhyme scheme visualization lives"

  register!
end
