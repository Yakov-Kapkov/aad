# Template — copy the headings, delete what does not apply

Two or three lines: what the change is, and that this file is its deployment runbook. One line
for what the pipeline already handles, so the reader does not look for those steps. Link the
project's deployment doc and stop.

The blocks below are shells, not prose to keep: substitute the project's own tooling and delete
whatever has no bearing on this change.

````markdown
# Release notes — <change name>

<What the user can now do, in one or two sentences — no design detail.>

This file is the deployment runbook for that change. Repo-wide setup stays in
[<deployment doc>](<relative path>).

The pipeline handles <the resources it creates, configures and verifies>.

## Before you deploy — once per environment

<One line: how many manual steps, and whether they are once-only.>

Choose the environment once, then derive every name from it:

```sh
ENV=dev   # dev | prod — use the shell your deployment runs in
```

### 1. <The manual step the pipeline cannot do>

<Why it cannot be automated — one sentence, and what breaks without it.>

```sh
<copy-pasteable command, target derived from $ENV>
```

<The trap worth naming: what the command does not report, what to unset, what to leave alone.>

### 2. <Optional cleanup, if any>

<State that skipping it breaks nothing, and what to leave alone.>

### 3. Confirm the pipeline inputs

No new secret, variable or setting is required. <Or: the new inputs are the following.>

| name | kind | dev | prod |
| --- | --- | --- | --- |
| `<NAME>` | secret / variable / setting | `<dev value>` | `<prod value>` |

<List the values shared by both environments inline.>
List what already exists with the pipeline's own CLI before adding anything.

<Access already granted — the role, the scope — one line.>

## Trigger the deployment

<How a deploy starts: which merge, or how a manual dispatch is requested.>

### dev

1. <What to merge, or how to dispatch.>
2. **First run:** <what happens once and never again — a verification poll, a recreate.>
3. <What to wait for, and what is merely degraded while waiting.>
4. <Do not proceed to the next environment until the checks pass.>

### prod

1. <What to merge — only after the previous environment passes.>
2. <Anything destructive or one-way in this environment.>
3. <Environment-specific limits or exactness requirements.>

## Verify the deployment

Set the targets, then run the checks.

```sh
<host and origin setup for $ENV>
```

```sh
# 1. <cheapest check, writes nothing>
<command>
# expect <exact result>

# 2. <the new behaviour, still non-destructive if possible>
<command>
# expect <exact result>
```

Then in the browser, on `$ORIGIN`:

1. <The user-visible outcome the change was for.>
2. <The refusal path — what must be rejected, and how it reports itself.>
3. <The recovery path — retry, resend, reload.>

<Which of the checks write or send, and the order that avoids it on a live environment.>

## If the deploy fails

| Situation | Action |
| --- | --- |
| <Failed deploy> | <Re-run the previous green run / re-run after fixing> |
| <A specific step failing> | <What its log tells you and the fix> |
| <Everything must go back> | <Redeploy the previous versions> |

<What needs no rollback, and why — if true.>
````
