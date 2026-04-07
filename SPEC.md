# Spec: rb-clean-writer-dsl

## Objective

A Ruby DSL that maps the **clean-writer** application's entire architecture into a human-readable, machine-queryable specification. An agent reads this DSL and instantly knows:

- Every component, what it owns, what it depends on
- Every service, what it processes, what data flows through it
- Every writing mode, its rules, constraints, and UI behavior
- Every theme token, spacing value, and typography decision
- What breaks when you touch something (blast radius)
- What handles a given concern (semantic query)

The DSL is both **documentation you can read** and **a program you can run**.

### Who is this for?

1. **Agents** — read the DSL, understand the system, build correctly the first time
2. **Humans** — read the DSL like prose, see all moving parts and connections
3. **CI/CD** — verify the DSL matches the actual codebase (design system verification)

### What is clean-writer?

A distraction-free writing application (React 19 + TypeScript + Vite) with:
- 4 writing modes: Typewriter (forward-only), Markdown, Code (200+ languages via Shiki), Song (syllable/rhyme via CMU)
- 9 preset themes + custom colors (OKLCH, golden-ratio spacing)
- Real-time NLP syntax highlighting (Compromise.js in Web Workers)
- PWA with offline-first localStorage + Supabase backend
- Mobile-first: harmonica gestures, drag-to-trash, 44px touch targets
- 175 tests (164 Cypress + 11 Playwright)

## Tech Stack

- **Language:** Ruby 3.2+
- **Testing:** RSpec
- **No runtime dependencies** — pure Ruby metaprogramming
- **Output formats:** Terminal (CLI), JSON, Mermaid diagrams

## Commands

```
Build:    ruby -Ilib -e "require 'clean_writer'; CleanWriter.load_system"
Test:     bundle exec rspec
Console:  ruby -Ilib -e "require 'clean_writer'; binding.irb"
Query:    ruby -Ilib bin/query "what handles rhyme detection?"
Blast:    ruby -Ilib bin/blast_radius "ThemeCustomizer"
Graph:    ruby -Ilib bin/graph --format mermaid
```

## Project Structure

```
rb-clean-writer-dsl/
├── SPEC.md                    # This file
├── Gemfile                    # RSpec only
├── Rakefile                   # test, console, query tasks
├── bin/
│   ├── query                  # Semantic query CLI
│   ├── blast_radius           # Dependency blast radius CLI
│   └── graph                  # Mermaid/ASCII graph CLI
├── lib/
│   ├── clean_writer.rb        # Entry point, autoloads everything
│   ├── clean_writer/
│   │   ├── dsl/
│   │   │   ├── system.rb      # Top-level system definition
│   │   │   ├── component.rb   # UI component DSL
│   │   │   ├── service.rb     # Service/worker DSL
│   │   │   ├── store.rb       # Data store DSL
│   │   │   ├── mode.rb        # Writing mode DSL
│   │   │   ├── theme.rb       # Theme/design token DSL
│   │   │   ├── motion.rb      # Animation/transition DSL
│   │   │   ├── layout.rb      # Layout/responsive DSL
│   │   │   ├── concern.rb     # Shared behavior modules
│   │   │   └── ui_behavior.rb # Overflow, content count, empty state
│   │   ├── registry.rb        # Global registry of all definitions
│   │   ├── query_engine.rb    # Semantic query resolution
│   │   ├── graph.rb           # Dependency graph traversal
│   │   └── formatters/
│   │       ├── terminal.rb    # CLI output
│   │       ├── json.rb        # JSON export
│   │       └── mermaid.rb     # Mermaid diagram generation
│   └── system/                # THE ACTUAL DSL DEFINITIONS
│       ├── clean_writer.rb    # System root
│       ├── modes/
│       │   ├── typewriter.rb  # Typewriter mode
│       │   ├── markdown.rb    # Markdown mode
│       │   ├── code.rb        # Code mode
│       │   └── song.rb        # Song mode
│       ├── themes/
│       │   └── design_system.rb # Colors, typography, spacing, effects
│       ├── components/
│       │   ├── editor.rb      # Typewriter, UnifiedSyntaxPanel
│       │   ├── themes.rb      # ThemeCustomizer, ThemeSelector
│       │   ├── sidebar.rb     # DocumentSidebar
│       │   ├── toolbar.rb     # Toolbar, word count
│       │   ├── analysis.rb    # AnalysisDrawer
│       │   └── mobile.rb      # Harmonica, drag-to-trash
│       ├── services/
│       │   ├── syntax.rb      # syntaxWorker, localSyntaxService
│       │   ├── song_analysis.rb # CMU dictionary, rhyme, syllable
│       │   ├── text_stats.rb  # Character/word counting
│       │   └── persistence.rb # localStorage, Supabase
│       ├── motion/
│       │   └── motion.rb      # Transitions, gestures, animation
│       └── layout/
│           └── layout.rb      # Responsive, PWA, touch targets
├── spec/
│   ├── spec_helper.rb
│   ├── dsl/
│   │   ├── system_spec.rb
│   │   ├── component_spec.rb
│   │   └── mode_spec.rb
│   ├── query_engine_spec.rb
│   └── graph_spec.rb
└── tasks/
    └── lessons.md
```

## Code Style

```ruby
# Every DSL block reads like English prose — verbs, not config
class Typewriter < CleanWriter::DSL::Mode
  mode_type     :typewriter
  purpose       "Forward-only text entry for uninterrupted flow"

  depends_on    :text_stats_service,  for: :character_counting
  depends_on    :syntax_worker,       for: :real_time_highlighting

  constraint :no_backspace do
    disables   [:Backspace, :Delete]
    reason     "Forces forward momentum — write, don't edit"
  end

  ui_behavior do
    overflow     :scroll, container: ".typewriter-input"
    input        :append_only
    cursor       :end_of_text, always: true
    selection    :disabled   # can't select = can't delete
  end

  touches       :toolbar,    updates: [:word_count, :char_count]
  touches       :syntax_panel, updates: :highlighting

  note "The soul of clean-writer — everything else is a layer on top of this"
end
```

Key conventions:
- **snake_case** for methods and variables
- **CamelCase** for classes
- **Symbols** for enum-like values (`:typewriter`, `:scroll`, `:append_only`)
- **Blocks** for nested declarations (`ui_behavior do ... end`)
- **`note`** for human-readable context that doesn't affect queries
- **No string interpolation in declarations** — everything is symbols or literals

## Testing Strategy

- **Framework:** RSpec 3.x
- **Location:** `spec/`
- **Coverage:** All DSL primitives load and register, queries resolve, graphs traverse
- **Test levels:**
  - Unit: each DSL class (Mode, Component, Service, Store) registers correctly
  - Integration: full system loads, cross-references resolve
  - Query: semantic queries return correct results
  - Graph: blast_radius returns correct dependency chains

## Boundaries

### Always
- Every DSL declaration maps to a real file/component in clean-writer
- Run `bundle exec rspec` before any commit
- Keep the DSL readable as English prose
- Include `note` strings for non-obvious decisions

### Ask First
- Adding new DSL primitives (new top-level types beyond Mode/Component/Service/Store)
- Changing the query engine's matching algorithm
- Adding external dependencies

### Never
- Add runtime behavior (this is a specification, not an application)
- Import clean-writer's actual code
- Generate code from the DSL (read-only specification)

## Success Criteria

1. `ruby -Ilib -e "require 'clean_writer'; CleanWriter.load_system"` loads without error
2. `CleanWriter.query("what handles rhyme detection?")` returns SongAnalysisService
3. `CleanWriter.blast_radius("ThemeCustomizer")` returns all components/services affected
4. `CleanWriter.graph.to_mermaid` produces a valid Mermaid diagram
5. Every component in clean-writer's `/src/components/` has a DSL counterpart
6. Every service in clean-writer's `/src/services/` has a DSL counterpart
7. All 4 writing modes are fully specified with constraints and UI behavior
8. The design system tokens match clean-writer's actual values
9. `bundle exec rspec` passes with 0 failures

## Open Questions

None — the conversation history provides complete requirements. The DSL vocabulary is established from the portfolio-forever precedent.
