# frozen_string_literal: true

# ─── Layout & Responsive Design ──────────────────────────
# "Mobile-first, touch-first, offline-first"

class ResponsiveLayout < CleanWriter::DSL::Layout
  name          :responsive_layout
  purpose       "Responsive layout system with mobile-first breakpoints and PWA support"
  file          "src/App.tsx"

  # ── Breakpoints ────────────────────────────────────

  breakpoint :mobile,    max: 640,   columns: 1, padding: "16px"
  breakpoint :tablet,    max: 1024,  columns: 1, padding: "24px"
  breakpoint :desktop,   max: 1440,  columns: 1, padding: "48px"  # single-column writing
  breakpoint :wide,      above: 1440, columns: 1, padding: "64px", max_width: "800px"

  # ── Container ──────────────────────────────────────

  container(
    max_width:  "800px",   # optimal line length for reading
    margin:     "0 auto",
    padding:    "var(--space-md)"
  )

  # ── PWA Configuration ──────────────────────────────

  pwa do
    service_worker  :auto_register
    offline_mode    :full   # works completely offline
    caching         :cache_first, for: :google_fonts, max_age: "1 year"
    cache_limits    max_file: "5MB", max_entries: 10
    ios_meta        true   # apple-mobile-web-app-capable
    installable     true   # manifest.json with icons
  end

  # ── Touch Targets ──────────────────────────────────

  ui_behavior do
    touch_target  "44px", minimum: true, per: "WCAG 2.5.8"
    overflow      :scroll, smooth: true
    rendering     :single_column  # writing is always single-column
    accessibility :focus_visible, style: "2px solid var(--color-accent)"
  end

  depends_on    :tailwind,           for: :responsive_utilities
  depends_on    :service_worker,     for: :offline_caching

  touches       :typewriter,         updates: :editor_width
  touches       :toolbar,            updates: :toolbar_layout
  touches       :syntax_panel,       updates: :panel_position

  note "Writing is always single-column — the layout adapts padding, not column count"
  note "800px max-width = ~65 characters per line, optimal for reading comprehension"
  note "PWA: service worker caches app shell, localStorage caches content"

  register!
end

class KeyboardShortcuts < CleanWriter::DSL::Layout
  name          :keyboard_shortcuts
  purpose       "Global keyboard shortcut system via @tanstack/react-hotkeys"
  file          "src/App.tsx"

  depends_on    :tanstack_hotkeys,   for: :shortcut_management

  ui_behavior do
    interaction  :keyboard
  end

  note "All keyboard shortcuts are managed by @tanstack/react-hotkeys v0.4.0"
  note "IME composition events (CJK input) are handled to prevent shortcut conflicts"
  note "22+ Cypress specs validate keyboard input behavior"

  register!
end
