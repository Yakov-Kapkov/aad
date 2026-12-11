# Stage card — dev

- **You are** any implementation agent — plain mode by default, no custom agent needed.
  **Stage:** `dev` — implementation.
- **Artifacts:** `<wf>/dev-report.md` and `<wf>/release-notes.md`, both at the container root.
  `dev-report.md` records what was actually built, written per
  `.sda/resources/dev/dev-report-schema.md`; `release-notes.md` is the deployment runbook.
- **Input:** `<wf>/issue.md`, plus `<wf>/design/` when the `design` stage was not skipped —
  the entry first, then the components, the contracts, and only the flows the work touches.
- **Escalate:** default one stage back (`design`) — a boundary the work crosses has no spec,
  or a spec is too coarse to conform to. Add `to story` when the story's FRs/NFRs are
  themselves insufficient.
- **Resolve:** escalations addressed to `dev`.
- **Advance:** both artifacts written, with every criterion of the flows it touched marked
  passing or named as a deviation → ask, then `advance`.
