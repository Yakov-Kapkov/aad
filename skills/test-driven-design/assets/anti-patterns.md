# Anti-patterns

Anti-patterns and their fixes, by stage of the record.

## Flows

| Anti-pattern | Fix |
|---|---|
| One flow per screen or page | name flows by trigger and outcome |
| One flow per CRUD verb | name what the actor or the system achieves |
| One god-flow | split at the chained boundaries |
| A flow naming no component | name the component each step requires |
| Flows recorded from the finished code | record them during design, before implementation |

## The list

| Anti-pattern | Problem | Fix |
|---|---|---|
| An item that already carries its design | the list stops being a reminder, and the design is done before its turn | keep it to one line; develop it in stage 3 |
| An item that asserts a component's internals | it drives implementation detail instead of the component's behaviour | put it to the user — it may belong in the unit's tests |
| The list treated as a checklist to finish | items get developed because they are listed, not because they matter | ask; an item that does not matter comes off the list |
| Developing every item before re-reading the list | the items the work itself reveals are missed | return to the list whenever an item changes shape |
| A level added for completeness | a level with no pseudo-test is shape without meaning | ask whether the level is part of this change |
| A participant no pseudo-test names | structure the implementation would still have to build | ask the user whether it stays |

## A pseudo-test

| Anti-pattern | Problem | Fix |
|---|---|---|
| Given/When/Then inside the pseudo-test | the user-facing acceptance form, not the design form — and the copy drifts | state the act and the assertion; user-facing acceptance is stated once, in the requirement |
| A language-tagged code fence | looks executable; someone runs it as a test | leave the fence untagged — the content is language-shaped, not runnable |
| A pseudo-test that fits only after renaming or splitting a participant | the skill is designing, not recording | put the fit to the user; keep their vocabulary |
| A second implementation of an existing concern | duplication that outlives every refactor | raise the existing participant; the user chooses reuse, extend, or abandon |

What a pseudo-test may assert, name, and expect, with its anti-patterns —
[behavioural-tests](../../behavioural-tests/SKILL.md).
