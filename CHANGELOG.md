# Changelog

## v0.1.1

- Format seven non-SPLIT Rust workspace files (`rust/oms-cli/src/{generate,protocol}.rs`,
  `rust/oms-core/src/risk/{admission,ledger,mod,order}.rs`, `rust/oms-core/src/twap.rs`)
  and enforce `cargo fmt --all -- --check` in local tests, doctor checks and GitHub Actions CI.
- Add open-source community and citation metadata: [Security Policy](SECURITY.md)
  (backed by GitHub Private Vulnerability Reporting), [Code of Conduct](CODE_OF_CONDUCT.md),
  [Citation metadata](CITATION.cff), Issue/PR templates, and README CI/License badges.
- Preserve the `v0.1.0` tag (`e2ba87b`), the frozen native source checkpoint (`32bb634`),
  all archived native evidence files and `SHA256SUMS`, and the measured SPLIT Rust and
  Rattle sources unchanged.

This release tag identifies the v0.1.1 repository snapshot and ships its own deterministic
source archive (`rattle-oms-v0.1.1.tar.gz`) and `SHA256SUMS` as GitHub Release assets.
No business logic, Rattle contracts, AnTT proofs, or crate versions changed, and no new
native benchmark timings were collected.

## v0.1.0

- Preserve the two native SPLIT measurements from the original frozen source.
  Add a standard-library audit for raw samples, report tables and checksums.
- Prove minimum count, constructive feasibility and rejection on an insufficient
  quantity in the independent AnTT model. Add four expected checker failures.
- Add Make targets, isolated upstream toolchain preparation, selectable Docker
  cache volumes and CI for both Rust configurations, replay and evidence.
- Document the [trust boundary](DEPENDENCIES.md) and [evidence history](spec/evidence/README.md).

This release tag identifies the v0.1.0 SPLIT repository snapshot. The Rust workspace
retains its original 0.1.0 package metadata and lockfile. There is no crate
publication. The archived native timings come from the frozen source checkpoint
recorded in the evidence index; no new native timings were taken after that freeze.
