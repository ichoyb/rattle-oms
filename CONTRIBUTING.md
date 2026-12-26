# Contributing

Start with the [SPLIT contract](spec/SPECIFICATION.md#22-splitplan-exact-quantity-capped-slicing)
and [verification matrix](spec/VERIFICATION_MATRIX.md). Keep policy changes
separate from proof, harness or benchmark changes.

1. Reproduce a bug with a minimal synthetic request. Include the total, step,
   quantity limits, precision, time-in-force and expected ordered slices or refusal.
2. Add a [vector](tests/vectors/split.tsv) or a focused test. Preserve denial
   priority, short-buffer behavior and the untouched suffix. The Rust core stays
   free of external dependencies. Do not copy upstream implementation code.
3. Run `make ci` from the repository root. For arithmetic changes also run
   `make arithmetic`. For a kernel or contract change run `make verify` after
   [setup](spec/SPLIT_REPRODUCTION.md), and include checker diagnostics and
   verdict hashes where applicable.
4. State the platform, exact commands, observed failures and any unrun checks.
   Keep account identifiers, local home directories, trading data and secrets
   out of submissions. Do not upload dependency trees or raw machine logs.

A changed expected output requires a reviewed contract explanation. Preserve
old benchmark records and their checksums. Add a separately identified run
when code, workload, ordering or timing boundaries change. Emulation is for
correctness and rehearsal only. Hosted CI covers the small checks. It does
not certify a Rattle theorem or time a benchmark.
