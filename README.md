# ai

A collection of reusable AI agents, prompt workflows, skills, and language standards.
Everything here is designed to be dropped into a project and used immediately with GitHub Copilot.

---

## Contents

### [`agents/`](agents/)

Copilot chat agents — invokable by name in the agent panel.

| Agent | Description |
|---|---|
| [`repo-author`](.github/agents/repo-author.agent.md) | Sole authoring agent for this repo's artifacts — agents, skills, prompts, instructions, plus dependent schemas, standards, docs, and scripts; applies prompt-engineering craft and enforces separation of orchestration- vs entity-level instructions |
| [`ts-tutor`](agents/ts-tutor/) | TypeScript tutor for .NET and Python developers |
| [`commit`](agents/commit/) | Analyzes working directory changes, composes conventional commit messages, and always commits and pushes. An optional `Session context:` governs the message; the agent decides single commit vs. split itself (pinned to Haiku for fast, cheap execution) |

---

### [`prompts/`](prompts/)

File-based prompt workflows — attach as `#file` references in Copilot chat, no agent
setup required.

| Folder | Description |
|---|---|
| [`prompts/commit/`](prompts/commit/) | Two prompts for the commit agent: `/commit` and `/commit-staged` — both infer session context from the conversation to govern the commit message |
| [`anything-else`](.github/prompts/anything-else.prompt.md) | End-of-task completeness review — prompts the agent to catch anything forgotten (dependents, docs, cleanup) before finishing |
| [`sync-changes`](.github/prompts/sync-changes.prompt.md) | Pulls dev-suite artifacts from the folder named in `.sync/source_path.txt`, then runs the dev tests and checks the pulled changes against this repo's quality rules |

---

### [`skills/`](skills/)

Reusable skills that extend agent capabilities.

| Skill | Description |
|---|---|
| [`behavioural-tests`](skills/behavioural-tests/README.md) | What makes a test behavioural — asserts an observable outcome, treats every participant as a black box, one outcome per test, expected values from the design; applied to a design's pseudo-tests and to the runnable tests that realise them |
| [`cli-tool-scan`](skills/cli-tool-scan/README.md) | Scans which CLI tools a repository's own commands need, reports the missing ones, and installs them after approval — never writes files or edits manifests |
| [`design-partner`](skills/design-partner/README.md) | Design-partner posture — the user owns every decision, the agent pressure-tests rather than authors, with the option format, consistency and completeness checks, the risk classes each flow is attacked against, over-/under-engineering checks, altitude discipline, and a per-round acceptance checklist; usable outside SDA |
| [`development-workflow`](skills/development-workflow/SKILL.md) | Development workflow — every coding task split into slices, each slice through RED → GREEN → REFACTOR, every phase ending on the repo's quality gates; the default development process unless the caller names another |
| [`is-repo-ai-friendly`](skills/is-repo-ai-friendly/README.md) | Defines what makes a repository AI-friendly and checks every subproject of a repo, artifact by artifact — a name-free list (vocabulary, structure, BA/designer/developer context, dev commands, QA context, deployment, run locally, operations, docs map); read-only |
| [`make-repo-ai-friendly`](skills/make-repo-ai-friendly/README.md) | Makes a repository AI-friendly — authors routing readmes (AGENTS.md/CLAUDE.md) and a root + per-subproject docs tree (architecture, vocabulary, testing, deployment, operations, requirements, conventions, ADRs, coding standards, commands), adapting it to the repo's declared contract |
| [`software-design-best-practices`](skills/software-design-best-practices/README.md) | Route-table skill mapping topic areas (web API, database, UI, layers) to language-agnostic design best-practice files — consulted while a design is pressure-tested or verified, and at spec-creation and implementation time |
| [`standards-compliance`](skills/standards-compliance/README.md) | Enforces project coding standards on all produced code changes — resolves conflicts between task descriptions and standards |
| [`test-driven-design`](skills/test-driven-design/README.md) | Test-driven design for software designers — records the user's participant vocabulary, cuts the change into flows and groups the pseudo-tests under them, and pressure-tests the user's design against them |

---

### [`tools/`](tools/)

Multi-agent tool suites.

| Tool | Description |
|---|---|
| [`sda`](tools/sda/README.md) | Software Development Assistant — coordinated agents and skills for specification-driven development (story → design → dev → ready, with optional ad-hoc requirements and QA). Planning artifacts live in numbered workflow containers (`.sda/workflows/<NNN>. <slug>/`), each created on its own branch, whose stage is held by a state script and run by the orchestrator card of the `sda-workflow-guide` skill |

---

Language standards ship with the [`standards-compliance`](skills/standards-compliance/README.md)
skill — `standards/common-standards.md` plus `standards/{language}/`.

---

### [`scripts/`](scripts/)

Installation scripts — available for both PowerShell (Windows) and Bash (macOS/Linux).

Both `install-skill` and `install-tool` support custom install scripts: if
`{source}/_installation/{cli}/install.{ext}` exists, it is invoked instead of the
default copy logic. This enables skills/tools to run custom assembly steps
or accept extra parameters (e.g. model overrides for SDA agents).

#### [`scripts/powershell/`](scripts/powershell/)

| Script | Description |
|---|---|
| `install-dev-suite.ps1` | Installs or uninstalls the dev suite (SDA tool + all skills) |
| `pull-dev-suite.ps1` | Pulls dev-suite artifacts from an installed folder back into the repo (reverse install) |
| `install-skill.ps1` | Installs a skill (delegates to custom script if present) |
| `install-tool.ps1` | Installs a tool (delegates to custom script if present) |

#### [`scripts/bash/`](scripts/bash/)

| Script | Description |
|---|---|
| `install-dev-suite.sh` | Installs or uninstalls the dev suite (SDA tool + all skills) |
| `install-skill.sh` | Installs a skill (delegates to custom script if present) |
| `install-tool.sh` | Installs a tool (delegates to custom script if present) |

---

