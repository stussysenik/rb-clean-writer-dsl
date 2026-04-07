# rb-clean-writer-dsl

A Ruby DSL that maps the **clean-writer** application's entire architecture into a specification you can read like prose and query like a database. Ask natural language questions, trace dependency chains, generate Mermaid graphs, and understand blast radius — all from plain Ruby.

## Table of Contents

- [Quick Start](#quick-start)
- [Why This Exists](#why-this-exists)
- [What It Maps](#what-it-maps)
- [How It Works](#how-it-works)
  - [Ask Questions](#ask-questions)
  - [Search the System](#search-the-system)
  - [Trace Blast Radius](#trace-blast-radius)
  - [Generate Graphs](#generate-graphs)
  - [Interactive REPL](#interactive-repl)
- [The DSL](#the-dsl)
  - [Reading a Definition](#reading-a-definition)
  - [9 Definition Types](#9-definition-types)
  - [Dependency Tracking](#dependency-tracking)
  - [Constraints](#constraints)
  - [UI Behavior](#ui-behavior)
- [Architecture](#architecture)
  - [How the Layers Connect](#how-the-layers-connect)
  - [The Engines](#the-engines)
- [Commands](#commands)
- [Testing](#testing)
- [Project Docs](#project-docs)

---

## Quick Start

```bash
# Clone and install
git clone <repo-url> && cd rb-clean-writer-dsl
bundle install

# Load the system (verifies everything wires up)
ruby -Ilib -e "require 'clean_writer'; CleanWriter.load_system"

# Ask a question
ruby -Ilib bin/ask "why can't you use backspace in typewriter mode?"

# Run the test suite
bundle exec rspec
```

No special Ruby version needed — works on system Ruby 2.6+ (macOS default). The only dependency is RSpec.

---

## Why This Exists

**clean-writer** is a React 19 writing app with 4 writing modes, 10 components, 6 services, a full design system, and 175 E2E tests. It's complex enough that understanding "what breaks if I change the syntax worker?" requires tracing through a dozen files.

This DSL solves that by encoding the entire architecture as **connected Ruby classes** that an agent or human can query instantly:

| Without the DSL | With the DSL |
|-----------------|--------------|
| Grep 50 files for `syntaxWorker` | `CleanWriter.blast_radius(:syntax_worker)` |
| Read source to understand constraints | `CleanWriter.ask("why can't you backspace?")` |
| Manually trace imports to find impact | `CleanWriter.graph.to_mermaid` |
| Hope you found all the dependencies | Registry knows every `depends_on` and `touches` |

The DSL is a **specification, not an application**. It never imports clean-writer's code, never generates code, never has side effects. It describes behavior — then lets you query that description.

---

## What It Maps

| Category | Count | Examples |
|----------|-------|---------|
| **System** | 1 | CleanWriterSystem (integrations, deployment, build) |
| **Modes** | 4 | Typewriter, Markdown, Code, Song |
| **Components** | 10 | Typewriter, SyntaxPanel, ThemeCustomizer, Toolbar, AnalysisDrawer, ... |
| **Services** | 6 | SyntaxWorker (Web Worker NLP), SongAnalysis (CMU Dict), Supabase, ... |
| **Theme** | 1 | DesignSystem (OKLCH colors, golden-ratio spacing, 9 presets) |
| **Motion** | 1 | MotionSystem (6 animations, timing tokens, kill switches) |
| **Layouts** | 2 | ResponsiveLayout (breakpoints, PWA), KeyboardShortcuts |
| **Total** | **25+** | Every piece of clean-writer's architecture |

---

## How It Works

### Ask Questions

The answer engine classifies natural language questions into 8 types and traces the relevant definitions to build answers:

```bash
ruby -Ilib bin/ask "what happens when you type in typewriter mode?"
# Traces: constraints (no backspace), UI behavior (append_only, scroll),
# dependencies (syntax_worker, text_stats), touches (toolbar, syntax_panel)

ruby -Ilib bin/ask "how does rhyme detection work?"
# Traces: song_analysis_service → cmu_dictionary → phoneme matching → color coding

ruby -Ilib bin/ask "where is the theme customizer?"
# Returns: src/components/ThemeCustomizer/ with purpose and dependencies

ruby -Ilib bin/ask "what breaks if I change syntax_worker?"
# Returns: blast radius — 5 affected definitions with relationship types
```

**Question types:** what_happens, how_does, where_is, what_breaks, what_uses, why, can_i, what_is

### Search the System

Keyword search across all definitions, scored by relevance:

```bash
ruby -Ilib bin/query "golden ratio spacing"
# => design_system (score: 15) — "Complete design token system..."

ruby -Ilib bin/query "NLP parts of speech"
# => syntax_worker (score: 18) — "Web Worker for O(1) parts-of-speech classification"
```

### Trace Blast Radius

Find everything that breaks when you touch a definition:

```bash
ruby -Ilib bin/blast_radius syntax_worker
# Target: syntax_worker (service)
# Directly affected:
#   - typewriter (component) — depends_on for real_time_highlighting
#   - markdown_mode (mode) — depends_on for parts_of_speech_overlay
#   - local_syntax_service (service) — depends_on for overlay
# Transitively affected:
#   - syntax_panel, analysis_drawer
# Total blast radius: 5
```

### Generate Graphs

Export the full dependency graph in three formats:

```bash
ruby -Ilib bin/graph --format mermaid    # Mermaid flowchart
ruby -Ilib bin/graph --format json       # Structured JSON
ruby -Ilib bin/graph --format terminal   # ASCII art
```

The Mermaid output uses typed shapes and colors:

```mermaid
flowchart TD
    n1["clean_writer"]
    n2(["typewriter"])
    n3{{"syntax_worker"}}
    n2 -->|depends_on| n3
    style n1 fill:#4ecdc4
    style n2 fill:#ff6b6b
    style n3 fill:#96ceb4
```

| Type | Shape | Color |
|------|-------|-------|
| System | `[]` rectangle | Teal |
| Mode | `([])` stadium | Red |
| Component | `[/\]` parallelogram | Blue |
| Service | `{{}}` hexagon | Green |
| Store | `[()]` cylinder | Yellow |
| Theme | `[\]` lean-right | Plum |
| Motion | `>]` flag | Mint |
| Layout | `[]` rectangle | Gold |

### Interactive REPL

```bash
ruby -Ilib bin/repl
```

Type any question in plain English, or use commands:

| Command | Description |
|---------|-------------|
| `/graph` | Display Mermaid dependency graph |
| `/stats` | Show definition counts by type |
| `/modes` | List all writing modes |
| `/components` | List all components |
| `/services` | List all services |
| `/quit` | Exit the REPL |

---

## The DSL

### Reading a Definition

Every definition reads like English. Here's the Typewriter mode:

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

No config files. No JSON. Just verbs and nouns that describe what the thing does, what it depends on, and what it affects.

### 9 Definition Types

| Type | Purpose | Key Methods |
|------|---------|-------------|
| **System** | Top-level app definition | `has_mode`, `integrates_with`, `deploys_to`, `builds_with` |
| **Component** | UI elements | `has_child`, `prop`, `emits`, `renders_with` |
| **Service** | Backend logic / workers | `input`, `output`, `runs_in`, `processes`, `uses` |
| **Store** | Data persistence | `fields`, `backend`, `singleton`, `syncs_with` |
| **Mode** | Writing modes | `mode_type`, `feature`, `keyboard_shortcut`, `supports` |
| **Theme** | Design tokens | `colors`, `typography`, `spacing`, `effects`, `preset` |
| **Motion** | Animations | `timing`, `easing`, `animation`, `kill_switch` |
| **Layout** | Responsive design | `breakpoint`, `container`, `pwa` |
| **Concern** | Reusable behaviors | Any key-value pairs via `method_missing` |

All types inherit from `Base`, which provides: `name`, `purpose`, `file`, `depends_on`, `touches`, `constraint`, `ui_behavior`, `note`, and open-ended metadata via `method_missing`.

### Dependency Tracking

Two relationships form the dependency graph:

- **`depends_on :target, for: :reason`** — "I need this to work"
- **`touches :target, updates: [:what]`** — "When I change, this changes too"

These are the edges that power blast radius analysis and graph generation.

### Constraints

Constraints encode what a definition *prevents*:

```ruby
constraint :no_backspace do
  disables [:Backspace, :Delete]
  reason "Forces forward momentum — write, don't edit"
end
```

The answer engine uses constraints to respond to "why can't I..." and "can I..." questions.

### UI Behavior

A sub-DSL for describing how components behave in the browser:

```ruby
ui_behavior do
  overflow       :scroll, container: ".typewriter-input"
  gesture        :harmonica, stages: [40, 120, 220]
  touch_target   "44px", min: true
  accessibility  :aria_role, value: "textbox"
end
```

---

## Architecture

### How the Layers Connect

```
┌─────────────────────────────────────────────────────────┐
│  CLI Tools (bin/ask, bin/query, bin/blast_radius, ...)   │
├─────────────────────────────────────────────────────────┤
│  Engines                                                 │
│  ┌──────────┐  ┌──────────────┐  ┌───────────────────┐  │
│  │  Query   │  │    Answer    │  │      Graph        │  │
│  │  Engine  │  │    Engine    │  │ (BFS blast radius) │  │
│  └────┬─────┘  └──────┬───────┘  └────────┬──────────┘  │
│       │               │                   │              │
│       └───────────────┼───────────────────┘              │
│                       │                                  │
├───────────────────────┼──────────────────────────────────┤
│  Registry (singleton) │                                  │
│  ┌────────────────────┴──────────────────────────────┐   │
│  │ systems | components | services | modes | themes  │   │
│  │ motions | layouts | stores | concerns             │   │
│  └───────────────────────────────────────────────────┘   │
├──────────────────────────────────────────────────────────┤
│  DSL Framework                                           │
│  Base → Component, Service, Mode, Theme, Motion, ...     │
│  BlockCapture (BasicObject) for nested blocks            │
│  UIBehavior for UI rules                                 │
├──────────────────────────────────────────────────────────┤
│  System Definitions (lib/system/)                        │
│  25+ Ruby classes that describe clean-writer             │
│  Each auto-registers into the Registry on load           │
└──────────────────────────────────────────────────────────┘
```

**Bottom-up:** Definitions use the DSL framework to describe themselves and register into the Registry. Engines read the Registry to answer queries, trace graphs, and analyze impact. CLI tools expose the engines to humans and agents.

### The Engines

**QueryEngine** extracts keywords from your question, removes stop words, and scores every definition by how many keywords match its name (+10), features (+8), purpose (+5), or notes (+3). Returns the top 10.

**AnswerEngine** classifies your question into one of 8 patterns (what_happens, how_does, where_is, what_breaks, what_uses, why, can_i, what_is), finds the relevant definitions via QueryEngine, then traces their dependencies, constraints, features, and touches to build a structured answer.

**Graph** builds edges from every `depends_on` and `touches` declaration. Blast radius uses BFS from a target node to find all reachable definitions — both direct dependents and transitive ones.

---

## Commands

| Command | Description |
|---------|-------------|
| `bundle exec rspec` | Run the full test suite (65 examples) |
| `ruby -Ilib bin/ask "question"` | Ask a natural language question |
| `ruby -Ilib bin/query "keywords"` | Semantic keyword search |
| `ruby -Ilib bin/blast_radius name` | Trace impact of changing a definition |
| `ruby -Ilib bin/graph --format mermaid` | Generate Mermaid dependency graph |
| `ruby -Ilib bin/graph --format json` | Export graph as JSON |
| `ruby -Ilib bin/graph --format terminal` | Print ASCII graph |
| `ruby -Ilib bin/repl` | Launch interactive REPL |
| `rake spec` | Run tests (alias) |
| `rake console` | Open IRB with system loaded |
| `rake query["question"]` | Run query via Rake |
| `rake blast["name"]` | Run blast radius via Rake |
| `rake graph` | Generate Mermaid graph via Rake |

---

## Testing

```bash
bundle exec rspec
# 65 examples, 0 failures
```

| Suite | What It Tests | Examples |
|-------|--------------|----------|
| System | Loading, registration counts, integrations | 7 |
| Components | Props, children, events, dependencies | 10 |
| Modes | Constraints, features, UI behavior | 14 |
| Query Engine | Relevance scoring, semantic search | 7 |
| Graph | Blast radius, edges, nodes, formatters | 9 |
| Answer Engine | Classification, behavioral answers, edge cases | 21 |

Tests use `Registry.clear!` before each example for isolation, then reload the full system.

---

## Project Docs

| Document | What It Covers |
|----------|---------------|
| [VISION.md](VISION.md) | Why this project exists, who it's for, where it's going |
| [PROGRESS.md](PROGRESS.md) | What's done, what's not, test results |
| [TECHSTACK.md](TECHSTACK.md) | Why Ruby, how the DSL layers work, key design decisions |
| [SPEC.md](SPEC.md) | Original specification with code style and boundaries |
