# Security Policy

## Scope

`rattle-oms` is an offline research implementation and benchmark harness for
deterministic order slicing (`SPLIT`) and separate pre-trade risk baselines.
It does not connect to exchanges, brokers, market feeds, or live accounts.

Security-relevant issues in scope include:

- Logic bugs or specification violations in the SPLIT planner, replay decoders,
  or risk/throttler/TWAP Rust baselines.
- Soundness gaps, missing preconditions, or weakened checks in the Rattle
  contracts, AnTT proofs, or verification/audit scripts.
- Supply-chain or dependency-pinning defects in the preparation scripts.

## Reporting a Vulnerability

Please report security-relevant issues privately using GitHub Private
Vulnerability Reporting:

- https://github.com/ichoyb/rattle-oms/security/advisories/new

Please include:

- The affected commit hash or release tag.
- Minimal synthetic reproduction inputs and exact commands.
- Observed versus expected behavior (or checker diagnostics).

Do not include credentials, private keys, account identifiers, or private
trading data in any report.
