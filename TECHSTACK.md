# Tech Stack

## Why Ruby

Ruby's metaprogramming makes it the best language for internal DSLs. `method_missing`, open classes, and blocks let you write declarations that read like English prose without a parser, compiler, or preprocessing step.

```ruby
# This is valid Ruby — no custom parser needed
constraint :no_backspace do
  disables [:Backspace, :Delete]
  reason "Forces forward momentum — write, don't edit"
end
```

Other languages can do this, but with more ceremony. Python needs decorators or dict literals. TypeScript needs object shapes. YAML/JSON are static — you can't compute dependencies or run queries against config files.

Ruby gives us a specification that is simultaneously:
- **Human-readable** — reads like prose
- **Machine-queryable** — runs as a program
- **Self-documenting** — the code IS the documentation

## Runtime

| Requirement | Value | Why |
|-------------|-------|-----|
| Ruby | 2.6+ | System Ruby on macOS. No version manager needed |
| Bundler | any | Gemfile management |
| Sinatra | 3.x | Lightweight web layer for humans and agents |
| Puma | 5.x | Production web server |
| RSpec | 3.x | 180 tests |
| rack-cors | 1.x | CORS for agent API access |

**Zero runtime dependencies for the DSL itself.** Sinatra + Puma are only needed for the web interface. The CLI tools and Ruby API work with pure Ruby.

## How the DSL Works

### Layer 1: Base Class + method_missing

Every DSL type inherits from `CleanWriter::DSL::Base`. The base class uses `method_missing` to capture arbitrary DSL keywords as metadata:

```ruby
# When you write:
deploys_to :vercel, adapter: :static

# Ruby calls method_missing(:deploys_to, :vercel, {adapter: :static})
# Base stores it as: @_metadata[:deploys_to] = [:vercel, {adapter: :static}]
```

The DSL is open by design — any keyword works without modifying the class.

### Layer 2: Typed Subclasses

Each DSL type adds domain-specific methods on top of Base:

| Class | Domain Methods |
|-------|---------------|
| `Component` | `has_child`, `prop`, `emits`, `renders_with` |
| `Service` | `input`, `output`, `runs_in`, `processes`, `uses` |
| `Mode` | `mode_type`, `feature`, `keyboard_shortcut`, `supports` |
| `Theme` | `colors`, `typography`, `spacing`, `effects`, `preset` |
| `Motion` | `timing`, `easing`, `animation`, `kill_switch` |
| `Layout` | `breakpoint`, `container`, `pwa` |
| `Store` | `fields`, `backend`, `singleton`, `index`, `syncs_with` |

### Layer 3: BlockCapture (BasicObject)

Nested DSL blocks use `BlockCapture`, which inherits from `BasicObject` instead of `Object`. This avoids conflicts with Ruby's built-in methods like `display`, `exit`, and `system`:

```ruby
# Without BasicObject, this would call Kernel#display
ui_behavior do
  display :flex  # Captured as metadata, not a system call
end
```

`BlockCapture` records every method call and converts them to a nested Hash via `to_h`.

### Layer 4: Registry (Singleton)

All definitions auto-register into a global `Registry` with 9 typed collections. The registry provides:
- `find(name)` — lookup by symbol name
- `find_by_keyword(keyword)` — case-insensitive search across all `searchable_text`
- `all_flat` — merge all 9 collections into one hash
- `stats` — counts by type
- `clear!` — reset for test isolation

### Layer 5: Engines

Three engines operate on the populated registry:

**QueryEngine** — keyword extraction + weighted scoring:
```
Name match:     +10 points
Feature match:  +8 points
Purpose match:  +5 points
Semantics:      +5 points
Notes:          +3 points
Generic:        +1 point
```

**AnswerEngine** — pattern-matches questions into 8 types, then traces the relevant definitions to build structured answers.

**Graph** — builds edges from `depends_on` and `touches` declarations. BFS traversal for blast radius. Pluggable formatters (Mermaid, JSON, Terminal).

### Layer 6: Web Interface

Sinatra app (`app.rb`) wraps the engines with HTTP:
- `GET /` — HTML chat interface (ERB template)
- `POST /api/ask` — JSON Q&A endpoint
- `POST /api/query` — JSON keyword search
- `GET /api/blast/:name` — blast radius analysis
- `GET /api/graph` — graph export
- `GET /api/definitions` — all definitions
- `GET /api/stats` — registry counts

## Key Design Decisions

### Why method_missing Over Explicit Methods
Explicit methods require changing the class every time you add a keyword. `method_missing` lets any definition use any keyword — the DSL grows without framework changes. The tradeoff is weaker error checking, but this is a specification, not a production service.

### Why BasicObject for BlockCapture
Ruby's `Object` includes ~60 methods from `Kernel`. DSL blocks that use common words like `display`, `system`, or `exit` would silently call those instead of being captured. `BasicObject` has only 8 methods, so almost everything falls through to `method_missing`.

### Why Singleton Registry
The DSL is a static specification — there's exactly one clean-writer system. A singleton registry is the simplest correct solution. Tests call `clear!` before each example for isolation.

### Why BFS for Blast Radius
Blast radius needs to find ALL affected definitions, not just the closest ones. BFS guarantees we visit every reachable node at every depth level, giving us both direct and transitive dependents.

### Why Sinatra Over Rails/Next.js
The web layer serves a single HTML page and 7 JSON endpoints. Sinatra is the right tool — it's ~150 lines of Ruby, no generators, no migrations, no JavaScript framework. The project stays pure Ruby end-to-end.

### Why Weighted Scoring Over Exact Match
Natural language queries rarely match definitions exactly. "what handles rhyme detection?" should find `song_analysis_service` even though the word "handles" doesn't appear in its definition. Weighted scoring across name, purpose, features, and notes surfaces the right results for imprecise questions.

## The rb-* Pattern

This project follows the **system brain** pattern shared with [rb-breakdex](https://github.com/stussysenik/rb-breakdex):

```
Application (TypeScript/Flutter/etc.)
    ↕ described by
Ruby DSL (rb-* project)
    ↕ serves
Web API + CLI (humans + agents)
```

Same architecture, different domains. The pattern is: encode architecture as connected Ruby classes, expose via query engines, serve over HTTP and CLI.
