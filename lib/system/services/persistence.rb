# frozen_string_literal: true

# ─── Persistence Services ────────────────────────────────
# "Offline first, cloud second — never lose a word"

class LocalStorageService < CleanWriter::DSL::Service
  name          :local_storage
  purpose       "Offline-first document persistence — saves every change to localStorage"
  file          "src/App.tsx"

  runs_in       :main_thread

  input         :document_state, type: :object
  output        :persisted,      type: :boolean

  processes     :document, into: :local_storage_entry

  feature :auto_save do
    trigger    :on_change
    debounce   "500ms"
    storage    "localStorage"
    key        "clean-writer-document"
  end

  feature :recovery do
    mechanism  "Load from localStorage on app mount"
    fallback   "Empty document if nothing saved"
  end

  touches       :typewriter,       updates: :save_indicator

  note "localStorage is the primary persistence — Supabase is the sync layer"
  note "PWA service worker caches the app shell for full offline support"

  register!
end

class SupabaseService < CleanWriter::DSL::Service
  name          :supabase
  purpose       "Cloud backend — document storage, projects, chapters, writing sessions with RLS"
  file          "src/App.tsx"

  runs_in       :main_thread

  uses          :supabase_js, version: "2.101.0", for: "PostgreSQL client with real-time subscriptions"

  input         :document,       type: :object
  output        :synced,         type: :boolean

  processes     :documents, into: :cloud_storage

  feature :document_sidebar do
    organizes  [:projects, :chapters, :journals]
    tree       :hierarchical
    component  "DocumentSidebar"
  end

  feature :writing_sessions do
    tracks     [:start_time, :end_time, :word_count_delta, :duration]
    purpose    "Analytics on writing habits"
  end

  feature :row_level_security do
    policy     "Users can only read/write their own documents"
    mechanism  :rls_policies
  end

  depends_on    :local_storage,    for: :offline_fallback

  touches       :document_sidebar, updates: :project_tree
  touches       :toolbar,          updates: :sync_status

  note "Supabase sync is optional — the app works fully offline via localStorage"
  note "RLS ensures multi-user safety without application-level auth checks"

  register!
end
