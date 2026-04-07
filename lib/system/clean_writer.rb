# frozen_string_literal: true

# ─── The System ───────────────────────────────────────────
# clean-writer: React 19 + TypeScript + Vite + Supabase
# "A distraction-free writing app — typewrite, highlight, analyze, compose"

class CleanWriterSystem < CleanWriter::DSL::System
  name          :clean_writer
  purpose       "Distraction-free writing with real-time NLP analysis, multiple modes, and offline persistence"
  file          "src/App.tsx"

  has_mode      :typewriter
  has_mode      :markdown
  has_mode      :code
  has_mode      :song

  integrates_with :supabase,     for: "PostgreSQL backend with RLS, document storage, writing sessions"
  integrates_with :shiki,        for: "200+ language syntax highlighting in code mode"
  integrates_with :compromise,   for: "NLP parts-of-speech classification in web worker"
  integrates_with :cmu_dict,     for: "CMU Pronouncing Dictionary for rhyme/syllable detection"
  integrates_with :gsap,         for: "Animation library for UI transitions"
  integrates_with :dnd_kit,      for: "Drag-and-drop for theme reordering and trash"
  integrates_with :tanstack,     for: "Keyboard shortcut management via @tanstack/react-hotkeys"
  integrates_with :tailwind,     for: "Utility-first CSS with golden-ratio spacing scale"

  deploys_to    :vercel,         adapter: :static
  builds_with   :vite,           version: "6.2.0"
  tests_with    :cypress,        count: 164
  tests_with    :playwright,     count: 11

  depends_on    :local_storage,  for: "Offline-first document persistence"
  depends_on    :service_worker, for: "PWA caching and offline support"

  note "The app is a PWA — installable on iOS/Android with offline-first localStorage fallback"
  note "Main App.tsx is 54KB — the monolith component orchestrating all modes and panels"

  register!
end
