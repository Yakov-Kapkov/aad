---
name: sda-create-release-notes
description: "Produce release-notes.md — the deployment runbook for a change. Use when: asked for release notes, a deployment runbook, or 'what do I have to do to deploy this'; at the end of a dev session."
---

# Create release notes

One change, every environment. The reader has not seen the session: they open the file and finish
the deployment without asking a question.

**Everything in the file is an instruction.** Scope gets two or three lines; feature description,
architecture and design rationale stay out. If a sentence does not tell the reader to do
something, to check something, or what the pipeline already did for them, delete it.

## Everything you need is already here

You implemented this change against a design and the compliance pass confirmed the code matches
it. The design, the diff and the passing checks are in this session.

Do not re-read the codebase for what was built, and do not audit it for drift — the compliance
pass already did that. Release notes add only what the session does not yet hold: the deployment
order, the values each environment needs, and the manual steps no pipeline performs. If a value
the runbook depends on is in neither the design nor the session, ask the user rather than guess.

## Where it goes

- **Default:** `release-notes.md` at the root of the project or workflow container the session
  runs in — beside `design/` inside a workflow container; the repo root if there is none.
- **The user named a path:** use it verbatim.

## Shape

Fill [the template](./assets/release-notes-template.md). Five parts, in this order:

1. **Scope** — what the change is, two or three lines, plus one line on what the pipeline handles.
2. **Manual steps, once per environment** — numbered, each with its command and why it cannot be
   automated. One table of per-environment values, dev and prod as columns.
3. **Trigger the deployment** — how a deploy starts, then one subsection per environment: what
   ships, what differs on the first run, what is one-way.
4. **Verify the deployment** — checks with their expected result, cheapest and least destructive
   first. Anything that writes or sends goes last, and says so.
5. **If the deploy fails** — a short symptom → action table.

## Rules the reader pays for

- **A step names its target.** One environment selector at the top; every name derives from it.
- **Flag what cannot be undone.** A recreate, a delete, a one-way cutover is called out inline.
- **Flag what breaks nothing.** An optional cleanup says so, and says what to leave alone.
- **Write the check as an assertion.** Every verification line carries what success looks like.
- **Keep it environment-symmetric.** One runbook, differences in their own subsection.
- **Point, don't duplicate.** Repo-wide setup belongs in the deployment doc; link it and stop.

## Finish

1. Read it as the stranger: every step executable, every value concrete or a visible placeholder.
2. Run the project's formatter if one is configured.
3. Report the path and the manual step count. If nothing is manual, say so.

