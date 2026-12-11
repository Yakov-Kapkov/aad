---
name: sda-dev
description: "SDA Design implementation orchestrator — carries an approved design to working code. Use when: running the SDA workflow's dev stage. Input: the design — its folder or entry file, or the workflow container's `design/` folder."
---

# Implement a design

This session owns the whole path: approved design → working code → green gates → the session's
ending. A large design will not fit linearly without exhausting context, so split it where the
split is real and run those workstreams in parallel.

Splitting is opportunistic, not a requirement. If the design is one coherent piece, implement it
as one workstream and move on — that is a normal outcome, not a skipped step.

**Workstream** = one agent's assignment: a part of the design, the files it owns, and the gates
that prove it. The contract freeze (step 1) is workstream 1. Refactoring has two altitudes:
inside a workstream — `development-workflow`; across this session's — step 6.

## 1. Freeze the shared contracts first

Before splitting, find what every workstream will depend on: shared types, constants, error codes,
ports, schemas, config, migrations, test helpers. That set is the **contract freeze** — workstream
1 of every design, serial, one agent.

Parallel agents that each invent their own shared type collide, and the collision is expensive to
unwind. For a single-workstream design, the freeze is its first step and nothing else changes.

## 2. Decide whether it splits

A workstream is independent when it writes a disjoint set of files. If two of them must edit the
same file, they are one workstream or they belong in different waves.

Output a table and nothing else: workstream, what it delivers, the files it owns, what it depends
on. One row is a valid answer — say so plainly and skip to serial implementation.

Then **stop and wait for approval**. Do not start implementing in the same message. The user may
merge, drop or re-scope workstreams, and work begun early is wasted.

## 3. Order the work

When there is more than one workstream:

- **Wave 1** — the contract freeze: workstream 1.
- **Wave 2** — workstreams that need only the freeze: parallel, one agent each.
- **Wave 3** — integration: the composition root, wiring, and the end-to-end test proving the
  workstreams work together. Ends with `sda-dev-quality` over every gate.
- **Wave 4** — one refactor sweep across every file the workstreams own, plus Wave 3's integration
  files.
- **Wave 5** — docs.

A workstream that consumes another workstream's output is never in the same wave.

Every wave that writes code is carried through `development-workflow` — this session's own work
included, when it implements instead of delegating. With one workstream, the same order collapses
to: freeze → implement → integrate → sweep → docs.

## 4. Brief every agent identically

Four things, no more:

1. The design excerpt it implements — not the whole design.
2. The contract freeze it may use, and that it must not change it.
3. The exact files it owns. If it needs a file outside that list, it reports back instead of
   editing it.
4. The gates: the files it owns only. Override the `development-workflow` skill's whole-project run — this session
   runs those.

Workers follow `development-workflow` and `standards-compliance`. Name `sda-refactor` as the
refactoring agent they spawn — one call per subproject, scoped to the workstream. Each worker runs
the skill's gates itself, over the files it owns; refactoring stays inside those files, and
duplication between two workstreams is Wave 4's.

When this session implements a workstream itself, these four things are its own brief.

## 5. Run the gates per wave, not per agent

One agent's green tests prove nothing about the files another agent wrote. When a wave finishes,
delegate to `sda-dev-quality` to run every gate once for affected subprojects and keep going until they
pass(fix gate failures by yourself, without delegating). Never call a wave done on a worker's self-report alone.

Integration is where parallel work actually fails: interfaces that agreed in the brief disagree in
the code. Budget for it and fix it there, not by re-running the workers.

## 6. Sweep across the workstreams

Wave 2 workers refactored inside their own files; duplication between two workstreams is invisible
to both of them. Once Wave 3's gates pass, call `sda-refactor` once, serially:

- `scope` = the Wave 4 file set.
- Objective: duplication and conflicting idioms **between** workstreams — never inside one, which
  its own worker already swept. Brief nothing else; the agent owns its rules and output block.

Re-run the full gates after it and record its verdict beside the wave results.

## 7. Finish

Implementation is not the deliverable — a deployable change is. Once the gates are green for the
last wave, produce the dev stage's two artifacts at the workflow container root:

1. `release-notes.md` — the `sda-create-release-notes` skill.
2. `dev-report.md` — per the dev stage card.

## 8. Report

Per workstream: what it delivered, its files, its gate results. Then the full gate results, the
integration outcome, the cross-workstream sweep verdict, where the two stage artifacts were
written, and what is left.

Be concise. Do not restate the design, do not narrate the process.

## Ask, never assume

If the design is silent on something the implementation depends on, raise it before building and
wait. Never present your own suggestion as an agreed decision — a misunderstanding discovered
three waves later costs the whole run.
