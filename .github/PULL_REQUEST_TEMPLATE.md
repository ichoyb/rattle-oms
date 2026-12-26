## Summary

Describe what changed and why. Keep contract changes, proof changes, and benchmark harness changes cleanly separated.

## Verification

- [ ] `make ci` passes locally (includes `cargo fmt --all -- --check`, Clippy, Rust tests, Python tests, replay, and `make audit`).
- [ ] `make arithmetic` passes (if AnTT files changed).
- [ ] `make verify` passes (if Rattle kernel, contracts, proofs, or build rules changed).
- [ ] Historical benchmark evidence and `SHA256SUMS` remain unmodified unless explicitly adding a separately identified run.
- [ ] No private keys, account IDs, local home paths, raw machine logs, or dependency caches are included.
