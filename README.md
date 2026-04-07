# rb-clean-writer-dsl

> The architectural brain for [clean-writer](https://github.com/stussysenik/portfolio-forever) — a Ruby DSL that maps the entire application into prose you can read and a database you can query.

**180 tests** | **24 definitions** | **87 dependency edges** | **8 NLP question types** | **Pure Ruby, zero deps**

---

## Table of Contents

- [Why This Exists](#why-this-exists)
- [How It Works](#how-it-works)
  - [For Humans (Browser)](#for-humans-browser)
  - [For Agents (JSON API)](#for-agents-json-api)
  - [For Terminal (CLI)](#for-terminal-cli)
- [Quick Start](#quick-start)
- [The DSL](#the-dsl)
  - [Reading a Definition](#reading-a-definition)
  - [9 Definition Types](#9-definition-types)
  - [Dependency Graph](#dependency-graph)
- [Architecture](#architecture)
  - [Layer Diagram](#layer-diagram)
  - [Query Engine](#query-engine)
  - [Answer Engine](#answer-engine)
  - [Graph Engine](#graph-engine)
- [Web Interface & API](#web-interface--api)
  - [Human Interface (Chat)](#human-interface-chat)
  - [Agent API Reference](#agent-api-reference)
- [Deployment](#deployment)
- [Testing](#testing)
- [Project Structure](#project-structure)
- [Related Repos](#related-repos)
- [Project Docs](#project-docs)

---

## Why This Exists

**clean-writer** is a distraction-free writing application (React 19 + TypeScript + Vite) with 4 writing modes, 10 components, 6 services, a complete design system, and 175 E2E tests. It's complex enough that understanding "what breaks if I change the syntax worker?" requires tracing through a dozen files.

This DSL solves that by encoding the entire architecture as **connected Ruby classes** — a living specification that both humans and AI agents can query instantly.

| Without the DSL | With the DSL |
|-----------------|--------------|
| Grep 50 files for `syntaxWorker` | `CleanWriter.blast_radius(:syntax_worker)` |
| Read source to understand constraints | `CleanWriter.ask("why can't you backspace?")` |
| Manually trace imports to find impact | `CleanWriter.graph.to_mermaid` |
| Hope you found all dependencies | Registry knows every `depends_on` and `touches` |

**Three audiences, one source of truth:**

1. **Agents** — read the DSL, understand the whole system, build correctly the first time
2. **Humans** — read definitions like English prose, browse in the web chat interface
3. **CI/CD** (planned) — verify the DSL matches the actual codebase

The DSL is a **specification, not an application**. It never imports clean-writer's code, never generates code, never has side effects. It describes behavior — then lets you query that description.

---

## How It Works

### For Humans (Browser)

Start the web server and open the chat interface:

```bash
bundle exec puma config.ru -p 4567
# open http://localhost:4567
```

Four tabs: **Chat** (ask questions), **Graph** (dependency diagram), **Explore** (browse definitions), **API** (docs for agents).

### For Agents (JSON API)

Every endpoint returns structured JSON with CORS enabled:

```bash
# Natural language Q&A with 8 intent classifiers
curl -X POST /api/ask -H "Content-Type: application/json" \
  -d '{"q": "what handles rhyme detection?"}'

# Keyword search with weighted scoring
curl -X POST /api/query -H "Content-Type: application/json" \
  -d '{"q": "NLP syntax highlighting"}'

# Dependency blast radius
curl /api/blast/ThemeCustomizer

# Full graph (json | mermaid | terminal)
curl /api/graph?format=mermaid
```

### For Terminal (CLI)

Six CLI tools:

```bash
ruby -Ilib bin/ask "how does typewriter mode work?"
ruby -Ilib bin/query "golden ratio spacing"
ruby -Ilib bin/blast_radius ThemeCustomizer
ruby -Ilib bin/graph --format mermaid
ruby -Ilib bin/export > data/brain.json
ruby -Ilib bin/repl   # interactive REPL
```

---

## Quick Start

```bash
git clone git@github.com:stussysenik/rb-clean-writer-dsl.git
cd rb-clean-writer-dsl
bundle install

# Verify everything loads
ruby -Ilib -e "require 'clean_writer'; CleanWriter.load_system"

# Ask a question
ruby -Ilib bin/ask "why can't you use backspace in typewriter mode?"

# Run 180 tests
bundle exec rspec

# Start the web brain
bundle exec puma config.ru -p 4567
```

Works on system Ruby 2.6+ (macOS default). Only runtime dependency: Sinatra + Puma for the web layer.

---

## The DSL

### Reading a Definition

Every definition reads like English:

```ruby
class TypewriterMode < CleanWriter::DSL::Mode
  name          :typewriter
  purpose       "Forward-only text entry for uninterrupted flow"
  file          "src/components/Typewriter.tsx"

  depends_on    :text_stats_service,  for: :character_counting
  depends_on    :syntax_worker,       for: :real_time_highlighting

  constraint :no_backspace do
    disables   [:Backspace, :Delete]
    reason     "Forces forward momentum — write, don't edit"
  end

  ui_behavior do
    overflow    :scroll, container: ".typewriter-input"
    input       :append_only
    cursor      :end_of_text, always: true
    selection   :disabled
  end

  touches       :toolbar,       updates: [:word_count, :char_count]
  touches       :syntax_panel,  updates: :highlighting

  note "The soul of clean-writer — everything else is a layer on top of this"
end
```

No config files. No JSON. Just verbs and nouns.

### 9 Definition Types

| Type | Purpose | Key Methods |
|------|---------|-------------|
| **System** | Top-level app definition | `has_mode`, `integrates_with`, `deploys_to` |
| **Component** | UI elements | `has_child`, `prop`, `emits`, `renders_with` |
| **Service** | Backend logic / workers | `input`, `output`, `runs_in`, `processes`, `uses` |
| **Store** | Data persistence | `fields`, `backend`, `singleton`, `syncs_with` |
| **Mode** | Writing modes | `mode_type`, `feature`, `supports` |
| **Theme** | Design tokens | `colors`, `typography`, `spacing`, `effects`, `preset` |
| **Motion** | Animations | `timing`, `easing`, `animation`, `kill_switch` |
| **Layout** | Responsive design | `breakpoint`, `container`, `pwa` |
| **Concern** | Reusable behaviors | Any key-value pairs via `method_missing` |

### Dependency Graph

Two relationships form the graph:

- **`depends_on :target, for: :reason`** — "I need this to work"
- **`touches :target, updates: [:what]`** — "When I change, this changes too"

These drive blast radius analysis, Mermaid diagrams, and the answer engine's tracing.

```mermaid
flowchart TD
    n1["clean_writer"]
    n2(["typewriter"])
    n3{{"syntax_worker"}}
    n2 -->|real_time_highlighting| n3
    n2 -.->|word_count, char_count| n4[/"toolbar"/]
    style n1 fill:#4ecdc4
    style n2 fill:#ff6b6b
    style n3 fill:#96ceb4
    style n4 fill:#45b7d1
```

---

## Architecture

### Layer Diagram

```
┌──────────────────────────────────────────────────────────┐
│  Web Interface (Sinatra + Puma)                           │
│  GET / (HTML chat)  |  POST /api/ask  |  GET /api/graph   │
├──────────────────────────────────────────────────────────┤
│  CLI Tools  (bin/ask, bin/query, bin/blast_radius, ...)   │
├──────────────────────────────────────────────────────────┤
│  Engines                                                  │
│  ┌──────────┐  ┌──────────────┐  ┌───────────────────┐   │
│  │  Query   │  │    Answer    │  │      Graph        │   │
│  │  Engine  │  │    Engine    │  │ (BFS blast radius) │   │
│  └──────────┘  └──────────────┘  └───────────────────┘   │
├──────────────────────────────────────────────────────────┤
│  Registry (singleton)                                     │
│  systems | components | services | modes | themes         │
│  motions | layouts | stores | concerns                    │
├──────────────────────────────────────────────────────────┤
│  DSL Framework                                            │
│  Base → Component, Service, Mode, Theme, Motion, ...      │
│  BlockCapture (BasicObject) for nested blocks             │
│  UIBehavior for UI rules                                  │
├──────────────────────────────────────────────────────────┤
│  System Definitions (lib/system/)                         │
│  24 Ruby classes describing clean-writer                  │
└──────────────────────────────────────────────────────────┘
```

### Query Engine

Extracts keywords, removes stop words, scores every definition:

| Match Location | Points |
|---------------|--------|
| Name | +10 |
| Features | +8 |
| Purpose | +5 |
| Notes | +3 |
| General text | +1 |

Returns top 10 by score.

### Answer Engine

Classifies questions into 8 types, then traces relevant definitions:

| Pattern | Type | What It Traces |
|---------|------|---------------|
| "what happens when..." | `what_happens` | Behavior chains, constraints, touches |
| "how does..." | `how_does` | Dependencies, features, mechanisms |
| "where is..." | `where_is` | File locations, purposes |
| "what breaks if..." | `what_breaks` | Blast radius (direct + transitive) |
| "what uses..." | `what_uses` | Reverse dependency lookup |
| "can I..." | `can_i` | Features, constraints, capabilities |
| "why..." | `why` | Purpose, design rationale, constraints |
| (default) | `what_is` | Full overview of the definition |

### Graph Engine

Builds edges from `depends_on` and `touches` declarations. BFS traversal for blast radius — finds both direct dependents and transitive ones.

Output formats: **Mermaid** (typed shapes + colors), **JSON** (nodes + edges), **Terminal** (ASCII).

---

## Web Interface & API

### Human Interface (Chat)

Dark-themed, mobile-friendly web app served by Sinatra:

- **Chat tab** — ask questions in natural language, get structured answers
- **Graph tab** — ASCII dependency graph of the full system
- **Explore tab** — browse all 24 definitions by type
- **API tab** — documentation for agent integration

### Agent API Reference

All endpoints return JSON. CORS enabled for cross-origin access.

| Method | Endpoint | Body/Params | Returns |
|--------|----------|-------------|---------|
| `POST` | `/api/ask` | `{"q": "..."}` | `{type, answer, sources}` |
| `POST` | `/api/query` | `{"q": "..."}` | `{query, results[]}` |
| `GET` | `/api/blast/:name` | — | `{target, directly_affected, transitively_affected, total}` |
| `GET` | `/api/graph` | `?format=json\|mermaid\|terminal` | Graph data |
| `GET` | `/api/definitions` | — | `{definitions[], stats}` |
| `GET` | `/api/definition/:name` | — | Full definition detail |
| `GET` | `/api/stats` | — | `{systems, components, ...}` |

---

## Deployment

### Local

```bash
bundle exec puma config.ru -p 4567
```

### Production (Render.com)

The repo includes a `Procfile` for one-click deployment:

```
web: bundle exec puma config.ru -p $PORT -e production
```

1. Connect repo at [render.com](https://render.com) → New Web Service
2. Build command: `bundle install`
3. Start command: `bundle exec puma config.ru -p $PORT -e production`
4. Add custom domain: `brain.clean-writer.mxzou.com`

### DNS (Namecheap/Spaceship)

Add a CNAME record on `mxzou.com`:

```
brain.clean-writer  →  <your-render-url>.onrender.com
```

---

## Testing

```bash
bundle exec rspec
# 180 examples, 0 failures (2.1s)
```

| Suite | Tests | What It Covers |
|-------|-------|---------------|
| Answer Engine | 19 | Question classification, behavioral answers, edge cases |
| Modes | 15 | Constraints, features, UI behavior for all 4 modes |
| Services | 14 | All 6 services: registration, inputs/outputs, dependencies |
| Theme | 12 | Colors, typography, spacing, effects, 9 presets |
| Motion | 12 | Timings, easings, 6 animations, kill switches |
| Components | 10 | Props, children, events, dependencies |
| Layout | 10 | Breakpoints, PWA config, keyboard shortcuts |
| Formatters | 10 | Terminal, JSON, Mermaid output |
| Graph | 8 | Blast radius, edges, nodes, export formats |
| System | 9 | Loading, registration counts, integrations |
| Registry | 7 | Stats, find, keyword search, clear, all_flat |
| Query Engine | 7 | Relevance scoring, semantic search |

---

## Project Structure

```
rb-clean-writer-dsl/
├── app.rb                         # Sinatra web app
├── config.ru                      # Rack config
├── Procfile                       # Deployment start command
├── Gemfile                        # Sinatra, Puma, RSpec
├── views/
│   └── index.erb                  # Chat UI template
├── bin/
│   ├── ask                        # Q&A CLI
│   ├── query                      # Search CLI
│   ├── blast_radius               # Impact analysis CLI
│   ├── graph                      # Graph export CLI
│   ├── export                     # JSON dump CLI
│   └── repl                       # Interactive REPL
├── lib/
│   ├── clean_writer.rb            # Entry point
│   └── clean_writer/
│       ├── dsl/                   # DSL framework (9 types)
│       │   ├── base.rb            #   Base + method_missing
│       │   ├── component.rb       #   UI components
│       │   ├── service.rb         #   Services / workers
│       │   ├── mode.rb            #   Writing modes
│       │   ├── theme.rb           #   Design tokens
│       │   ├── motion.rb          #   Animations
│       │   ├── layout.rb          #   Responsive / PWA
│       │   ├── store.rb           #   Data stores
│       │   ├── concern.rb         #   Shared behaviors
│       │   └── ui_behavior.rb     #   UI rules sub-DSL
│       ├── registry.rb            # Global singleton registry
│       ├── query_engine.rb        # Keyword search + scoring
│       ├── answer_engine.rb       # 8-type question answering
│       ├── graph.rb               # Dependency graph + BFS
│       └── formatters/            # Output adapters
│           ├── terminal.rb        #   ASCII
│           ├── json.rb            #   JSON
│           └── mermaid.rb         #   Mermaid diagrams
├── lib/system/                    # The actual definitions
│   ├── clean_writer.rb            #   System root
│   ├── modes/                     #   4 writing modes
│   ├── components/                #   10 UI components
│   ├── services/                  #   6 services
│   ├── themes/                    #   Design system (9 presets)
│   ├── motion/                    #   6 animations + timings
│   └── layout/                    #   Responsive + PWA + shortcuts
├── data/
│   └── brain.json                 # Full JSON export (78KB)
├── spec/                          # 180 RSpec tests
│   ├── dsl/                       #   Per-type specs
│   ├── formatters_spec.rb         #   Output format specs
│   ├── registry_spec.rb           #   Registry specs
│   ├── query_engine_spec.rb       #   Search specs
│   ├── answer_engine_spec.rb      #   Q&A specs
│   └── graph_spec.rb              #   Graph specs
├── openspec/                      # Change proposal workflow
│   └── AGENTS.md                  #   Agent instructions
├── SPEC.md                        # Original specification
├── VISION.md                      # Why, who, where it's going
├── TECHSTACK.md                   # Why Ruby, how the DSL works
└── PROGRESS.md                    # What's done, what's planned
```

---

## Related Repos

| Repo | Relationship | Description |
|------|-------------|-------------|
| [stussysenik/portfolio-forever](https://github.com/stussysenik/portfolio-forever) | **The app this DSL describes** | clean-writer: React 19 distraction-free writing app with 4 modes, 175 tests |
| [stussysenik/rb-breakdex](https://github.com/stussysenik/rb-breakdex) | **Sister project** | Same Ruby DSL architecture pattern applied to Breakdex — the `rb-*` family of system brains |
| [stussysenik/cc-config](https://github.com/stussysenik/cc-config) | **Tooling** | Claude Code configuration and daily engineering journal |

The `rb-*` repos form a family of **system brain** projects: each one maps a different application's architecture into queryable Ruby DSL classes. Same pattern, different domains.

---

## Project Docs

| Document | What It Covers |
|----------|---------------|
| [VISION.md](VISION.md) | Why this project exists, who it's for, where it's going |
| [TECHSTACK.md](TECHSTACK.md) | Why Ruby, how the DSL layers work, key design decisions |
| [SPEC.md](SPEC.md) | Original specification with code style and boundaries |
| [PROGRESS.md](PROGRESS.md) | What's done, what's planned, test results |
| [openspec/AGENTS.md](openspec/AGENTS.md) | Agent workflow for proposing architectural changes |
