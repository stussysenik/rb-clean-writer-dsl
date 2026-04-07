# OpenSpec — rb-clean-writer-dsl

## What is OpenSpec

OpenSpec is a structured workflow for proposing, reviewing, and applying architectural changes to this project. Every non-trivial change starts as a proposal before becoming code.

## When to Use OpenSpec

Use OpenSpec when the change involves:
- New DSL definition types (beyond the existing 9)
- Changes to the query or answer engine algorithms
- New formatters or export formats
- Modifications to the registry or dependency graph
- Adding external dependencies (currently zero runtime deps)
- Breaking changes to existing DSL syntax

Do NOT use OpenSpec for:
- Adding new system definitions (new components, services, modes)
- Bug fixes to existing code
- Test additions
- Documentation updates

## Project Context

**rb-clean-writer-dsl** is a Ruby DSL that maps the clean-writer React application into queryable Ruby classes. It is a specification, not an application — it describes behavior but never implements it.

### Core Principles
1. **Zero runtime dependencies** — pure Ruby metaprogramming only
2. **English prose DSL** — every declaration reads like a sentence
3. **Read-only specification** — never import or generate clean-writer code
4. **Connected graph** — every definition tracks `depends_on` and `touches`

### Key Files
| Path | Purpose |
|------|---------|
| `lib/clean_writer.rb` | Entry point, autoloader |
| `lib/clean_writer/dsl/base.rb` | Base class with method_missing |
| `lib/clean_writer/registry.rb` | Global singleton registry |
| `lib/clean_writer/query_engine.rb` | Keyword search + scoring |
| `lib/clean_writer/answer_engine.rb` | 8-type question answering |
| `lib/clean_writer/graph.rb` | Dependency graph + BFS blast radius |
| `lib/system/` | All 25+ system definitions |
| `spec/` | RSpec test suite (65 examples) |

### Tech Stack
- Ruby 2.6+ (system Ruby)
- RSpec 3.x (testing only)
- No runtime gems

## Proposal Format

```markdown
# Proposal: [Title]

## Status
PROPOSED | APPROVED | APPLIED | ARCHIVED

## Problem
What gap or issue this addresses.

## Solution
What we're building and how.

## Files Changed
- `path/to/file.rb` — description of change

## Acceptance Criteria
- [ ] Criterion 1
- [ ] Criterion 2

## Risks
What could go wrong.
```

## Directory Structure

```
openspec/
├── AGENTS.md          # This file
├── specs/             # Active specifications
└── archive/           # Applied or rejected proposals
```

## Workflow

1. **Propose** — Write a proposal in `openspec/specs/`
2. **Review** — Discuss with user, refine scope
3. **Apply** — Implement the approved proposal
4. **Archive** — Move to `openspec/archive/` after completion
