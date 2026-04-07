# frozen_string_literal: true

# ─── Song Analysis Service ────────────────────────────────
# "Phonemes, syllables, rhymes — the musical brain"

class SongAnalysisService < CleanWriter::DSL::Service
  name          :song_analysis_service
  purpose       "Syllable counting and rhyme scheme detection using CMU Pronouncing Dictionary"
  file          "src/services/songAnalysisService.ts"

  runs_in       :main_thread

  uses          :cmu_dictionary, for: "Phoneme lookup for ~134K English words"

  input         :lyrics_text,    type: :string
  output        :song_analysis,  type: :object, contains: [:syllable_counts, :rhyme_scheme, :rhyme_groups]

  processes     :lyrics, into: :phonetic_analysis

  feature :syllable_counting do
    source      :cmu_phonemes    # count vowel phonemes = syllable count
    fallback    :vowel_heuristic # for words not in CMU dict
    granularity :per_line
    output      :integer_per_line
  end

  feature :rhyme_detection do
    algorithm   "Compare final 1-3 phonemes of last word per line"
    grouping    :color_coded     # rhyming lines share colors
    patterns    [:couplet, :alternate, :enclosed, :free]  # AABB, ABAB, ABBA, etc.
    output      :rhyme_map
  end

  depends_on    :cmu_dictionary,     for: :phoneme_lookup

  touches       :song_mode,          updates: [:syllable_bars, :rhyme_colors]
  touches       :analysis_drawer,    updates: :rhyme_visualization

  note "CMU dict maps words → phoneme sequences (e.g., 'HELLO' → 'HH AH0 L OW1')"
  note "Vowel phonemes with stress markers (0/1/2) determine syllable count"
  note "This is the most unique service in clean-writer — no other writing app does this"

  register!
end
