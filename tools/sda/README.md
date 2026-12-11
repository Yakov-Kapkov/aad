# SDA — Software Development Assistant

A suite of coordinated AI agents that implement a Specification-Driven Development workflow. Use it to go from a feature idea to tested, standards-compliant code without manually orchestrating each step.

`sda-ba` (optional front-end) turns a raw requirement into a ready User Story — one Actor + Gherkin — that feeds `sda-design`:

```
sda-setup skill  →  sda-ba  →  sda-design  →  implementation agent
(once, skill)       (story)     (design)        (implement)
```

---

## Setup

### 1. Run install script

Installs the **sda-setup** skill, the **sda-workflow-guide** skill, the **sda-spec-guide**
skill, the **sda-dev** skill, the **sda-create-release-notes** skill, SDA agents, and the
supporting skills — [**CLI Tool Scan**](../../skills/cli-tool-scan/),
[**Design Partner**](../../skills/design-partner/),
[**Development Workflow**](../../skills/development-workflow/),
[**Standards Compliance**](../../skills/standards-compliance/),
[**Software Design Best Practices**](../../skills/software-design-best-practices/),
[**Is Repo AI-Friendly**](../../skills/is-repo-ai-friendly/),
[**Make Repo AI-Friendly**](../../skills/make-repo-ai-friendly/),
[**Test-Driven Design**](../../skills/test-driven-design/), and
[**Behavioural Tests**](../../skills/behavioural-tests/) — into your `.copilot` user folder.

| OS | Default install location |
|---|---|
| Windows | `%USERPROFILE%\.copilot` |
| macOS / Linux | `~/.copilot` |

**PowerShell (Windows):**
```powershell
# Default — core agents only
.\scripts\powershell\install-dev-suite.ps1

# All agents
.\scripts\powershell\install-dev-suite.ps1 -Mode full

# Custom install location
.\scripts\powershell\install-dev-suite.ps1 -TargetBase "C:\my\.copilot" -Mode full
```

**Bash (macOS/Linux):**
```bash
# Default — core agents only
./scripts/bash/install-dev-suite.sh

# All agents
./scripts/bash/install-dev-suite.sh full

# Custom install location
./scripts/bash/install-dev-suite.sh -t ~/.my-copilot full
```

| Mode | Description | Agents installed |
|---|---|---|
| `short` (default) | All SDA agents — design (`sda-design`) and docs verification (`sda-docs-check`) included | All SDA agents |
| `full` | Same as `short` — mode reserved for future filtering | All SDA agents |

> **Note:** Make sure your IDE is configured to load agents, skills, and prompts from the install location.

### 2. Initialize the project

In a new Copilot chat, say:

```
Setup sda tool
```

The `sda-setup` skill scaffolds `.sda/` with resource files and writes `project-config.json`. Commands come from your repo's own context — the AI readme and the docs it routes to; when nothing is documented, the agents infer from the repo's own files.

---

## Usage

### Plan in a workflow — `/sda.workflow.init`

Planning artifacts live in a **workflow**: a numbered container for one requirement.

```
.sda/workflows/
  001. const-refactoring/
    workflow.json          script-written state (stage + start + branch + escalation log)
    issue.md               entry artifact: container name, branch, artifact paths, issue outline
    assets/                optional: context the user attached (files, text, excerpts)
    user-story.md          owner: sda-ba
    design/                owner: sda-design — one design
      design.md              the entry: overall design + index of every file below
      components.md          the component model
      contracts.md           the seams, each with its spec
      flows/                 one file per flow, with its pseudo-tests
    dev-report.md          owner: implementation agent
    release-notes.md       owner: implementation agent — the deployment runbook
    escalations/           one evidence brief per escalation
```

`init` creates the container on its **own branch** — `<type>/<slug>`, one of `feature`, `fix`,
`chore`, `refactor`, `docs`, `test` (e.g. `fix/localization-bugfixes`) — and checks it out
before writing anything, so a failed creation leaves no container behind. The type is inferred
from the issue, asked for only when the issue leaves it unclear. The branch is held by
`workflow.json` and printed by `current` as `branch=`.

`init` also writes the container's **`issue.md`** — the entry artifact, holding the container
name, its branch, the artifact paths, the issue in the user's own words, and a link to each
asset the user attached: an outline, not a requirements spec, with no design or implementation
detail.
Files, text, or excerpts the user attaches are saved under the container's `assets/` folder and
linked from `issue.md`. Every stage starts from it, so the work is never re-stated:
`/sda.workflow.story.issue` (`sda-ba`),
`/sda.workflow.design.issue` (`sda-design`), or `/sda.workflow.dev.issue` (plain mode — no agent set).

Create one with `/sda.workflow.init`, then start the owning agent on it in its own session. The
`sda-workflow` agent is the orchestrator surface: it reports where a container sits, names the next
action and its owning agent, and runs `init`, a user-requested `escalate`, `advance`, and a user-requested
`commit` — delegating the commit to `commit` with links to the workflow's artifacts as the recorded intention, which it reads to ground the message.
After `init` it opens one nested session per stage of the container, so every stage of a workflow
is grouped under the orchestrator's session; the agent cannot be chosen by the session call, so each
one names the agent to select and the entry prompt to paste.
The stage machine is `story → design → dev → ready`: `init` starts at `story` by default, or at
`design` / `dev` for pure technical work that has no user-visible change — the stages before the
start are skipped and produce no artifact. `dev` is the single implementation stage: it counts as
complete once `dev-report.md` and `release-notes.md` exist at the container root, so a container
cannot reach `ready` without both. `advance` moves forward exactly one stage, and `escalate` moves back — recording why, plus a **brief** holding the
evidence — when the current stage cannot finish on the artifacts it was given. The script refuses
a raise without a brief, so the blocked stage writes it first (`sda-scribe` numbers and names it);
the target stage reads the brief, then the artifact it cites, renews its own artifact, and closes
the escalation with `resolve`. While an escalation is open, `advance` is refused.

A stage agent works a workflow session by following the **`sda-workflow-guide`** skill: the
stage-entry prompt declares the session and points at it. The skill is the whole workflow layer —
the workflow CLI (`list`, `current`, `read`, `init`, `advance`, `escalate`, `resolve`), the fixed
container paths, the stage gate, the finish/escalate/resolve steps, one card per role (orchestrator,
and one stage card per stage naming its artifact, input, and escalation targets), plus the state-script
twins and both workflow schemas — so the producers' own files
carry none of that, just a dispatch line and the escalation-evidence rule. Nothing about the workflow
layer is a `project-config.json` key. The `sda-workflow` orchestrator owns `init`, and may raise a user-requested
escalation from any stage with an upstream. `sda-design` works a workflow container only;
`sda-ba` may also run ad hoc for requirements-only sessions; implementation agents may also
handle ad-hoc requests.

### Capture the requirement — `sda-ba`

```
Draft a story for <raw requirement here>
```

Requirements documentation only — no story:

```
Add an NFR for <quality> to <feature> requirements
```

Turns a raw requirement into requirements documentation, one **ready User Story** — a
single Actor statement plus Gherkin scenarios (happy / negative / edge) with measurable
NFRs — or both. One actor per story; multi-actor requests are split. `sda-ba` captures
*what* and *why*, never *how* — design, implementation, and QA specs belong to the later
agents.

`sda-ba` works from requirements documentation only — in any repo or source — and never
investigates the implementation or the change's design / dev / QA artifacts. A requirement
that contradicts an existing one is flagged to the user, never resolved silently. A
requirements change ships together with the AI readme routing that makes it reachable —
but never with a features-list entry, which records delivery. A requirements-only change
needs no workflow container; it runs ad hoc.

### Implement — any agent (plain mode)

```
Implement the order-list endpoint.
```

For quick, one-off changes:

```
Fix the bug where createOrder throws when quantity is 0.
```

The `dev` stage needs no custom agent. The design folder carries the acceptance criteria — every
flow's pseudo-tests — so a plain session loads the `sda-dev` skill, which splits the design into
workstreams, carries each through `development-workflow` (RED → GREEN → REFACTOR, gates per slice)
and `behavioural-tests` (what a test may assert), runs the repo's own checks, and writes the
container's `dev-report.md` and `release-notes.md`, each criterion marked passing or named as a
deviation. Every test traces to a pseudo-test; a behaviour no pseudo-test states is a question for
the design, never a silent test. The container advances to `ready` only once both artifacts exist.
Any implementation agent may run the stage instead; `/sda.workflow.dev.issue` sets no agent, so it
runs in whichever session pastes it.

A refactoring pass runs in a fresh context through `sda-refactor` — *"refactor these files"*,
passing the paths or globs of every file to refactor. It derives the tests, subproject, and checks,
changes structure only, and reverts any change that breaks a test. It reports `Refused` instead of
asking when the scope is missing or no test covers the symbols, and returns anything past its
subproject as a proposed follow-up. `sda-dev-quality` reports the repo's gates on request.

### Design — `sda-design`

> Requires `full` install mode.

One agent, any altitude — judged from what is being discussed:

- **Whole-system work** — new app/platform, service boundaries, conventions, vocabulary:
  ```
  Design the architecture for the notification subproject.
  ```
  Discovers the repo's subprojects via `sda-code-explore`, then delegates the
  global `docs/` (architecture, vocabulary, index, conventions, adrs,
  diagrams) + one `docs/` per subproject, the
  readme outlines (AI readme + human README each), and a spec file for every
  boundary it documents — to `sda-scribe`.
- **Feature work** — a specific feature or bounded context:
  ```
  Design a feature for paginated order listing filtered by status.
  ```
  Records conventions and ADRs, updates the features section of all readmes, writes a spec
  file for every boundary the feature crosses, and records the design in the workflow's
  `design/` folder.

`sda-design` is conversational. It pressure-tests the design **you** propose rather than authoring it — describe the area you're tackling, defend your direction against its push-back on complexity and risk, and iterate together before committing. A behaviour-changing design fills that folder: **`components.md`** — the components, the subproject each ships in, their levels, and whether each is new or existing, the vocabulary the flows are written in; **`contracts.md`** — the seams between them, each with its spec; and **`flows/`** — one file per flow, holding its trigger, the components it crosses, its terminal and failure outcomes, with the pseudo-tests that pin each, written in the subproject's own language with the noise removed. The flows are the feature's acceptance criteria: the implementation stage turns every pseudo-test into a runnable test, and the change is done when all of them pass. Once the folder and its entry are written, it is verified in one round — `sda-design-verify` judges each flow file against the flow schema, each pseudo-test against the `behavioural-tests` rules, and a preserved flow against the code; blockers go back to `sda-design`, advice goes to you as a decision. Cross-file consistency — names against `components.md`, outcome counts, criterion ids, model order — and conformance to the conventions and ADRs the session recorded are `sda-docs-check`'s, run in the same round; every finding is settled in one pass and the entry renewed. The folder's entry, **`design/design.md`**, is renewed in place every session — the overall design, the settled constraints, the acceptance criteria, and an index linking every other file — so the next agent reads a compact map instead of the full conversation.

### Author the QA acceptance spec — `sda-qa-task`

`sda-qa-task` writes the black-box `qa-task.md` that `sda-qa` verifies. Invoke it
directly to spec **existing** behaviour:

```
Author a QA spec to verify the order-list page shows new orders after creation.
```

It translates user-observable acceptance intent into reachable, black-box
functional requirements — never DOM- or implementation-level assertions — and
delegates the file write to `sda-scribe`. Specs live under `.sda/issues/`.

### Verify acceptance — `sda-qa`

`sda-qa` verifies a running application against a `qa-task.md` (its black-box
spec of functional requirements). It is always invoked by you — never by
another agent. First author the spec with
[`sda-qa-task`](#author-the-qa-acceptance-spec--sda-qa-task), then run the
verification:

```
QA the order-list spec.
```

`sda-qa` starts the app, drives a real browser/CLI through the functional
requirements, and writes a `qa-report.md` (beside the spec) with per-requirement
PASS/FAIL and evidence. It is read-only on source code and never fixes what it
finds — it reports, and leaves routing to you.

---

## Agents

### Pipeline agents

| Agent | Role | Model | Tools |
|---|---|---|---|
| `sda-ba` | Business Analyst — elicits a raw requirement into requirements documentation, one ready User Story (Actor + Gherkin + measurable NFRs), or both; works from requirements documentation only, flags contradictions with existing requirements, and owns the requirements docs together with the readme routing that exposes them; gated by two checklists (Definition of Ready for stories, requirements conformance for doc changes) | Claude Sonnet 5 | read, search, agent, edit, execute |
| `sda-design` | System architecture + feature design — components, contracts, diagrams, the design folder (entry, components, contracts, flows), convention + ADR docs | Claude Sonnet 5 | read, search, agent, execute |
| `sda-qa-task` | Authors the black-box acceptance spec (`qa-task.md`) for existing behaviour | Claude Sonnet 5 | read, search, execute, agent |
| `sda-qa` | Runtime acceptance QA — starts the app, drives a real browser/CLI through the functional requirements, writes `qa-report.md` (read-only on source) | Claude Sonnet 5 | read, edit, search, execute, browser |
| `sda-workflow` | Workflow orchestrator surface — reports where a container sits, names the single next action and its owner, owns `init` (plus the container's branch, `issue.md`, `assets/`, and the per-stage nested sessions), a user-requested escalation, `advance` on request, and a user-requested commit (delegated to `commit` with links to the workflow's artifacts), and delegates the escalation brief to sda-scribe. Follows the `sda-workflow-guide` skill's orchestrator card; never triggers a producer, never resolves an escalation | Claude Sonnet 5 | all (none declared) |

### Support agents (delegated, or invoked directly)

| Agent | Role | Model | Tools |
|---|---|---|---|
| `sda-scribe` | Universal scribe: writes qa-task.md, convention + ADR docs, design docs, requirements docs, the design folder (entry, components, contracts, flows), contract specs, manifest.md, and a mechanical doc change | Claude Haiku 4.5 | read, edit, search |
| `sda-code-explore` | Fast read-only codebase exploration (invoked by sda-qa-task, sda-design, and implementation sessions) | Claude Haiku 4.5 | read, search |
| `sda-web-explore` | Web research — fetches live API docs and library specs (invoked by sda-design) | Claude Haiku 4.5 | web |
| `sda-refactor` | Behaviour-preserving refactor pass — deduplication, naming, structure, simplification — over the `scope` it is given: the paths or globs naming every file to refactor, each taken whole. Derivatives (tests, subproject, checks) are resolved, never requested. Works inside the subproject the resolved files belong to; a duplication spanning two subprojects is returned as a proposed follow-up, never applied. Reverts any change that breaks a test. `Refused` — not a question — when `scope` is missing or no test covers the symbols. Model-invoked only: picked up by an implementation session that needs a fresh context. | Claude Sonnet 5 | read, edit, search, execute |
| `sda-dev-quality` | Runs quality gates (types, lint, tests, coverage, build, pre-merge) in **local** (target files) or **global** (whole scope) mode. Check-and-report only — never fixes. Standalone, or on an implementation session's request. | Claude Haiku 4.5 | execute |
| `sda-docs-check` | Verifies the docs tree (global + per-subproject) + convention/ADR-doc integrity + drift, the design folder's internal consistency and its conformance to the conventions/ADRs a design session recorded, and AI-readme routing (AGENTS.md/CLAUDE.md links, feature list) against reality. Full scope, design-folder-only on a re-verify round, or targeted on the files an implementation session just wrote. Check-and-report only — never fixes. Invoked by sda-design and by implementation sessions. | Claude Sonnet 5 | read, search, execute, agent |
| `sda-diagram-writer` | Renders Mermaid diagrams from structured `DIAGRAM` blocks into `.md` files, returning the written path. Invoked by sda-design. | Claude Sonnet 5 | edit |
| `sda-design-verify` | Verifies each flow file against the flow schema and each pseudo-test against the behavioural-test rules, and a preserved flow against the code. Check-and-report only — never fixes. Invoked only by sda-design. | Claude Sonnet 5 | read, search, agent |


**Model configuration:** Every agent ships its model in its own frontmatter. Override at install time with `-Models` (PowerShell) or `-m` (bash). See [Model configuration](#model-configuration).

`sda-refactor` is implementation's only subagent: it takes the paths or globs of every file to refactor from its caller, resolves the tests, subproject, and checks itself, and never asks a question — a missing scope or uncovered symbols is a `Refused` result. A mechanical doc change routes to `sda-scribe` (write) and then `sda-docs-check` (targeted verification).

`sda-scribe` is the universal scribe for SDA planning and implementation agents — it writes qa-task.md, convention + ADR docs, design docs, requirements docs, the design folder (entry, components, contracts, flows), contract spec files, and manifest.md. It exists for callers that cannot write themselves (`sda-design`, `sda-qa-task`) or that face a schema-heavy format. It uses Haiku for cost efficiency since it performs no reasoning — only schema formatting and file I/O. `sda-code-explore` is invoked by `sda-qa-task`, `sda-design`, and implementation sessions for codebase research — also Haiku, since it only reads and reports. `sda-web-explore` is invoked by `sda-design` for live web/API research when documentation may have changed. `sda-design-verify` is invoked by `sda-design` once the design folder and its entry are written, alongside `sda-docs-check`: it reads each flow file, applies the flow schema and the `behavioural-tests` rules, checks a preserved flow against the code, and reports — the design agent keeps ownership of every fix.

All pipeline agents are user-invokable and used as needed. `sda-refactor` is the exception — subagent-only, model-invoked by an implementation session that needs a fresh context, so it is never named directly by the user. `sda-design-verify` is likewise subagent-only, invoked by `sda-design` and by nothing else, so a design is verified by a context that did not write it.

### Skills

| Skill | Role |
|---|---|
| `sda-setup` | Scaffolds `.sda/` folder with resource files — schemas, scripts, and config example |
| `sda-workflow-guide` | The workflow layer — the workflow CLI, the fixed container paths and script location, the stage gate, finish/escalate/resolve steps, the orchestrator card, one stage card per stage, the state-script twins, and both workflow schemas |
| `sda-spec-guide` | Contract spec conventions — the spec model, storage layout, metadata, and content rules |
| `sda-dev` | The `dev` stage procedure — splits a design into workstreams, freezes the shared contracts first, waves the work, delegates gates to `sda-dev-quality`, sweeps across workstreams with `sda-refactor`, and writes `dev-report.md` + `release-notes.md` |
| `sda-create-release-notes` | Writes `release-notes.md` — the deployment runbook: how the change reaches each environment and what the pipeline cannot do |
| `development-workflow` | The default development process — slices, RED → GREEN → REFACTOR, quality gates per phase, refactoring in a subagent. Loaded by `sda-dev` and by implementation sessions |
| `design-partner` | The pressure-testing posture — ownership, option format, consistency and completeness checks, the risk classes each flow is attacked against, quality rules, altitude discipline, and a per-round acceptance checklist. Loaded by `sda-design`; usable without SDA |
| `test-driven-design` | The design method — the participant vocabulary, how flows are cut and grouped, the pseudo-tests a behaviour change needs, and what earns one. Loaded by `sda-design` |
| `behavioural-tests` | What a test may assert, name, and expect — black-box participants, one outcome per test, expected values from the design. Loaded wherever a pseudo-test or a runnable test is written; reusable outside SDA |
| `software-design-best-practices` | Language-agnostic design practices behind a two-level route table — interface shapes, error strategies, data models, layer boundaries, UI structure. No agent file names it: its description is the trigger, so `sda-design` picks it up when a round settles a shape; advisory, and reusable outside SDA |

### Prompts

| Prompt | Role |
|---|---|
| `sda.qa.session-run` | Triggers sda-qa agent — runs QA verification |
| `sda.qa.task-create` | Triggers sda-qa-task agent — creates a QA spec |
| `sda.setup` | Sets up SDA tool — scaffolds `.sda/` and writes `project-config.json` |
| `sda.docs.reconcile` | Runs the `make-repo-ai-friendly` skill's **Reconcile** mode — repo-wide by default, or one named subproject, artifact, or file |
| `sda.workflow.init` | Creates a workflow container for one requirement on its own branch (`<type>/<slug>`), writes `issue.md` (which names that branch) and any attached assets, opens one nested session per stage through `dev`, then names the agent and entry prompt for each |
| `sda.workflow.status` | Reports where the workflow containers sit, ending with the single next action and the agent that owns it |
| `sda.workflow.advance` | Moves a workflow forward one stage, after showing the state and confirming |
| `sda.workflow.escalate` | Sends a workflow back a stage — elicits what is wrong, writes the evidence brief, then raises |
| `sda.workflow.handle-escalation` | Handles the open escalation in the current session — the escalated-to stage agent runs its resolve steps |
| `sda.workflow.story.issue` | Starts the story stage from the container's `issue.md` — switches to the sda-ba agent |
| `sda.workflow.design.issue` | Starts the design stage from the container's `issue.md` — switches to the sda-design agent |
| `sda.workflow.dev.issue` | Starts the dev stage from the container's `issue.md` — sets no agent, so plain mode runs it and the `sda-dev` skill carries the procedure; the stage accepts any implementation agent |

---

## Dev stage

```
INIT  (once per project)
  sda-setup scaffolds .sda/ and writes .sda/project-config.json.
  Commands are read at run time from the repo's own context.

dev stage — plain mode, from the container's design/ folder, via the sda-dev skill
  Reads design/design.md, then components.md, contracts.md, and only the flows the work touches.
  Freezes the shared contracts, then waves the workstreams; each slice runs RED → GREEN → REFACTOR.
  Implements until every pseudo-test of those flows passes as a runnable test.
  A mechanical doc change goes through sda-scribe, then sda-docs-check (targeted).
  Runs the repo's own checks (tests, types, lint, format, build).
  Writes dev-report.md — each design criterion passing or named as a deviation — and release-notes.md.

refactor pass (optional)
  sda-refactor takes one required input — the paths or globs of every file to refactor, each taken
  whole — and derives the rest; `Refused` when the scope is missing or no test covers the symbols.
  Behaviour-preserving; reverts any change that breaks a test.
```

---

## Configuration

Project-scaffolded resources are read from a `.sda/` folder in the project root (may be git-ignored); the workflow layer — script and schemas — ships inside the `sda-workflow-guide` skill. Agents always use exact literal paths — they never search for these files.

| Resource | Path |
|---|---|
| Project config | `.sda/project-config.json` — every agent reads it by exact path; no injection hook |
| Project config reference | `.sda/project-config.reference.yml` |
| User Story schema | `.sda/resources/ba/user-story-schema.md` |
| User Story | `.sda/workflows/<NNN>. <slug>/user-story.md` |
| QA acceptance spec | `.sda/issues/<NNN>-<slug>/qa-task.md` |
| QA report | `.sda/issues/<NNN>-<slug>/qa-report.md` |
| QA credentials | `.sda/secrets/qa.secrets.env` (git-ignored) |
| Design + convention + ADR + requirements schemas | `{docsSkill}` skill (`make-repo-ai-friendly`) — load it by name; `assets/schema-index.md` routes to the readme-outline, docs-index, architecture, vocabulary, requirements, convention, ADR, coding-standards, and docs-map schemas |
| AI-friendliness artifact list + link checker | `is-repo-ai-friendly` skill — load it by name; `SKILL.md` holds the artifact list, and `assets/scripts/check-links.*` resolves links |
| Design schemas | `.sda/resources/design/*.md` — one per document: the entry, the component model, the contracts, and the flow file |
| Design entry | `.sda/workflows/<NNN>. <slug>/design/design.md` — the folder's entry |
| Design components | `.sda/workflows/<NNN>. <slug>/design/components.md` |
| Design contracts | `.sda/workflows/<NNN>. <slug>/design/contracts.md` |
| Design flows | `.sda/workflows/<NNN>. <slug>/design/flows/<NN>-<slug>.md` |
| Workflow container | `.sda/workflows/<NNN>. <slug>/` |
| Workflow state | `.sda/workflows/<NNN>. <slug>/workflow.json` |
| Workflow entry artifact | `.sda/workflows/<NNN>. <slug>/issue.md` |
| Workflow assets | `.sda/workflows/<NNN>. <slug>/assets/` — context the user attached at init |
| Dev report (workflow) | `.sda/workflows/<NNN>. <slug>/dev-report.md` — the `dev` stage's artifact |
| Release notes (workflow) | `.sda/workflows/<NNN>. <slug>/release-notes.md` — the `dev` stage's deployment runbook |
| Escalation brief | `.sda/workflows/<NNN>. <slug>/escalations/<NNN>. <yyyy-MM-dd_HH-mm>-<from>-to-<to>.md` |
| Workflow schema | `sda-workflow-guide` skill — `assets/workflow-schema.md` |
| Escalation brief schema | `sda-workflow-guide` skill — `assets/escalation-brief-schema.md` |
| Workflow state script | `sda-workflow-guide` skill — `scripts/workflow.ps1` or `scripts/workflow.sh`, resolved from the skill folder |
| Link checker | `check-links` in the `is-repo-ai-friendly` skill — links resolve; `-NoFence`, `-NoPathToken`, `-Forbid` |
| Tree checker | `check-tree` in the `{docsSkill}` skill — `index.md` routing, orphan, duplicate row |
| Design docs (global) | `docs/` — `architecture.md`, `vocabulary.md`, `index.md`, `conventions/`, `adrs/`, `diagrams/` |
| Design docs (per-subproject) | `<subproject>/docs/` — `architecture.md`, `index.md`, `vocabulary.md`, `conventions/`, `adrs/`, `diagrams/` |
| Convention docs (per-subproject) | `<subproject>/docs/conventions/<feature>/` — `index.md` + descriptive kebab-case `.md` files (`shared/` for cross-cutting) |
| ADR docs (per-subproject) | `<subproject>/docs/adrs/<feature>/` — `index.md` + descriptive kebab-case `.md` files (`shared/` for cross-cutting) |
| Requirements docs (per-subproject) | `<subproject>/docs/requirements/` — `index.md` at every level + `<feature>/[<concern>/]<item>.md` + `nfr.md` |

On macOS/Linux, `setup.sh` marks every `*.sh` it copies into `.sda/scripts/` executable, so every
script run by path is invoked by its raw relative path — never
with a `bash`/`sh`/`zsh` prefix. The exceptions: the installers, third-party executables, and the
workflow state script — which ships inside the `sda-workflow-guide`
skill and is therefore invoked by its absolute, quoted path.

### Model configuration

Every agent carries a `model:` line in its own frontmatter — that value is the default. `project-config.json` holds no model key. To install with different models, pass `agent=model` assignments, which the installer patches into the installed frontmatter:

- **PowerShell:** `-Models 'sda-design=Claude Opus 4'` (repeatable)
- **bash:** `-m "sda-design=Claude Opus 4"` (repeatable)

Example:
```powershell
.\scripts\powershell\install-dev-suite.ps1 -Models 'sda-design=Claude Opus 4','sda-refactor=Claude Haiku 4.5'
```
```bash
./scripts/bash/install-dev-suite.sh -m "sda-design=Claude Opus 4" -m "sda-refactor=Claude Haiku 4.5"
```

Specify versioned model names — the installer writes the value verbatim, resolving nothing.

| Agent | Role | Shipped model |
|---|---|---|
| `sda-workflow` | Workflow orchestrator: container position, next action, `init` (writes `issue.md`, `assets/`, and the per-stage nested sessions) / `escalate` / `commit` (`advance` on request) | `Claude Sonnet 5` |
| `sda-ba` | Authors requirements documentation and User Stories | `Claude Sonnet 5` |
| `sda-design` | System + feature design; owns the doc tree and readmes | `Claude Sonnet 5` |
| `sda-qa-task` | Authors the black-box QA acceptance spec | `Claude Sonnet 5` |
| `sda-scribe` | Universal scribe: qa-task.md, convention + ADR docs, design docs, contract specs, manifest.md | `Claude Haiku 4.5` |
| `sda-code-explore` | Fast codebase exploration | `Claude Haiku 4.5` |
| `sda-web-explore` | Web research — live API and library docs | `Claude Haiku 4.5` |
| `sda-diagram-writer` | Renders Mermaid diagrams to `.md` files | `Claude Sonnet 5` |
| `sda-qa` | Runtime acceptance QA | `Claude Sonnet 5` |
| `sda-refactor` | Behaviour-preserving refactor pass over caller-supplied scope | `Claude Sonnet 5` |
| `sda-dev-quality` | Runs per-scope quality gates | `Claude Haiku 4.5` |
| `sda-docs-check` | Verifies docs tree + convention/ADR docs + design-folder consistency + AI-readme routing | `Claude Sonnet 5` |
| `sda-design-verify` | Verifies the flows against the flow schema and the behavioural-test rules, and preserved flows against the code | `Claude Sonnet 5` |

**Resolution:** none. The shipped value is the frontmatter's own; an installer override replaces it verbatim. Re-run the installer with a different `-Models` / `-m` value to change it.

### Where checks come from

Agents run the repository's own checks. Each phase and gate reports pass/fail;
a check the repo does not provide is reported `❌ unable to verify`.

### project-config.json

Written by the `sda-setup` skill and read by each agent that needs a key, by exact path, before it resolves any path or skill name. Agent hooks are not used.

| Field | Type | Default | Description |
|---|---|---|---|
| `docsSkill` | `string` | `make-repo-ai-friendly` | Name of the skill carrying the docs-map schema, the default tree profile, and the doc schemas. Loaded by `sda-design`, `sda-scribe`, `sda-ba`, and `sda-docs-check`. |
| `paths.specs` | `string` | `.sda/specs` | Root folder for specification files (OpenAPI, JSON Schema, etc.). Written by sda-scribe — `sda-design` creates specs, implementation amends an existing one. Read by sda-design, sda-qa-task, and sda-docs-check. |
| `paths.issues` | `string` | `.sda/issues` | Root folder for QA specs: each `<NNN>-<slug>/` holds a `qa-task.md` authored by sda-qa-task and the `qa-report.md` written by sda-qa. |
| `paths.secrets` | `string` | `.sda/secrets` | Git-ignored folder holding `qa.secrets.env` credentials used by sda-qa. |
| `scripts.loadQaSecrets` | `string` | `.sda/scripts/qa/load-qa-secrets.ps1` | Path to the QA secrets loader script (legacy — superseded by `qaSessionInit`). Still used as a fallback when `qaSessionInit` is absent. Use the `.sh` variant on Bash/Unix. |
| `scripts.listQaSecrets` | `string` | `.sda/scripts/qa/list-qa-secrets.ps1` | Path to the QA secrets lister script. Called by sda-qa-task to discover existing credential key names. Use the `.sh` variant on Bash/Unix. |
| `scripts.qaSessionInit` | `string` | `.sda/scripts/qa/qa-session-init.ps1` | Path to the QA session init script. Dot-sourced by sda-qa at Phase 2; sets UTF-8 encoding and loads credentials. Outputs a combined summary and `var_name \| is_empty` table. Use the `.sh` variant on Bash/Unix. |
| `docsCheck.enabled` | `boolean` | `true` | Turns `sda-docs-check` off for a repo whose docs must not be maintained or verified. When false the agent reports `docs-check disabled` and runs nothing. |
| `scripts.invokeHttp` | `string` | `.sda/scripts/qa/invoke-http.ps1` | Path to the HTTP helper script. Called by sda-qa for every CLI/HTTP request; outputs `STATUS: N` and `BODY: ...`; supports `-StatusOnly` / `--status-only`. Use the `.sh` variant on Bash/Unix. |

Workflow containers, their state, and the state script are **not** configurable: `.sda/workflows/`
and the skill's `scripts/workflow.ps1` / `workflow.sh` are fixed, and no config key exposes them.

Example:
```json
{
  "scripts": {
    "loadQaSecrets": ".sda/scripts/qa/load-qa-secrets.ps1"
  },
  "paths": {
    "specs": ".sda/specs",
    "issues": ".sda/issues",
    "secrets": ".sda/secrets"
  }
}
```

### Standards files

Coding standards apply to every change; every rule is mandatory, none optional. `sda-refactor` follows the repo's standards and reports a violation it finds in untouched code rather than fixing it.

---

## Tests

Scripts that ship in `skills/sda-setup/assets/` and `skills/sda-workflow-guide/scripts/` are
covered by tests that live **beside the code
they test**, named `_<subject>.Tests.ps1`. Tests never ship: the skill installers prune
`_*.Tests.*` from the installed copy, and none is copied into a project's `.sda/`.

| Test | Covers | Asserts |
|---|---|---|
| `_twins.Tests.ps1` | `sda-workflow-guide/scripts/workflow.ps1` and `sda-workflow-guide/scripts/workflow.sh` | One scenario sequence, run against both twins: stdout, exit code, and the written `workflow.json` must match. A few refusals are also checked against the documented contract, not just against each other — a corrupted container must stop `list` without printing a partial list |

The two workflow scripts are one contract with two implementations, and nothing else compares
them, so a change to either can diverge from the other in silence. Run the harness after
editing one:

```powershell
powershell -NoProfile -File tools/sda/skills/sda-workflow-guide/scripts/_twins.Tests.ps1
```

It prints `PASS`/`FAIL` and exits 0/1. Its scratch lives in `.test-scratch/workflow-twins/` —
the shared, gitignored test scratch root — and is removed on a green run, so after a failure the
two temp roots and their step-by-step transcripts are still there to inspect. It needs Git Bash
and `jq`, and skips with a message when either is missing.

Covered today: the stage machine and its artifact gate, the `dev` gate over the container's `dev-report.md` + `release-notes.md`, non-`story` start stages and the skipped
prefix, the escalation brief gate, `--to` jumps, displayed open-ness and LIFO unwind,
container-consistency verification, and CLI misuse.

---

## Key design constraints

- **The `sda-setup` skill runs once per project, not per change.** Re-run it to refresh config or scripts.
- **`sda-design` is read-only.** It researches and decides content, but never edits any file — all writes are delegated to `sda-scribe`.
- **One docs writer.** `sda-refactor` never edits docs. A **mechanical** doc change (new entry in an existing format) goes through `sda-scribe` (write) → `sda-docs-check` (targeted verify); a **semantic** one (new concept, convention, ADR, vocabulary, tree structure, routing) goes through `sda-design`.
- **One owner per planning artifact.** Story → `sda-ba`, design → `sda-design`, dev report → the implementation agent that ran the `dev` stage; every other agent is read-only on them. `workflow.json` is written by its script only — never hand-edited.
- **One spec creator.** `sda-design` creates a spec for every boundary a feature crosses, before implementation begins; implementation may only amend an existing spec through an anchored delta, never create one. A missing spec hard-stops implementation.
- **An undocumented command is reported `❌ unable to verify`.** Never invent a substitute.
- **Standards are mandatory, always.** `sda-refactor` follows the repo's coding standards before it writes — even for trivial fixes.
- **Quality checks are non-negotiable.** After any code change, the repo's gates (tests, coverage, pre-merge, types, lint, full test suite) must run and pass before finishing — the implementation session runs them, and `sda-dev-quality` reports them on request.
- **Complexity is proportional.** `sda-design` matches design depth to scope — no patterns, abstractions, or architectural discussions for small, single-file changes.
