# Behavioural Tests — Skill

A Copilot skill defining what makes a test behavioural: it asserts an observable outcome and
treats every participant as a black box. One rule set, applied twice — to the pseudo-tests a
design records, and to the runnable tests an implementation writes.

---

## Setup

The skill is self-contained — the rules ship inside this folder and are copied as-is on install.
Install it with the dev-suite installer or on its own.

**PowerShell (Windows):**
```powershell
# Install the full dev suite (all skills, including this one)
.\scripts\powershell\install-dev-suite.ps1

# Install only this skill
.\scripts\powershell\install-skill.ps1 -TargetBase "$env:USERPROFILE\.copilot" -Name "behavioural-tests"
```

**Bash (macOS / Linux):**
```bash
# Install the full dev suite
./scripts/bash/install-dev-suite.sh

# Install only this skill
./scripts/bash/install-skill.sh -t "$HOME/.copilot" -n "behavioural-tests"
```

Installs to `~/.copilot/skills/behavioural-tests/` by default.

---

## What's Inside

| File | Purpose |
|---|---|
| `SKILL.md` | The rules — scope, black-box assertions, reachable preconditions, expected values, the ✅/🚫 table |

---

## Usage

Load it before writing any test, in either stage:

```
Write the tests for this behaviour.
```

```
Review these tests — are they behavioural?
```

---

## Boundaries

This skill is **rules only**. It does not define where tests are stored, what fields a pseudo-test
carries, how a collaborator is mocked, or how a suite is structured — the recording method, the
project's schemas, and the language standards own those.

The method that records a design as pseudo-tests is the
[`test-driven-design`](../test-driven-design/README.md) skill; the language rules are the
[`standards-compliance`](../standards-compliance/README.md) skill's.
