---
name: development-workflow
description: "Development workflow: every coding task is split into slices, each slice runs RED, GREEN, REFACTOR phases, and every phase ends with quality gates. Use for: any code change — feature, bug fix, refactor's own edits — unless the caller names another workflow. Load it before writing code; it is the default development process."
---

## Test-driven development

Every code change follows test-driven development: RED, GREEN, REFACTOR phases grouped by slices.

Split the task into slices - separated logical items of work that can be implemented separately. For each slice go through RED, GREEN, REFACTOR phases.

### These are not ceremonies

The slice list, phase announcements and check outputs are the work record, not ceremony.
Post each one to the chat as you reach it.
A phase with no posted output was not performed — go back and do it.

### RED phase 

All tests must assert observable outcome only. Tests pin behavior(not implementation details). Such tests survive refactoring, implementation change because they abstract away implementation details, focusing on behavior only. Use abstraction(OOP, entities, interfaces, etc) to describe behavior.

RED is satisfied only by a test run that was executed and observed to fail.
Paste the failing output before writing any production code.
A promised test, a plan, or a type error is not RED.

### GREEN phase

Write minimal implementation that makes RED phase tests pass.

### REFACTOR phase

Refactor in a subagent, never inline. Spawn one per subproject the slice touched:

- **Caller names a refactoring agent** → spawn that agent.
- **No agent named** → spawn a generic subagent and brief it with this phase's rules: behaviour
  unchanged, suite green, simple code, the slice's files as its scope.

REFACTOR phase is mandatory only for slices that have a GREEN phase.

## Quality gates

Gates: tests, type-check, linter, formatter(with auto-formatting).

## Workflow

1. Split into slices and output them in a list(each item has number, title and brief human-readable description). Each slice should be small enough to be implemented in one RED, GREEN, REFACTOR cycle.
2. For each slice:
- Output slice number, title and description and the slice beginning.
- Output every slice's phase name(RED, GREEN, REFACTOR) and description before starting the phase.
- Go through all required phases(RED, GREEN, REFACTOR) for the slice. Each phase ends with a report of the phase's output.
3. Run the quality gates for each slice's affected files and fix issues if any.
4. Build related code if applicable. If the build fails, fix the issues and re-run until it passes.
5. Run the quality gates for every affected subproject and fix issues if any.

## Acceptance criteria
- Coding tasks are split into slices
- Each slice is fully implemented
- Each slice is implemented following RED, GREEN, REFACTOR phases
- Each REFACTOR phase ends with the refactoring subagent's report
- Each phase passes the quality gates before the next begins
- Each slice passes the quality gates for its affected files
