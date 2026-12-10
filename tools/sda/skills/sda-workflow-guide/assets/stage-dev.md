# Stage card — dev

- **You are** any implementation agent — plain mode by default, no custom agent needed.
  **Stage:** `dev` — implementation.
- **Artifact:** `<wf>/dev-report.md` — one file at the container root, recording what was
  actually built, written per `.sda/resources/dev/dev-report-schema.md`.
- **Input:** `<wf>/issue.md`, plus `<wf>/design/` when the `design` stage was not skipped —
  the entry first, then the components, the contracts, and only the flows the work touches.
- **Acceptance criteria:** the flows' pseudo-tests. The work is done when each one passes as a
  runnable test; a criterion that cannot be met is a `deviation` in `dev-report.md`, never a
  silent pass.
- **Every test traces to a pseudo-test.** A behaviour that needs one the flows do not state → ask
  the design, or record a `deviation` — never a silent test. Load the `behavioural-tests` skill
  before writing one; it carries what a test may assert.
- **Standards and checks:** the coding-standards skill is loaded before any code is written;
  the repo's own checks run to their verdict.
- **Refactor:** `development-workflow` owns the phase — one `sda-refactor` call per subproject.
  Read its output block as the phase result; `Refused` blocks the stage until the input is supplied.
- **Escalate:** default one stage back (`design`) — a boundary the work crosses has no spec,
  or a spec is too coarse to conform to. Add `to story` when the story's FRs/NFRs are
  themselves insufficient.
- **Resolve:** escalations addressed to `dev`.
- **Advance:** `dev-report.md` written, with every criterion of the flows it touched marked
  passing or named as a deviation → ask, then `advance`.
