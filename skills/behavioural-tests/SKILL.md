---
name: behavioural-tests
description: "What makes a test behavioural — it asserts an observable outcome and treats every participant as a black box. Use when: drafting a pseudo-test while a design is shaped, writing a runnable test while it is implemented, or reviewing tests for implementation coupling."
---

# Behavioural Tests

Two forms, one rule set: a **pseudo-test** recorded while a design is shaped, and a **runnable
test** written while it is implemented. Only the noise differs — imports, fixtures, mock
construction. Every rule below is a prohibition, and it holds in both forms.

## Scope

| Owns | Never owns |
|---|---|
| what a test may assert | how a collaborator is mocked, patched, or constructed |
| what a test may name | fixtures, builders, setup and teardown |
| how many outcomes one test carries | determinism, flakiness, isolation |
| where an expected value comes from | AAA structure, suite naming, coverage |

Example: a test that patches `CoinLedger` and asserts `result.awardedCoins` — the patch is not this
skill's; the assertion is.

## Participants are black boxes

A **participant** is any symbol the test names: the component under test, a collaborator it calls,
or a harness helper.

- **Never assert anything inside the component under test** — no private field, no internal call,
  no intermediate value, no SQL text, no call count unless that call is the behaviour.
- **Never assert a collaborator's internals.** Knowing which collaborator to arrange is harness,
  not assertion.
- **Never assert a value the caller cannot see.** The one exception is the component's own outward
  call — the call it makes across its boundary, which is its output to the world.
- **Never use a name no participant carries.** A structural gap — raise it, never invent it.
- **Never state two outcomes in one test.** Two outcomes are two tests.

| ✅ Observable | 🚫 Internal |
|---|---|
| the response carries the new balance | the repository write ran before the audit hook |
| the charge is attempted once — asserted where the component crosses its boundary | a call between the component's own methods |

Example — `ChallengeService` calls `CoinLedger`:

    expect(result.awardedCoins).toBe(0)                // ✅ the caller's outcome
    expect(coinLedger.charge).toHaveBeenCalledOnce()   // ✅ an outward call
    expect(service.dirty).toBe(true)                   // 🚫 private state

## Preconditions are reachable

- **Never a state the trigger cannot produce.** The flow's trigger is the test's only valid entry;
  a state it cannot reach makes the test fiction.
- **Never a precondition the design did not state** — arranging one invents a contract the
  implementation must then honour. Ask instead.

## Expected values come from the design

- **Never a negation where a value is expected** — `not.toBe("")`, `not.toBe(null)` pass on any
  wrong value. Assert the expected value.
- **Never interface copy** — a sentence shown to a user. A wording change then fails an unrelated
  test; assert the key or the state.
- **Never a choice nobody made** — a frozen clock, an ordering tie, a tie-break or default nobody
  decided. That is a design decision: put it to the design, then assert it.
- **Never an absence marker the design did not name** — "absent" leaves the marker open: `null`,
  `undefined`, a missing key, and an empty value are four different claims. Assert the one the
  design chose; none chosen → ask, and record it in the seam's guarantee before asserting.
- **Never a literal where the source of truth already holds the value** — derive it; two copies
  drift.
- **Never a restatement of a written requirement** — cite it; a copy is what drifts.

## Where the rules land

Pointers only — each file owns its own form.

| Stage | Form | Recording method / form rules |
|---|---|---|
| design | pseudo-test | `test-driven-design` skill |
| implementation | runnable test | the repo's testing standards |
