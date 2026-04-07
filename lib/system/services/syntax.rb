# frozen_string_literal: true

# ─── Syntax Services ─────────────────────────────────────
# "The brains behind every highlighted word"

class SyntaxWorker < CleanWriter::DSL::Service
  name          :syntax_worker
  purpose       "Web Worker for O(1) parts-of-speech classification — runs NLP off the main thread"
  file          "src/services/syntaxWorker.ts"

  runs_in       :web_worker

  uses          :compromise, version: "14.14.0", for: "NLP word classification"

  input         :raw_text,       type: :string
  output        :classified_tokens, type: :array, contains: [:word, :part_of_speech, :position]

  processes     :text, into: :classified_parts_of_speech

  feature :parts_of_speech do
    categories [:noun, :verb, :adjective, :adverb, :pronoun, :preposition,
                :conjunction, :interjection, :determiner]
    lookup     :hash_map  # O(1) per word
  end

  feature :pattern_detection do
    detects    [:urls, :numbers, :hashtags, :mentions]
    mechanism  :regex
  end

  depends_on    :compromise,       for: :nlp_classification

  touches       :typewriter,       updates: :syntax_coloring
  touches       :syntax_panel,     updates: :part_of_speech_counts

  note "Runs in a Web Worker so NLP never blocks the UI thread"
  note "O(1) lookup via pre-built hash map — not re-parsing on every keystroke"

  register!
end

class LocalSyntaxService < CleanWriter::DSL::Service
  name          :local_syntax_service
  purpose       "Markdown parsing and inline syntax detection for the editor"
  file          "src/services/localSyntaxService.ts"

  runs_in       :main_thread

  input         :text,            type: :string
  output        :syntax_tokens,   type: :array, contains: [:token, :type, :range]

  processes     :markdown_text, into: :highlighted_tokens

  feature :markdown_parsing do
    detects    [:headings, :bold, :italic, :code, :links, :lists, :blockquotes,
                :strikethrough, :checkboxes, :fenced_code_blocks]
    mechanism  :regex_patterns
  end

  depends_on    :syntax_worker,    for: :parts_of_speech_overlay

  touches       :typewriter,       updates: :inline_highlighting
  touches       :preview_pane,     updates: :rendered_preview

  note "This handles markdown syntax coloring — the syntax_worker handles NLP word classification"
  note "They layer together: markdown structure + parts-of-speech = full highlighting"

  register!
end
