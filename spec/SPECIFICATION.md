# rattle-oms Specification (v1)

Local clean-room specification drawing on `nautechsystems/nautilus_trader` native Rust modules:
- `crates/risk/src/engine/mod.rs` (`RiskEngine`)
- `crates/common/src/throttler.rs` (`Throttler`, Drop mode)
- `crates/trading/src/algorithm/twap.rs` (`TwapAlgorithm`)
- `crates/trading/src/algorithm/split.rs` (`SplitAlgorithm`)

All core kernel arithmetic is pure integer / fixed-point (`u64`, `i64`, `u128`). Floating-point types are prohibited in `oms-core` and `rattle/`.

---

## 1. Numeric Representation

| Concept | Type | Constraint |
|---|---|---|
| Raw quantity | `u64` | Scaled by `10^size_precision`; positive multiple of `size_increment > 0` |
| Raw price | `i64` | Scaled by `10^price_precision`; `> 0` unless `allow_negative_price == true` |
| Raw notional | `u128` | `price.unsigned_abs() as u128 * qty as u128` (exact, cannot overflow `u128`) |
| Timestamp | `u64` | Monotonic non-decreasing nanoseconds |
| Order / Schedule ID | `u32` | Monotonic index `0..max_capacity < u32::MAX` |

---

## 2. Core Kernel Contracts & Invariants

### 2.1 `FixedThrottler` (Sliding-Window Rate Limiter, Drop Mode)
- **Config**: `limit >= 1`, `interval_ns >= 1`. Fixed pre-allocated ring buffer of length `limit` (zero heap allocation after init; no `UnsafeCell`).
- **Window rule**: If `now_ns < interval_ns`, all stored timestamps fall inside the window; otherwise `ts` is inside iff `ts > now_ns - interval_ns` (half-open `(now_ns - interval_ns, now_ns]`).
- **Admission**: Admits iff `now_ns >= last_ts` (when non-empty) and `count_in_window(now_ns) < limit`.
- **Invariant**: Active timestamps starting at `head` are monotonic non-decreasing; any window contains at most `limit` admitted events.

### 2.2 `SplitPlan` (Exact Quantity-Capped Slicing)

Step 2 freezes a local fallback. In the [pinned NautilusTrader experiment](SPLIT_REPRODUCTION.md#upstream-comparison)
a missing venue maximum and missing child cap together led to a denial. Changing the
local behavior would require a spec and vector revision.

- **Rules**:
  1. `order_type ∈ {Market, Limit}`, `qty_precision <= size_precision`, `total_qty > 0`, `total_qty % inc == 0`, `total_qty >= min_qty` (if set).
  2. `effective_cap = min(inst.max_qty, max_child_qty)` (or `total_qty` if both unset); `max_units = effective_cap / inc >= 1`.
  3. `units = total_qty / inc`, `count = ceil(units / max_units)` (uniquely pinned by `(count - 1) * max_raw < total_qty <= count * max_raw`).
  4. Reject `FokCannotSplit` if `count > 1 && tif == Fok`; reject `ExceedsMaxSlices` if `count > 4_096`.
  5. `min_units = max(1, ceil(max(min_qty, display_qty, inc) / inc))`; reject `CannotSatisfyMinQty` if `min_units > units / count`.
  6. Emit `count - 1` children via `reserved = min_raw * remaining_slices; child = min(max_raw, rem - reserved)`, then final slice `rem`.
- **Guarantees**: `1 <= count <= 4_096`; every slice `s_i` satisfies `min_raw <= s_i <= max_raw` and `s_i % inc == 0`; `Σ s_i == total_qty`; untouched `out[written..]` frame.

#### SPLIT decision contract

The quantity-only request uses `u64` raw fields, `u8` precisions and a FOK
flag. Market and Limit both use this rule. GTC and IOC use the non-FOK path.
Absent minimum and display quantities have floor zero. The typed API
distinguishes `Some(0)` from a missing cap. The wire field `param1 = 0`
encodes absence. The Rust fixture supplies valid non-quantity configuration,
which is outside the Rattle request.

Apply the first matching row. Define `upper` as the effective cap rounded
down to a multiple of `inc`, `N = (total_qty - 1) / upper + 1`, and `lower`
as the smallest positive multiple of `inc` at least as large as both floors.
These expressions are mathematical. Check each divisor before machine division.

| Priority | Condition | Denial |
|---|---|---|
| 1 | Zero increment or instrument minimum above its supplied maximum | `InvalidConfig` |
| 2 | Quantity precision above size precision | `InvalidQuantityPrecision` |
| 3 | Zero total | `QuantityNotPositive` |
| 4 | Total misaligned to increment | `QuantityNotMultipleOfIncrement` |
| 5 | Total below instrument minimum | `QuantityBelowMinimum` |
| 6 | `upper = 0`, including an explicit zero cap | `InvalidScheduleParams` |
| 7 | FOK with `N > 1` | `FokCannotSplit` |
| 8 | `N > 4096` | `ExceedsMaxSlices` |
| 9 | `N × lower > total_qty` | `CannotSatisfyMinQty` |

Otherwise the plan stores the original total and increment, `min_raw = lower`,
`max_raw = upper` and `children = N - 1`. The fallible emitter returns
`OutputBufferTooSmall` on length below `N` and leaves the entire buffer
unchanged. Otherwise it returns `N`, preserves length and satisfies step 6
and all prefix and suffix guarantees above. The infallible Rattle emitter
requires sufficient capacity.

### 2.3 `TwapEngine` (O(1) Time-Sliced Schedule & Lifecycle)
- **Rules**:
  1. `order_type == Market`, `horizon_ns >= interval_ns >= 1`, `qty_precision <= size_precision`, `total_qty > 0`, `total_qty % inc == 0`.
  2. `num_intervals = horizon_ns / interval_ns`, `q = ((total_qty / inc) / num_intervals) * inc`.
  3. **Whole-order fallback**: if `q == 0` or `q < min_qty`, validate `total_qty ∈ [min_qty, max_qty]` and schedule 1 immediate slice (`total_qty`).
  4. Otherwise `rem = total_qty - q * num_intervals`:
     - `rem == 0` → `num_intervals` slices of `q`.
     - `0 < rem < min_qty` → `num_intervals - 1` slices of `q` + final slice `q + rem`.
     - `rem >= min_qty` → `num_intervals` slices of `q` + extra final slice `rem`.
  5. Reject if `total_slices > 4_096`, `now_ns + (total_slices - 1) * interval_ns > u64::MAX`, or any slice exceeds `max_qty`.
- **Guarantees**: Exact closed-form sum `== total_qty`; `dispatched_qty + remaining_qty == total_qty`; terminal (`Completed | Canceled`) schedules always return `NoOp` on ticks; anchored trigger progression `next_trigger_ns += interval_ns` never overflows.

### 2.4 `RiskEngine` (Unified Single-Commit Pre-Trade Gate & Ledger)
- **States**: `TradingState::{Active, Reducing, Halted}`.
- **Commands**: `SetTradingState`, `SubmitOrder`, `ModifyOrder`, `OnModifyAccepted`, `OnModifyRejected`, `OnFill`, `OnCancelOrReject`.
- **Unified Rejection Priority (`SubmitOrder` and `ModifyOrder`)**:
  1. `TradingHalted`
  2. Slot validity (`ModifyOrder` only): `OrderNotFound` → `OrderAlreadyTerminal` → `AmendAlreadyPending`
  3. Structural price & qty: `InvalidPricePrecision` → `PriceNotPositive` → `InvalidQuantityPrecision` → `QuantityNotPositive` → `QuantityNotMultipleOfIncrement` → `QuantityExceedsMaximum` → `QuantityBelowMinimum` (including `new_qty <= cum_filled_qty`)
  4. Candidate ledger build (checked arithmetic) & reducing/headroom guard: `TradingReducingOnly` → `ReduceOnlyWouldIncreasePosition`
  5. Total-order notional bounds (`|price| * total_qty`): `NotionalExceedsMaxPerOrder` → `NotionalExceedsInstrumentMax` → `NotionalBelowMinimum` (exempt when `reduce_only`)
  6. Worst-case directional position cap: `ExceedsMaxPosition`
  7. Free balance reservation cap: `InsufficientFreeBalance`
  8. Slot capacity & rate limit: `ReservationTableFull` → `RateLimitExceeded`
- **Dual-Version Accounting & Invariants**:
  - FIX / NautilusTrader total-qty semantics (`rem = total_qty - cum_filled_qty`), FIX C.1.c (pending amend-up survives full fill of original qty until ack/reject), FIX C.3.c (`confirmed_total_qty = max(target_total_qty, cum_filled_qty)` on amend-down ack).
  - Every command updates `RiskLedger` solely through `preview_transition(old_exposure, new_exposure, pos_delta)` + single infallible commit.
  - Only permanently `reduce_only` orders are exempt from notional reserve; active `reduce_only` headroom is protected against concurrent same-side orders.
  - Fail-Before-Mutate: any `Err` leaves `RiskEngine` bit-for-bit identical.

---

## 3. Cross-Language Binary Protocol, Frozen Configs & Canonical Digests

### 3.1 `ROMS0001` Wire Format (Shared by Rust `oms-cli` and Rattle)
- **Header (32 bytes, little-endian)**:
  - `[0..8]`: Magic `b"ROMS0001"`
  - `[8]`: `StreamKind` (`1 = Risk`, `2 = Slicing`, `3 = Stress`)
  - `[9..12]`: Reserved zeros (non-zero MUST be rejected)
  - `[12..20]`: `seed: u64`
  - `[20..28]`: `record_count: u64`
  - `[28..32]`: `flags: u32`
- **Records (fixed 64 bytes each, little-endian)**:
  - `[0] tag`, `[1] side`, `[2] order_type`, `[3] tif`, `[4] flags`, `[5] precision`, `[6..8]` reserved zeros (non-zero MUST be rejected), `[8..12] id: u32`, `[12..16] aux_u32: u32`, `[16..24] ts_ns: u64`, `[24..32] qty: u64`, `[32..40] price: i64`, `[40..48] param1: u64`, `[48..56] param2: u64`, `[56..64] param3: u64`.
  - Records MUST have monotonic non-decreasing `ts_ns`; streams with decreasing timestamps MUST be rejected at load time.
- **Tag Semantics**:
  - `1 RISK_SET_STATE`: `flags = TradingState`
  - `2 RISK_SUBMIT`: `side`, `order_type`, `tif`, `flags & 1 = reduce_only` (upper bits must be 0), `precision = price_precision`, `aux_u32 = qty_precision (u8)`, `price`, `qty`, `ts_ns`
  - `3 RISK_MODIFY`: `side/order_type/tif` valid enums, `id = order_id`, `precision = new_price_precision`, `aux_u32 = new_qty_precision (u8)`, `price = new_price`, `qty = new_qty`, `ts_ns`
  - `4 RISK_FILL`: `id = order_id`, `qty = fill_qty`
  - `5 RISK_CANCEL`: `id = order_id`
  - `6 RISK_MODIFY_ACK`: `id = order_id`
  - `7 RISK_MODIFY_REJECT`: `id = order_id`
  - `10 TWAP_SUBMIT`: `side`, `order_type`, `tif`, `precision = qty_precision`, `qty = total_qty`, `param1 = horizon_ns`, `param2 = interval_ns`, `ts_ns`
  - `11 TWAP_TICK`: `id = schedule_id`, `ts_ns`
  - `12 TWAP_CANCEL`: `id = schedule_id`
  - `13 SPLIT_PLAN_EMIT`: `side`, `order_type`, `tif`, `precision = qty_precision`, `qty = total_qty`, `param1 = max_child_qty (0=None)`, `param2 = display_qty (0=None)`

### 3.2 Frozen Experiment Configurations
- **Instrument** (all streams): `price_precision=2`, `size_precision=0`, `size_increment=1`, `allow_negative_price=false`, `min_qty=Some(1)`, `max_qty=Some(1_000)`, `min_notional=Some(100)`, `max_notional=Some(500_000)`.
- **`Risk`**: `max_notional_per_order=250_000`, `max_position=50_000`, `balance=50_000_000`, `submit_rate=(128, 1_000_000ns)`, `modify_rate=(128, 1_000_000ns)`, `max_orders=clamp(record_count, 16_384, 2_000_000)`.
- **`Stress`**: `max_notional_per_order=100_000`, `max_position=2_000`, `balance=1_000_000`, `submit_rate=(16, 100_000ns)`, `modify_rate=(8, 100_000ns)`, `max_orders=clamp(record_count, 16_384, 2_000_000)`.
- **`Slicing`**: `max_schedules=clamp(record_count, 4_096, 500_000)`.

### 3.3 Canonical Digests & Benchmark Accumulator
- **SHA-256 Digests (FIPS 180-4, little-endian integers)**:
  - `decision_digest`: per record encodes `(idx: u64, tag: u8, output_kind: u8, code: u64, a: u64, b: u64, c: u64)`.
  - `output_digest`: for `TWAP` dispatch (`output_kind=1`) encodes `(idx, 1u8, schedule_id, (slice_index<<1)|is_final, qty)`; for `SPLIT` (`output_kind=2`) encodes `(idx, 2u8, slice_count, slice_0..slice_{n-1})`.
  - `final_state_digest`: encodes canonical `RiskEngine` state (ledger fields, `next_order_id`, submit/modify throttlers in chronological order, and each allocated order `0..next_order_id` including `status`, `side`, `reduce_only`, `confirmed_price`, `confirmed_total_qty`, `cum_filled_qty`, `pending_amend`, `exposure.qty`, `exposure.notional`), followed by canonical `TwapEngine` state (`next_slot`, `active_count`, and each allocated schedule `0..next_slot` including full `TwapPlan` and `next_trigger_ns`).
- **Benchmark Anti-DCE Accumulator**: `mix_word(acc, w) = acc.wrapping_add(w).wrapping_mul(0x9E37_79B9_7F4A_7C15u64).rotate_left(27)`, consuming per-step `(idx, (tag<<8)|output_kind, code, a, b, c)` + split slices, then folding canonical `RiskEngine` and `TwapEngine` final state post-timing.

### 3.4 SPLIT-only replay profile

`oms-cli verify-split` and `split_replay` accept nonempty Slicing streams
containing only tag 13. They check the envelope and all records before
writing results. Tags outside this profile and invalid side, order type or
time-in-force values reject the whole input. The wider Rust `verify` command
retains its existing multi-module semantics.

For correctness, the Rattle driver reads standard input and writes little-endian
`u64` words. Per record, success writes `(1, count, total, slices...)` and
denial writes `(0, reason_tag, 0)`. The last word is the step accumulator.
For §3.3 digests the host inserts the zero-based index, tag 13, output kind
(2 on success or 0 on denial) and `c = 0`. A numeric argument requests one
warmup and that many repetitions, with one line per run giving its index,
step accumulator and elapsed nanoseconds. Parsing and trace output are
outside the timed path. The step accumulator stops before the Rust
risk and TWAP state fold. Only the two Rust variants compare that final fold.
