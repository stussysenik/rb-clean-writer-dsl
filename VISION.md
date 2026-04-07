# Vision

## The Problem

Every non-trivial application grows past the point where any single person — human or agent — can hold the whole system in their head. clean-writer is a React 19 writing app with 4 writing modes, 6 services, 10 components, a full design system, and 175 E2E tests. Understanding "what breaks if I touch the syntax worker?" requires reading dozens of files, tracing imports, and hoping you didn't miss a hidden dependency.

Agents are particularly bad at this. They grep for a function name, find 3 of the 7 files that matter, and produce a confident but incomplete answer. The information exists in the codebase, but it's scattered across TypeScript files, CSS variables, service worker configs, and Tailwind tokens. There's no single place where the architecture lives as a queryable, connected graph.

## The Solution

**rb-clean-writer-dsl** is a Ruby DSL that maps clean-writer's entire architecture into human-readable, machine-queryable Ruby classes. It's not an application — it's a specification you can run.

```ruby
# Ask a question in plain English
CleanWriter.ask("why can't you use backspace in typewriter mode?")
# => Explains: no_backspace constraint, forward-only design philosophy, 
#    which keys are disabled, and why selection is also blocked

# Trace what breaks when you touch something
CleanWriter.blast_radius(:syntax_worker)
# => 5 affected: typewriter, markdown_mode, syntax_panel, analysis_drawer, local_syntax_service

# Generate a dependency graph
CleanWriter.graph.to_mermaid
# => Complete Mermaid flowchart with typed nodes and colored edges
```

## Who Is This For

### Agents
Read the DSL once, understand the whole system. No more grepping through 50 files to figure out what `SyntaxWorker` connects to. The DSL tells you: it runs in a Web Worker, takes raw text, outputs classified tokens, depends on Compromise.js, and touches the typewriter and syntax panel.

### Humans
Read the DSL like prose. Every declaration is a verb — `depends_on`, `touches`, `emits`, `constraint`. You don't need to know Ruby to understand what `disables [:Backspace, :Delete]` means.

### CI/CD (Future)
Verify that the DSL matches the actual codebase. If someone adds a component to clean-writer but not to the DSL, the spec drifts. Automated checks could catch this.

## Design Philosophy

### Specification, Not Application
The DSL describes behavior — it doesn't implement it. It never imports clean-writer's code, never generates code, never has side effects beyond populating an in-memory registry.

### English Prose Over Configuration
Every DSL block reads like a sentence:

```ruby
depends_on :syntax_worker, for: :real_time_highlighting
constraint :no_backspace do
  disables [:Backspace, :Delete]
  reason "Forces forward momentum — write, don't edit"
end
```

No YAML. No JSON. No config objects. Verbs and nouns.

### Zero Dependencies
Pure Ruby metaprogramming. The only external dependency is RSpec for testing. No gems, no native extensions, no network calls. Works on system Ruby (2.6+) out of the box.

### Connected Graph, Not Isolated Docs
Every definition declares its dependencies (`depends_on`) and its downstream effects (`touches`). This forms a complete dependency graph that supports blast radius analysis, transitive impact tracing, and Mermaid visualization. Isolated documentation can't do this.

## Where This Is Going

1. **Store definitions** — data models for Document, Project, Theme, WritingSession
2. **Concern definitions** — reusable behavior modules (TouchableBehavior, DraggableBehavior)
3. **CI verification** — compare DSL definitions against actual clean-writer source files
4. **Multi-format export** — PDF architecture docs, interactive HTML graphs
5. **Deeper trace chains** — follow `touches` relationships beyond one level
6. **Circular dependency detection** — guard against architectural debt

The DSL grows as clean-writer grows. Every new component, service, or mode gets a Ruby counterpart that plugs into the same query and graph engines.
