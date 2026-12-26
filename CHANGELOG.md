# Changelog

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
