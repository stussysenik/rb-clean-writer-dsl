# frozen_string_literal: true

# ─── Song Mode ────────────────────────────────────────────
# "Write lyrics — syllable counting, rhyme detection, phonetic analysis"

class SongMode < CleanWriter::DSL::Mode
  name          :song
  mode_type     :song
  purpose       "Lyric writing with per-line syllable counting and rhyme scheme detection via CMU dictionary"
  file          "src/services/songAnalysisService.ts"

  depends_on    :song_analysis_service, for: [:syllable_counting, :rhyme_detection]
  depends_on    :cmu_dictionary,        for: :phonetic_lookup
  depends_on    :text_stats_service,    for: :word_counting

  feature :syllable_counting do
    granularity :per_line
    display     :density_bar  # visual bar showing syllable density per line
    source      :cmu_dictionary
    fallback    :heuristic    # vowel-counting fallback for unknown words
  end

  feature :rhyme_detection do
    source      :cmu_dictionary
    matching    :last_syllable_phonemes  # compares final phoneme sequences
    display     :color_coded_scheme      # lines that rhyme share a color
    visualization :rhyme_map             # visual pattern showing AABB, ABAB, etc.
  end

  feature :hashtag_tracking do
    syntax      "#tag"
    display     :emoji_badge
  end

  supports     :per_line_analysis
  supports     :rhyme_visualization
  supports     :syllable_density

  ui_behavior do
    overflow     :scroll, container: ".song-editor"
    content_count :lines, min: 0, renders: :annotated_lines
    empty_state   "Write your first line..."
    annotation   :right_margin, shows: [:syllable_count, :rhyme_label]
  end

  touches       :toolbar,           updates: [:word_count, :line_count]
  touches       :analysis_drawer,   updates: [:rhyme_scheme, :syllable_map]

  note "CMU Pronouncing Dictionary provides phoneme sequences for ~134K English words"
  note "Song mode is what makes clean-writer unique — no other writing app does per-line phonetic analysis"

  register!
end
