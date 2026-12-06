---
name: software-design-best-practices
description: "Language-agnostic software design best-practice reference, organized as a two-level route table (web API, database, UI, layers). Load while a design is being shaped or pressure-tested, and before any implementation decision that changes structure. Settling an interface shape, an error strategy, a stored shape, a data model, a layer boundary, or a UI structure means loading it — whether the design is being proposed or a written one is being verified. Contains no language- or framework-specific rules. Do NOT use for: trivial fixes with no design impact, behaviour-preserving refactors, or documentation-only tasks."
---

# Software Design Best Practices

**Read this file in full before taking any action.** Do not proceed until
every line of this SKILL.md has been read — rules in later sections govern
critical decisions.

Behavioral rules for applying established design best practices to
software architecture decisions. Language-agnostic — works with any
language or framework.

## When to Use

- Pressure-testing a design — any round that settles a shape, a boundary, or a failure mode
- Verifying a written design or spec against design principles
- Creating a development specification
- Making architectural decisions during implementation
- Reviewing code for design-level issues
- Any task involving: API design, data modeling, error handling
  strategy, UI structure, layer organization

---

## How It Works: Route Table

This skill bundles a knowledge base organized by topic area. A
two-level route table maps task domains to practice files.

### Master index

`./practices/index.md` maps topic areas to their sub-indexes with
keywords for matching.

### Area sub-indexes

Each area folder contains an `index.md` that maps concerns
(e.g., "error handling") to detailed practice files.

### Lookup workflow

1. Read `./practices/index.md` — match the task to one or more topic
   areas using the Keywords column.
2. For each matched area, read its `index.md` — identify which
   concerns apply to the task.
3. Read the relevant practice files **in full** — these are bundled
   skill resources, no user confirmation needed.
4. Apply the practices — translate language-agnostic rules to the
   project's language and framework idioms.

---

## Application Rules

### 1. Mandatory consultation

When creating a dev spec or making implementation decisions that
touch any topic in the route table, consult the relevant practice
files **before** finalizing the spec or writing code.

### 2. Suggest, don't prescribe

These are best practices, not inviolable rules. When the current
codebase violates a practice:

- Flag the violation with a concise rationale.
- Propose the recommended pattern.
- The user decides whether to adopt, defer, or decline.
- When flagging, always state: the rule, the observed deviation,
  and the recommended change.
- On a written design, a deviation is advice, never a blocker.

### 3. Language-agnostic → language-specific

Practice files describe patterns without language or framework
specifics. The agent translates them to the project's idioms
(ASP.NET middleware, Express middleware, Flask decorators, etc.).

### 4. Local overrides

If the project has its own design standards (discovered via workspace
documentation, readme files, or agent configuration), those take
precedence over the global practices bundled here.

### 5. No topic match → no block

If no topic area in the route table matches the task, proceed without
this skill. Do not force a match.

---

## Practice File Format

Each practice file follows this structure:

```markdown
# Topic Name

## Rule

[The rule in one sentence.]

## Application

- ✅ DO: [concrete action]
- ❌ DON'T: [anti-pattern to avoid]
```

---
