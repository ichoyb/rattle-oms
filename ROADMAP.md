# Roadmap

Release v0.1.0 focuses on the SPLIT quantity planner. Further verification,
performance diagnostics and additional modules are tracked as separate follow-ups.

## Performance follow-up

- Replicate on independent Intel and AMD hosts. Probe hardware event support
  before planning counter-based diagnostics. Keep timing runs separate from
  instrumentation.
- Sweep the number of slices, including four and five, and vary the ordering
  of otherwise identical requests. Both native Rust functions have four-way
  unrolling. The unchecked function has an extra path choice at four non-final
  slices. The denied profile skips emission. These observations leave the
  causes of the rankings open.
- Preserve cold setup, architecture, sibling activity, toolchain identity
  and complete artifact records per run.

## Proof and tooling

- Evaluate the official source bootstrap and independent backend checks
  separately from the pinned third-party compiler.
- Extend upstream comparisons only with an explicit fixed-point mapping
  and refusal domain. Preserve the uncapped difference as a regression case.
- Consider a separate sliding-window throttler experiment with a stateful
  reference model and ring-buffer invariants. TWAP and risk remain independent.
