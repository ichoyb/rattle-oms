# Changelog

## v0.1.0-rc.1 · local review candidate

- Preserve the two native SPLIT measurements from the original frozen source.
  Add a standard-library audit for raw samples, report tables and checksums.
- Prove minimum count, constructive feasibility and rejection on an insufficient
  quantity in the independent AnTT model. Add four expected checker failures.
- Add Make targets, isolated upstream toolchain preparation, selectable Docker
  cache volumes and CI for both Rust configurations, replay and evidence.
- Document the [trust boundary](DEPENDENCIES.md) and [evidence history](spec/evidence/README.md).

The candidate version identifies this repository snapshot. The Rust workspace
retains its original 0.1.0 package metadata and lockfile. There is no crate
publication. No native timings were taken for this candidate.
