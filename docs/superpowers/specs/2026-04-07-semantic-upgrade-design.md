# Design: Semantic Upgrade — Clean Writer DSL as System Brain

## Context

rb-clean-writer-dsl is a Ruby DSL that maps the clean-writer React application (React 19 + Vite 6 SPA) into queryable Ruby classes. It currently has 25+ definitions across 9 types, 65 passing specs, a query engine, answer engine, dependency graph, and 5 CLI tools.

The DSL works but lacks depth. Declarations are mostly strings — purposes, notes, file paths. The answer engine uses regex pattern matching to classify questions. There's no semantic layer, no product roadmap awareness, no deployment knowledge, no knowledge capture from conversations.

**Goal**: Upgrade the DSL from an architecture map into a **system brain** — a living, queryable specification where every declaration is a rich data structure that four consumers can traverse:

1. **The user** — reads it like a product story
2. **LLMs** — pastes SYSTEM.rb.md for instant architectural understanding
3. **CLI** — `bin/ask`, `bin/roadmap`, `bin/deploy` for on-the-go queries
4. **Agents** — Claude Code reads definitions programmatically before writing code

**Canonical target**: React+Vite SPA (`stussysenik/clean-writer`) as production. Journal mode and roman mode from the Redwood rewrite (`stussysenik/redwood-rewrite-clean-writer`) are prescribed as aspirational features.

## Core Principle

**Hard-coded strings are documentation, not a DSL.** Every declaration resolves to a typed, traversable data structure. Agents and queries traverse objects with typed fields — they never parse prose.

```
BAD:  purpose "Forward-only text entry for creative momentum"
GOOD: purpose verb: :constrain, domain: :text_entry, philosophy: :forward_momentum
```

Where strings appear, they are searchable text indexed by the query engine — not the primary data. The primary data is always structured.

**Backwards compatibility**: Existing `purpose "Forward-only text entry"` string syntax continues to work and is stored as searchable text. The new structured `purpose verb: :constrain, domain: :text_entry` form is preferred for new definitions. Both forms coexist — the string populates `@purpose_text` (for query engine), the structured form populates `@purpose_data` (for programmatic traversal).

## Design Decisions

### D1: Semantic primitives on Base class

Every DSL definition gains four semantic methods that store structured data:

```ruby
# answers — keyed Q&A pairs stored as { pattern: String, response: Hash }
# The user provides these from real LLM conversations
answers do
  q "what happens when I type?",
    behavior: :append_only,
    actors: [:content_buffer, :cursor],
    constraint: :no_backspace,
    fallback: :strikethrough

  q "why no backspace?",
    philosophy: :forward_momentum,
    evidence: :user_productivity_increase,
    alternative: { name: :strikethrough, shortcut: "Mod+Shift+X", type: :visual_only }
end

# when_state — conditional behaviors as structured state objects
when_state :ime_composing do
  suppresses [:keyboard_events, :shortcut_handlers]
  reason :cjk_input_integrity
  affects [:typewriter, :toolbar, :keyboard_shortcuts]
  test_coverage "cypress/e2e/ime-composition.cy.ts"
end

when_state :empty_document do
  cursor position: { line: 1, col: 0 }
  placeholder :none
  ghost_cursor blink_rate: 530, unit: :ms
end

# prefer — design philosophy as ranked priorities
prefer do
  approach :append_only, over: :delete_and_replace, context: :mutations
  approach :local_first, over: :cloud_first, context: :persistence
  approach :visual_feedback, over: :silent_failure, context: :errors
end

# invariant — machine-checkable constraints
invariant do
  rule :content_length_monotonic,
    condition: "content.length >= previous_content.length",
    scope: :typewriter_mode,
    exception: :mode_switch
    
  rule :single_cursor,
    condition: "cursors.count == 1",
    scope: :all_modes
end
```

**Storage**: Each method populates arrays/hashes on the definition instance:
- `@answers` → `Array<Answer>` where `Answer` has `pattern`, `behavior`, `actors`, `constraints`, `fallback`
- `@states` → `Hash<Symbol, State>` where `State` has `suppresses`, `reason`, `affects`, `test_coverage`
- `@preferences` → `Array<Preference>` where `Preference` has `approach`, `over`, `context`
- `@invariants` → `Array<Invariant>` where `Invariant` has `rule`, `condition`, `scope`, `exception`

**Why**: The answer engine currently regex-matches questions against 8 patterns and generates answers by string-concatenating definition fields. With structured answers, the engine does word-overlap scoring against `Answer#pattern` and returns the structured `response` hash — agents get typed data, not prose.

**Alternative considered**: Free-form string answers (current approach). Rejected because agents can't traverse strings programmatically.

### D2: Feature as first-class DSL type

Features are product roadmap items with full lifecycle tracking:

```ruby
CleanWriter.feature :forward_only_writing do
  # Identity
  purpose verb: :constrain, domain: :text_entry
  origin :react_spa  # or :redwood_rewrite
  
  # Lifecycle
  stage :shipped  # :idea → :specced → :building → :shipped → :deprecated
  shipped_in "v1.0"
  
  # Impact matrix
  impact :high
  effort :low
  risk :low
  
  # Constraints as structured objects
  constraint :no_backspace do
    enforced_by :keydown_handler
    bypass :none
    test "cypress/e2e/typewriter-mode.cy.ts"
  end
  
  constraint :no_selection do
    enforced_by :selection_handler
    bypass :code_mode  # code mode allows selection
    test "cypress/e2e/selection.cy.ts"
  end
  
  # Relationships
  depends_on :typewriter_mode
  surfaces_in [:typewriter, :toolbar, :analysis_drawer]
  
  # User story as structured data
  user_story do
    actor :writer
    action :write_without_deleting
    outcome :focus_on_creation
    acceptance do
      criterion "Backspace key produces no effect in typewriter mode"
      criterion "Strikethrough available via Mod+Shift+X"
      criterion "Content length never decreases"
    end
  end
  
  # Rollout
  rollout audience: :all, flag: :none, percentage: 100
  
  # Validation
  validates_with "cypress/e2e/typewriter-mode.cy.ts"
end
```

**Storage**: `Feature` class with typed accessors:
- `@stage` → `Symbol` (enum: `:idea, :specced, :building, :shipped, :deprecated`)
- `@impact, @effort, @risk` → `Symbol` (enum: `:low, :medium, :high, :critical`)
- `@constraints` → `Array<FeatureConstraint>` with `enforced_by`, `bypass`, `test`
- `@user_stories` → `Array<UserStory>` with `actor`, `action`, `outcome`, `acceptance`
- `@rollout` → `Rollout` struct with `audience`, `flag`, `percentage`

**Queryable**: `CleanWriter.features.where(stage: :specced)` returns all planned features. `CleanWriter.features.where(impact: :high, effort: :low)` finds quick wins.

### D3: Store with typed schema and sync strategy

Stores represent data models with real schemas, not string descriptions:

```ruby
CleanWriter.store :document do
  purpose verb: :persist, domain: :user_content
  backend :local_storage, sync: :supabase
  
  schema do
    field :id,         type: :uuid,      primary_key: true, generated: :client
    field :title,      type: :string,    default: "Untitled", max_length: 255
    field :content,    type: :text,      default: ""
    field :mode,       type: :enum,      values: [:typewriter, :markdown, :code, :song], default: :typewriter
    field :word_count, type: :integer,   computed: true, source: :text_stats_service
    field :char_count, type: :integer,   computed: true, source: :text_stats_service
    field :created_at, type: :timestamp, generated: :auto
    field :updated_at, type: :timestamp, generated: :auto
    field :version,    type: :integer,   default: 1
    field :deleted_at, type: :timestamp, nullable: true  # soft delete
  end
  
  index :updated_at, order: :desc
  index [:mode, :updated_at], order: :desc
  
  mutations do
    action :create do
      fields [:title, :mode]
      side_effects [:set_created_at, :set_updated_at]
    end
    
    action :update do
      fields [:content, :title]
      debounce 500, unit: :ms
      side_effects [:increment_version, :set_updated_at, :recompute_stats]
      locking :optimistic, field: :version
    end
    
    action :delete do
      strategy :soft, field: :deleted_at
      side_effects [:set_deleted_at]
    end
  end
  
  sync_strategy do
    primary :local_storage
    secondary :supabase, when: :authenticated
    conflict :last_write_wins, version_field: :version
    offline_queue :indexed_db, max_pending: 100
  end
  
  feeds_into :toolbar, via: :word_count
  feeds_into :analysis_drawer, via: [:word_count, :char_count, :content]
end
```

**Storage**: `Store` class with:
- `@schema` → `Schema` with `Array<Field>`, each `Field` has `name`, `type`, `constraints` hash
- `@indexes` → `Array<Index>` with `fields`, `order`, `unique`
- `@mutations` → `Hash<Symbol, Mutation>` with `fields`, `debounce`, `side_effects`, `locking`
- `@sync_strategy` → `SyncStrategy` with `primary`, `secondary`, `conflict`, `offline_queue`

**Queryable**: `CleanWriter.stores.map(&:schema).flat_map(&:fields)` lists every field in the system. `CleanWriter.stores.select { |s| s.sync_strategy.conflict == :last_write_wins }` finds optimistic-locking stores.

### D4: Deployment as structured pipeline

```ruby
CleanWriter.deployment :production do
  purpose verb: :deliver, domain: :user_access
  provider :vercel
  
  pipeline do
    stage :lint do
      command "eslint ."
      parallel true
      timeout 2, unit: :min
      blocks :build
    end
    
    stage :typecheck do
      command "tsc --noEmit"
      parallel true
      timeout 3, unit: :min
      blocks :build
    end
    
    stage :test do
      command "cypress run"
      parallel true
      timeout 10, unit: :min
      blocks :deploy
    end
    
    stage :build do
      command "vite build"
      timeout 5, unit: :min
      blocked_by [:lint, :typecheck]
      blocks :deploy
      artifacts "dist/"
    end
    
    stage :deploy do
      provider :vercel
      branch :main
      auto true
      blocked_by [:build, :test]
    end
  end
  
  environment do
    var :VITE_SUPABASE_URL do
      required false
      secret false
      context :cloud_sync_endpoint
      example "https://xxx.supabase.co"
    end
    
    var :VITE_SUPABASE_ANON_KEY do
      required false
      secret true
      context :rls_public_key
      rotate_every 90, unit: :days
    end
  end
  
  services do
    service :vercel do
      role :hosting
      required true
      plan :hobby  # or :pro
      features [:edge_functions, :preview_deployments, :analytics]
    end
    
    service :supabase do
      role :backend
      required false
      features [:auth, :realtime_sync, :row_level_security, :writing_analytics]
      plan :free
      region "us-east-1"
    end
    
    service :google_fonts do
      role :typography
      required false
      cache_duration 1, unit: :year
      fonts [:inter, :crimson_pro, :jetbrains_mono, :fira_code, :caveat]
    end
  end
  
  pwa do
    manifest do
      name "Clean Writer"
      short_name "Writer"
      display :standalone
      orientation :portrait
      theme_color "#1a1a1a"
    end
    
    caching do
      strategy :cache_first, for: [:fonts, :static_assets]
      strategy :network_first, for: [:api, :sync]
      max_file_size 5, unit: :mb
      max_entries 10
    end
    
    offline do
      fallback :local_storage_service
      indicator :toolbar_badge
    end
  end
end
```

**Storage**: `Deployment` class with:
- `@pipeline` → `Pipeline` with `Array<Stage>`, each has `command`, `timeout`, `blocks`, `blocked_by`, `parallel`
- `@environment` → `Array<EnvVar>` with `name`, `required`, `secret`, `context`, `rotate_every`
- `@services` → `Array<ServiceDep>` with `role`, `required`, `plan`, `features`, `region`
- `@pwa` → `PWAConfig` with `manifest`, `caching`, `offline`

**Queryable**: `CleanWriter.deployment(:production).environment.select(&:secret)` lists secrets. `CleanWriter.deployment(:production).pipeline.critical_path` returns the longest dependency chain.

### D5: Insight and Decision as knowledge capture

```ruby
CleanWriter.insight :grapheme_counting do
  discovered date: "2024-12-15", during: :debugging
  
  problem do
    symptom "Emoji character counts are wrong"
    root_cause :utf16_code_units
    evidence "String.length('👨‍👩‍👧‍👦') returns 11, not 1"
  end
  
  truth do
    fact "JS String.length counts UTF-16 code units, not graphemes"
    implication "All character counting must use Intl.Segmenter"
    scope [:emoji, :cjk, :diacriticals, :combined_characters]
  end
  
  resolution do
    approach :intl_segmenter
    implemented_in :text_stats_service
    test "cypress/e2e/unicode-counting.cy.ts"
  end
  
  affects :text_stats_service, :toolbar, :word_count_display
  tags [:unicode, :emoji, :cjk, :counting, :intl]
end

CleanWriter.decision :nlp_library do
  date "2024-11-20"
  context :syntax_highlighting_engine
  
  chose do
    option :compromise_js
    version "14.14.0"
    weight 200, unit: :kb, metric: :gzipped_size
    latency :realtime, runs_in: :web_worker
    lookup :hash_map, complexity: "O(1)"
  end
  
  over do
    option :natural do
      rejected_because :no_browser_support
    end
    option :wink_nlp do
      rejected_because :larger_bundle
    end
    option :spacy_wasm do
      rejected_because :wasm_compilation_overhead
      note "More accurate but 2MB+ bundle and cold-start latency"
    end
  end
  
  tradeoff do
    gained [:small_bundle, :realtime_speed, :web_worker_compat]
    lost [:accuracy_on_edge_cases, :multilingual_support]
  end
  
  revisit_when do
    condition "Bundle size is no longer a constraint"
    condition "Accuracy complaints exceed 5% of feedback"
    condition "Multilingual support becomes a requirement"
  end
end
```

**Storage**: 
- `Insight` class: `@problem` → `Problem` struct, `@truth` → `Truth` struct, `@resolution` → `Resolution` struct
- `Decision` class: `@chose` → `Choice` struct, `@over` → `Array<RejectedOption>`, `@tradeoff` → `Tradeoff` struct, `@revisit_when` → `Array<Condition>`

**Queryable**: `CleanWriter.insights.tagged(:unicode)` finds all unicode-related discoveries. `CleanWriter.decisions.due_for_revisit` checks conditions against current state.

### D6: Concern as composable behavior graph

```ruby
CleanWriter.concern :harmonica_behavior do
  purpose verb: :provide, domain: :gesture_interaction
  
  applies_to [:unified_syntax_panel, :analysis_drawer]
  
  interface do
    input :drag_y, type: :float, unit: :px
    input :velocity, type: :float, unit: :px_per_ms
    output :current_stage, type: :integer, range: 1..3
    output :panel_height, type: :float, unit: :px
    callback :on_stage_change, args: [:from_stage, :to_stage]
  end
  
  stages do
    stage 1, threshold: 40,  unit: :px, label: :peek
    stage 2, threshold: 120, unit: :px, label: :half
    stage 3, threshold: 220, unit: :px, label: :full
  end
  
  physics do
    spring_back easing: :gsap_spring, duration: 300, unit: :ms
    snap_threshold 20, unit: :px  # snaps to nearest stage within this range
    momentum decay: 0.95, min_velocity: 0.1
  end
  
  accessibility do
    reduced_motion alternative: :tap_toggle, stages: [1, 3]
    touch_target size: 44, unit: :px, standard: :wcag_258
    haptic :on_stage_transition, intensity: :medium
    keyboard do
      expand "ArrowDown"
      collapse "ArrowUp"
      cycle "Space"
    end
  end
  
  depends_on :gsap, version: "3.14.2", for: :spring_animation
end
```

**Storage**: `Concern` class with:
- `@interface` → `Interface` with `inputs`, `outputs`, `callbacks` (each typed)
- `@stages` → `Array<GestureStage>` with `threshold`, `unit`, `label`
- `@physics` → `Physics` struct with `spring_back`, `snap_threshold`, `momentum`
- `@accessibility` → `AccessibilityConfig` with `reduced_motion`, `touch_target`, `haptic`, `keyboard`

### D7: State machine as nested structured type

Any definition can declare a state machine:

```ruby
CleanWriter.component :typewriter do
  state_machine do
    initial :idle
    
    state :idle do
      on :focus, to: :ready
      on :content_loaded, to: :ready
    end
    
    state :ready do
      on :keydown, to: :typing, guard: :not_ime_composing
      on :composition_start, to: :composing
      on :blur, to: :idle
    end
    
    state :typing do
      on :keydown, to: :typing
      on :composition_start, to: :composing
      on :pause, to: :ready, after: 2000, unit: :ms
      on :blur, to: :idle
      entry_action :start_stats_timer
      exit_action :flush_stats
    end
    
    state :composing do
      on :composition_end, to: :typing
      on :composition_cancel, to: :ready
      suppresses [:shortcut_handlers, :syntax_worker_dispatch]
    end
  end
end
```

**Storage**: `StateMachine` with:
- `@initial` → `Symbol`
- `@states` → `Hash<Symbol, MachineState>` with `transitions`, `entry_action`, `exit_action`, `suppresses`
- Each transition: `Transition` with `event`, `to`, `guard`, `after`

**Queryable**: `typewriter.state_machine.states[:composing].suppresses` → `[:shortcut_handlers, :syntax_worker_dispatch]`. `typewriter.state_machine.transitions_from(:ready)` → all possible transitions.

### D8: Metrics as structured tracking declarations

```ruby
CleanWriter.mode :typewriter do
  metrics do
    counter :words_written do
      incremented_on :word_boundary_crossed
      reset :per_session
      surfaces_in :toolbar
    end
    
    duration :session_length do
      starts_on :first_keystroke
      ends_on :blur_or_timeout
      timeout 5, unit: :min
      surfaces_in :analysis_drawer
    end
    
    gauge :words_per_minute do
      formula "words_written / session_length_minutes"
      sample_rate 5, unit: :seconds
      surfaces_in :toolbar
    end
    
    ratio :strikethrough_rate do
      numerator :strikethrough_count
      denominator :total_words
      format :percentage
      surfaces_in :analysis_drawer
    end
  end
end
```

**Storage**: `Metrics` with `Array<Metric>`, each subtyped:
- `Counter`: `incremented_on`, `reset`, `surfaces_in`
- `Duration`: `starts_on`, `ends_on`, `timeout`
- `Gauge`: `formula`, `sample_rate`
- `Ratio`: `numerator`, `denominator`, `format`

### D9: Answer engine upgrade

Current engine: 8 regex patterns → string concatenation.

Upgraded engine scoring (deterministic, no ML):

```
Score = Σ weights:
  answer.pattern word overlap    × 10  (highest — user-provided Q&A)
  state.name exact match         × 8
  feature.purpose field match    × 7
  invariant.rule name match      × 6
  decision.context match         × 5
  insight.tags match             × 5
  preference.context match       × 4
  name/purpose match             × 3   (existing behavior)
  note/searchable_text match     × 1   (existing behavior)
```

Returns structured response:

```ruby
{
  type: :how_does,                        # question classification
  answer: {                               # structured, not a string
    primary: <Answer object>,             # best matching answer
    states: [<State>, ...],               # relevant state behaviors
    invariants: [<Invariant>, ...],        # applicable constraints
    features: [<Feature>, ...],           # related features
    decisions: [<Decision>, ...],         # relevant architectural choices
    insights: [<Insight>, ...],           # discovered truths
  },
  sources: [:typewriter, :text_stats_service],
  confidence: 0.87,                       # normalized score
  formatted: "..."                        # human-readable rendering
}
```

### D10: SYSTEM.rb.md auto-generation

`bin/story` traverses the registry and generates a single markdown file:

```
SYSTEM.rb.md structure:
  1. Project identity (from project.md)
  2. Architecture overview (from system definition)
  3. For each mode: purpose, features, state machine, constraints, metrics
  4. For each component: purpose, interface, children, accessibility
  5. For each service: purpose, runtime, dependencies, output format
  6. For each store: schema table, mutations, sync strategy
  7. Design system: tokens, typography, spacing, presets
  8. Motion system: timing, easing, animations, kill switches
  9. Deployment: pipeline DAG, env vars, services, PWA config
  10. Decisions log: chose/over/tradeoff/revisit
  11. Insights log: problem/truth/resolution
  12. Roadmap: features by stage
  13. Dependency graph: mermaid diagram
```

One file. One paste. Complete system understanding.

### D11: Verification layer

`bin/verify` checks DSL against reality:

```ruby
Verifier checks:
  - file_existence:    every `file "path"` exists in clean-writer repo
  - dependency_valid:  every `depends_on :x` references a registered definition
  - test_existence:    every `validates_with "path"` exists
  - schema_drift:      store field types match TypeScript interfaces
  - feature_coverage:  every :shipped feature has validates_with
  - invariant_check:   no circular dependencies in state machines
  - env_var_check:     deployment env vars match .env.example
```

Reports as structured diff:

```
DRIFT REPORT:
  ✓ 42 files verified
  ✗ 2 files missing:
    - src/hooks/useRomanMode.ts (declared in roman_mode, stage: :specced — OK, aspirational)
    - src/services/phonemeService.ts (declared in phoneme_service, stage: :specced — OK, aspirational)
  ⚠ 1 schema drift:
    - document.mode enum: DSL has [:typewriter, :markdown, :code, :song]
      but TypeScript has [:typewriter, :markdown, :code, :song, :focus]
```

## New DSL Types Summary

| Type | Class | Storage | Key Accessors |
|------|-------|---------|---------------|
| feature | `Feature < Base` | `@constraints, @user_stories, @rollout` | `stage`, `impact`, `effort`, `surfaces_in` |
| store | `Store < Base` (upgraded) | `@schema, @mutations, @sync_strategy, @indexes` | `fields`, `mutations`, `sync`, `feeds_into` |
| deployment | `Deployment < Base` | `@pipeline, @environment, @services, @pwa` | `stages`, `env_vars`, `critical_path` |
| concern | `Concern < Base` (upgraded) | `@interface, @stages, @physics, @accessibility` | `applies_to`, `inputs`, `outputs` |
| insight | `Insight < Base` | `@problem, @truth, @resolution` | `tags`, `affects`, `discovered` |
| decision | `Decision < Base` | `@chose, @over, @tradeoff, @revisit_when` | `date`, `context`, `due_for_revisit?` |

## Semantic primitives on all types

| Primitive | Storage | Purpose |
|-----------|---------|---------|
| `answers` | `Array<Answer>` | User-provided Q&A from real conversations |
| `when_state` | `Hash<Symbol, State>` | Conditional behaviors keyed by state |
| `prefer` | `Array<Preference>` | Ranked design philosophies |
| `invariant` | `Array<Invariant>` | Machine-checkable constraints |
| `state_machine` | `StateMachine` | States + transitions + guards |
| `metrics` | `Array<Metric>` | Counters, durations, gauges, ratios |

## New CLI Tools

| Tool | Purpose | Output |
|------|---------|--------|
| `bin/story` | Generate SYSTEM.rb.md from all definitions | Markdown file |
| `bin/verify` | Check DSL against clean-writer codebase | Drift report |
| `bin/roadmap` | Features grouped by stage | Structured list |
| `bin/deploy` | Deployment checklist from definition | Checklist |
| `bin/decisions` | Architectural decisions with revisit status | Decision log |

Existing tools (`ask`, `query`, `blast_radius`, `graph`, `repl`) upgraded to use semantic layer.

## OpenSpec Structure

```
openspec/
├── config.yaml              # Schema rules, verification config
├── project.md               # Canonical project context
├── specs/
│   └── SYSTEM.rb.md         # Auto-generated narrative (bin/story)
└── changes/
    └── semantic-upgrade/
        ├── .openspec.yaml
        ├── proposal.md
        ├── design.md
        └── tasks.md
```

## Risks

| Risk | Mitigation |
|------|-----------|
| Retrofitting 25+ definitions with semantic layer is tedious | Do it incrementally — add semantic primitives to Base first, then populate definitions one by one |
| Rich data structures make the DSL verbose | BlockCapture + method_missing keep syntax clean; verbosity is in the stored objects, not the declarations |
| SYSTEM.rb.md gets stale | `bin/verify` includes staleness check; `bin/story` is idempotent and fast |
| Answer engine scoring weights need tuning | Start with weights from design, tune based on real queries from user |
| Store schemas may drift from TypeScript | `bin/verify` catches drift; run in CI or as pre-commit hook |

## Non-Goals

- No external dependencies (stays pure Ruby + RSpec)
- No actual code generation (DSL is specification, not scaffold)
- No ML/vector similarity (deterministic word-overlap scoring only)
- No web UI (CLI only — the user specified this)
- No import/parsing of clean-writer TypeScript (verification compares, never imports)

## Acceptance Criteria

- [ ] All 65 existing specs still pass (zero regression)
- [ ] 6 new DSL types implemented with structured storage
- [ ] 4 semantic primitives available on every definition
- [ ] State machine and metrics nestable on any definition
- [ ] Answer engine uses structured answers with confidence scoring
- [ ] 5 new CLI tools functional
- [ ] `bin/story` generates valid SYSTEM.rb.md
- [ ] `bin/verify` runs against clean-writer codebase
- [ ] OpenSpec directory upgraded with config.yaml, project.md, changes/ workflow
- [ ] All new code has RSpec coverage
