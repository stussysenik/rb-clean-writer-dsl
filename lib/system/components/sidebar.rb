# frozen_string_literal: true

# ─── Document Sidebar ─────────────────────────────────────
# "Projects, chapters, journals — the writing organizer"

class DocumentSidebar < CleanWriter::DSL::Component
  name          :document_sidebar
  purpose       "Hierarchical document organizer — projects contain chapters, plus a journal view"
  file          "src/components/DocumentSidebar/"

  depends_on    :supabase,             for: :document_storage
  depends_on    :local_storage,        for: :offline_fallback

  has_child     :project_tree,         purpose: "Tree view of projects → chapters"
  has_child     :journal_view,         purpose: "Chronological writing entries"
  has_child     :writing_log,          purpose: "Session history with word count deltas"

  prop          :is_open,              type: :boolean
  prop          :on_select,            type: :callback

  emits         :document_selected,    payload: :document_id
  emits         :project_created,      payload: :project_name

  ui_behavior do
    overflow      :scroll, container: ".sidebar-content"
    content_count :projects, min: 0, empty: "No projects — create one to organize your writing"
    interaction   :collapse_expand, :create, :rename, :delete
    rendering     :conditional, visible: "when sidebar toggle is active"
    touch_target  "44px", min: true
  end

  touches       :typewriter,           updates: :active_document
  touches       :toolbar,              updates: :document_title

  note "Sidebar syncs with Supabase when online, falls back to localStorage offline"
  note "The tree structure: Project → Chapter → Document"

  register!
end
