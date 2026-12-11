# Workflow Schema

A **workflow** is a numbered container holding one requirement's planning
artifacts together with the state that records how far those artifacts have
progressed.

It lives at `.sda/workflows/<NNN>. <slug>/` — fixed. No config key moves it, and the
state script defaults to that root.

`workflow.json` is written only by the workflow script; every field below is
script-owned. Progress runs `story → design → dev → ready`; an escalation
moves the pointer back, is recorded in `notes`, and keeps its evidence in
`escalations/`.

The container is created on its own branch — `<type>/<slug>` — named in `issue.md`
and recorded in `branch`.

---

## Template

```
.sda/workflows/
  001. const-refactoring/
    workflow.json
    issue.md
    assets/               context the user attached at init; created empty with the container
      prior-investigation.md
    user-story.md
    design/
      design.md
      components.md
      contracts.md
      flows/
        01-place-an-order.md
    dev-report.md
    release-notes.md
    escalations/
      001. 2026-09-15_14-20-dev-to-design.md
```

```json
{
  "id": "001",
  "slug": "const-refactoring",
  "created": "2026-09-14",
  "stage": "story",
  "start": "story",
  "branch": "fix/const-refactoring",
  "notes": []
}
```

---

## Schema Rules

### Folder name
- `<NNN>. <slug>` — a zero-padded 3-digit prefix, a period, one space, then
  the slug in kebab-case.
- The prefix is the highest existing prefix plus one. Never renumbered.

### `id`
- The folder's numeric prefix, as a string — keeps leading zeros.

### `slug`
- Kebab-case, identical to the slug part of the folder name. Unique across
  workflows.

### `created`
- `yyyy-MM-dd`.

### `stage`
- One of `story`, `design`, `dev`, `ready` — in that order.
- `advance` moves exactly one stage forward, and only after the current stage's
  artifacts all exist.
- `escalate` moves back one or more stages; `resolve` moves forward exactly one.
- While any escalation is open, `advance` is refused.
- `story` is the first stage by default — a container may start later (see
  `start`). `dev` is the single implementation stage: it is complete once
  `dev-report.md` and `release-notes.md` exist. `ready` is terminal.

### `start`
- The stage the container was created at: `story` (default), `design`, or
  `dev`. `ready` is never a valid start.
- Stages before `start` are **skipped** — they produce no artifact, and
  `current` reports no `gap=` for them. If an escalation later moves the
  pointer back into a skipped stage, that stage becomes real and requires its
  artifact before `advance` can leave it.
- Absent on containers written before it existed; treated as `story`.

### `branch`
- The container's VCS branch: `<type>/<slug>`, e.g. `fix/localization-bugfixes`,
  `feature/store-ui`.
- `type` is one of `feature`, `fix`, `chore`, `refactor`, `docs`, `test`.
- The branch is checked out when the container is created, so a failure leaves
  no container behind. An existing branch of that name is checked out, never
  recreated.
- Never changes after creation.
- Absent when the container was created without one, or before it existed: no
  branch, and `current` prints `branch=-`.

### `notes`
- Append-only. Entries are never edited, reordered, or removed.
- Each entry carries a `type` discriminator.

| `type` | Fields | Meaning |
|---|---|---|
| `escalation` | `id`, `from`, `to`, `reason`, `brief`, `date` | a stage asked an upstream stage to reconsider |
| `resolution` | `id`, `report`, `date` | the upstream stage answered, and the pointer moved forward one |

- `id` is `E1`, `E2`, … assigned in order and never reused.
- `reason` and `report` are free text and required. They are written by different
  stages: the escalation by the blocked one, the resolution by the target.
- `brief` is the path of the evidence file under `escalations/`, and is required:
  a raise without evidence is refused.
- Open-ness is **derived**: an escalation is open while no `resolution` carrying
  the same `id` follows it. The open escalations form a LIFO stack, and the
  deepest one is the only one `resolve` may close.

### Artifacts
- `user-story.md` (story), `design/design.md` (design), and `dev-report.md` + `release-notes.md`
  (dev). `user-story.md` and the dev pair sit at the container root; the design's sits inside its
  folder. `ready` has no artifact of its own — it is terminal.
- `design/` is the design stage's folder: `design.md` is the entry and the only file the script
  checks; `components.md`, `contracts.md`, and `flows/` sit beside it and are absent when the
  design carries none. Like `assets/`, the script never reads them: they produce no `gap=` and
  never block `advance`. The design stage's card and the design schemas gate them.
- `issue.md` is the container's **entry artifact**, not a stage artifact: no stage owns it,
  it produces no `gap=` line, and it never blocks `advance`. It is created with the
  container and names its branch.
- `assets/` holds context the user attached at `init` — files, text, or excerpts that
  clarify the issue. Created with the container and left empty when nothing was attached.
  Every file is linked from `issue.md`. Not state and not a stage artifact — the script
  never reads it, it produces no `gap=`, and it never blocks `advance`.
- Every stage from `start` onward produces its artifacts; a stage can be passed
  over only by starting the container after it. A design pass with nothing to
  decide renews `design.md` with what was considered and why it stands.
- An absent artifact for the current stage blocks `advance`, and `current`
  reports it as a `gap=` line.
### Escalation briefs
- `escalations/` holds one brief per escalation, created with the container. The
  recorded `notes[].brief` path is the only link between the two.
- Evidence, not state: the script checks that the file exists and never reads it. A
  brief whose raise was abandoned stays on disk — `notes` remains the only truth about
  what was raised.

### Consistency
- A container is consistent only when `workflow.json` exists, parses, carries
  `id`, `slug`, `created`, and `stage`, and holds a known `stage`.
- A present `start` must be a known start stage (`story`, `design`, or
  `dev`); when absent it is treated as `story`.
- A present `branch` must be `<type>/<slug>`; when absent the container has none.
- The script verifies this before it reads state and stops on the first
  inconsistent container with an `error=` line — never a partial answer.
- `list` verifies every container before printing anything, so a corrupted one
  never leaves a half-list behind.

### Editing
- `workflow.json` is machine-written state. It is never hand-edited.
- `notes` is the only append point; every append is a deliberate,
  user-confirmed transition.
