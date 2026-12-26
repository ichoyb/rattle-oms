# SPLIT quantity conservation

[Local evidence](evidence/split-ready.txt) covers the independent Rust
implementation, the Rattle runtime, an AnTT model and a separate comparison
against one NautilusTrader revision. [Reproduction](SPLIT_REPRODUCTION.md)
lists the dependencies and scope of each check.

## One extra lot

A Limit/GTC order for 10 lots, increment 1, minimum 3 and cap 4 needs
`ceil(10/4) = 3` slices. Reserve 6 for the last two, emit 4, then reserve 3
from the remaining 6 and emit 3. The final 3 completes the order.

Both rows below are evaluated **against the 10-lot parent**. The control comes
from running the same Rust planner for 11 lots with the same instrument.

| Source order | Written prefix | Count = 3 | Within 3–4, aligned | Tail unchanged | Sum | Sum = 10 |
|---|---|---|---|---|---:|---|
| 10 | `[4,3,3]` | yes | yes | yes | 10 | yes |
| 11 (control) | `[4,4,3]` | yes | yes | yes | 11 | **no** |

### Reproduce locally

Run from the repository root with a Rust toolchain and the locked workspace
dependencies cached. The two runs use separate build directories.

```sh
cargo test --offline --locked -p oms-core --lib --target-dir target/split-safe split::tests:: -- --nocapture --test-threads=1
cargo test --offline --locked -p oms-core --lib --features unsafe-unchecked --target-dir target/split-unchecked split::tests:: -- --nocapture --test-threads=1
```

In [the Rust tests](../rust/oms-core/src/split.rs), `count_alone_misses_one_extra_lot`
sums only `out[..written]` in `u128` and compares the suffix with distinct sentinels.
The test must observe `conserved=false` for the control to pass.
`three_slice_output_matches_exhaustive_greedy_choice` enumerates all eight
ordered triples in `{3,4}³` for each total from 9 through 12. For 10, the
other conserving triples are `[3,3,4]` and `[3,4,3]`. Step 6 picks the
lexicographically largest feasible triple by maximizing each slice while
reserving the remaining minima. This check distinguishes conservation from order.

## Why the original contract was insufficient

At `315a0ab`, `split_bounds_ok` described plan feasibility, with
`3 × 3 ≤ 10` and `2 × 4 < 10 ≤ 3 × 4` in this example. Its arguments
contained no output. The Rattle emitter required capacity and its only
explicit postcondition was `result ≡ self.now.children + 1`. Both prefixes
in the table return 3. This logical counterexample does not imply that a
verifier accepted a faulty executable.

The [current emitter](../rattle/src/split.rt) additionally asks for
unchanged length and suffix, a prefix sum equal to the parent quantity,
legal sizes, and the greedy rule. Its [loop invariant](../rattle/split_kernel/proofs/Invariants.antt)
is checked by the [library proof](../rattle/split_kernel/proofs/Lib.antt).
The fallible wrapper checks capacity before calling the function
with the precondition. On a short buffer the runtime probes expect a denial
and no writes. The checked `short` clause requires exactly
`OutputBufferTooSmall` and equality of the whole before/after buffer.
The `filled` clause transfers all successful emitter guarantees to the wrapper.

## Checked arithmetic

The [AnTT predicates](../rattle/specs/Split.antt) are shared with a
[standalone proof](../rattle/arithmetic/Lib.antt). The theorem `plan_output`
assumes `split_bounds_ok total inc low high count`. For the list produced
by the recursive mathematical function `emit` it proves

- list length equals `count` and sum equals `total`
- every element lies in `[low, high]` and is a multiple of `inc`
- the list satisfies the step 6 greedy recurrence

The induction step preserves feasibility of the remaining order.
`front_aligned` uses divisibility under products and subtraction.
`balance` proves conservation across a prefix and the remaining quantity.
At one remaining slice, feasibility makes the greedy choice equal to the
entire remainder. The standalone proof also checks a three-slice model on
9–12 lots. A temporary false claim about `[4,4,3]` must fail with the
computed equality `11 ≡ 10`. A syntax or dependency error fails the run.

This establishes properties of functions on mathematical naturals and lists.
It assumes a feasible plan and does not translate Rust or Rattle, establish
the rejection policy, prove absence of machine overflow or verify mutation
of a caller's buffer.

## How the loop proof works

Use mathematical integers. Let `N` be the planned count, `i` the next index,
`k = N − i` the number still to write (including the final slice), `R` the
remaining quantity and `m, M` the aligned bounds. At loop entry maintain

```text
sum(out[..i]) + R = total_qty
k = rem_after + 1 ≥ 1
k·m ≤ R ≤ k·M
R is aligned, all written slices are aligned and in [m, M]
out[i..] equals the original suffix
```

The plan establishes these facts at `i = 0`. When `k > 1`, let
`s = min(M, R − (k−1)·m)`. The reserve is at most `R − m`, so it fits in
`u64` and `m ≤ s ≤ M`. Both candidates are aligned. The new remainder is
`max(R − M, (k−1)·m)`, between `(k−1)·m` and `(k−1)·M`. Writing only index
`i` and subtracting the same `s` preserves the sum and the next suffix.
Each step decreases `k`. At `k = 1`, writing `R` completes the prefix and
leaves the tail untouched. The upper bound `k·M` is a mathematical bound
and need not fit in `u64`.

The proof of `SplitPlan::new` establishes `split_bounds_ok` for every
returned plan. In particular, the count is between 1 and 4,096, the upper
limit is aligned, and the total can fund every reserved minimum. The
[decision contract](../rattle/split_kernel/specs/Lib.antt) also fixes the
return value for each typed request. Its ordered guards cover all nine
planning denials. The success case fixes the total, increment, rounded
bounds and child count. The proof is relative to that local policy.
Independent tests check how well the policy matches the intended behavior.

The [AnTT proof](../rattle/split_kernel/proofs/Lib.antt) answers goals
generated for the [Rattle implementation](../rattle/src/split.rt).
`write_prefix` and `write_suffix` describe an indexed update. `advance`
combines these facts with divisibility, conservation and the greedy rule.
`finish` applies the same argument with zero future slices and uses
the actual final buffer equality. The proof requires an output buffer at
least as long as the plan. The library build checks theorem and typing
artifacts. It does not produce a standalone executable verdict.

## Three-slice executable and negative control

The isolated [split3](../rattle/split3/src/main.rt) experiment unrolls
the reserve steps for increment 1, bounds 3–4 and totals 9–12.
Its `emit_three` postcondition proves the three fields sum to the input.
The unconfined entry point printed `4 3 3` for 10. That particular order
is an observation here. Greedy order is part of the separate generic
emitter contract.

The [negative check](../scripts/verify_rattle_proof.sh) copies this target
into a temporary package. For total 10 it changes the second returned
quantity to 4, leaving the last subtraction unchanged. The checker
reported a failed sum with total 10 and fields 4, 4, 3. An independent
`--unproved` build of the same mutated source printed `4 4 3`.
Unlike the Rust example using an 11-lot control order, this mutation
keeps the original 10-lot input.

See the [recorded theorem failure and positive builds](evidence/history/split-proof-16.txt)
and [reproduction steps](SPLIT_REPRODUCTION.md#rattle-proof-builds).
The [current gate](evidence/split-ready.txt) also changes FOK rejection
to a count-limit error and writes 42 into the first available slot before
rejecting a short buffer. The theorem checker must report both the decision
goal and the short-buffer frame goal. The [SPLIT replay executable](../rattle/split_replay/src/main.rt)
links the original checked library. No proof establishes correspondence
to Rust or NautilusTrader.

## Prefix optimality

The independent [AnTT proof](../rattle/arithmetic/Lib.antt) uses natural numbers.
For a feasible plan with total Q, bounds L and U, count N and any k from 0
through N, `prefix_optimal` proves that the sum of the first k greedy slices
is `min(U * k, Q - L * (N - k))`. For any legal competitor, `prefix_constraints`
bounds this sum by both its own capacity and the quantity left after reserving
the remaining minima. The theorem `maximal_prefix` proves the greedy prefix
dominates each competitor with the same length and total. For 10 lots and
bounds 3–4 the successive prefix sums are 0, 4, 7 and 10. The legal alternative
3, 3, 4 reaches only 3 and 6 at the first two positions.

The proof uses the shared mathematical `greedy` and `legal` predicates.
It applies to every output satisfying the stated premises. The standalone
checker neither compiles Rust nor proves equivalence to an upstream system.
Run `./scripts/verify_antt.sh` after preparing the checker.

## Minimum count and feasibility

The [standalone model](../rattle/arithmetic/Lib.antt) takes a positive total
Q and increment I with I ≤ L ≤ U. Q, L and U are already multiples of I.
For N = floor((Q − 1) / U) + 1 the quantity constraints have a solution
exactly when L × N ≤ Q.

- `minimum_count` bounds every legal competitor from below. Its total is at
  most U times its length. Even (N − 1) × U falls short.
- `quantity_rejection` derives a contradiction from any legal competitor
  with total Q when L × N > Q. Extra slices only increase the required floor.
- `feasible_output` constructs a conserving, aligned greedy list of length N
  from the quantity test. `feasibility_complete` derives the same guarantee
  directly from any legal competitor, including longer allocations.

The existing prefix theorem then compares competitors of that minimum length.
For L = 3 and U = 4, a total of 5 would need two slices costing at least
6 lots. A total of 10 fits three. A total of 12 fits three exactly.
The [checker transcript](evidence/rc1/antt.txt) includes deliberately false
statements for the exact cap, tight floor, shortfall and the 11-lot mistake.

These are natural-number theorems. They neither discharge machine overflow
obligations nor override FOK, precision, configuration or the 4,096-slice
policy limit. The separately verified Rattle implementation is unchanged.
