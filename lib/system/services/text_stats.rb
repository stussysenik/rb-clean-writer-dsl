# frozen_string_literal: true

# ─── Text Stats Service ──────────────────────────────────
# "Count everything — but count it right"

class TextStatsService < CleanWriter::DSL::Service
  name          :text_stats_service
  purpose       "Unicode-aware character, word, and line counting with CJK grapheme support"
  file          "src/services/textStatsService.ts"

  runs_in       :main_thread

  input         :text,           type: :string
  output        :stats,          type: :object, contains: [:characters, :words, :lines, :paragraphs]

  processes     :text, into: :writing_statistics

  feature :grapheme_counting do
    mechanism   "Intl.Segmenter"
    handles     [:emoji, :combined_characters, :cjk_ideographs, :diacriticals]
    note        "A 👨‍👩‍👧‍👦 is 1 character, not 7"
  end

  feature :cjk_word_segmentation do
    mechanism   "Intl.Segmenter with granularity: 'word'"
    languages   [:chinese, :japanese, :korean]
    note        "CJK has no spaces — requires linguistic segmentation"
  end

  feature :reading_time do
    wpm         200  # average reading speed
    calculation "words / wpm → minutes"
  end

  depends_on    :intl_segmenter,   for: :unicode_segmentation

  touches       :toolbar,          updates: [:word_count, :char_count, :reading_time]
  touches       :analysis_drawer,  updates: :detailed_stats

  note "Uses Intl.Segmenter for correct Unicode grapheme counting — not .length"
  note "CJK-aware: Chinese/Japanese/Korean text gets proper word boundaries"

  register!
end
