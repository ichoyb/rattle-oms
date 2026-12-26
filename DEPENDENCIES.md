# Dependencies and trust boundaries

The [workspace](Cargo.toml) uses the [Apache-2.0 license](LICENSE).
The quantity planner is an independent implementation. The Rust core has no
external dependencies. The CLI uses `sha2` and the versions in [Cargo.lock](Cargo.lock).
Use `cargo tree --locked` to inspect the resolved graph.

| Input | Role | Acquisition and review |
|---|---|---|
| [NautilusTrader](https://github.com/nautechsystems/nautilus_trader/tree/bfa6e5455c894e4245c638418c55aa827bfc5635) | Comparison fixture only | LGPL v3 license in the upstream archive. [Runner](reference/verify_upstream.py) checks the SHA-256 and appends our test adapter to a temporary extraction. No upstream implementation is vendored. |
| [Rattle and AnTT](https://github.com/anthropics/rattle/tree/3237c1496bb7566637d2bacf51c67d8c984d4e56) | Rules, libraries and standalone checker | The upstream tree has Apache-2.0 licensing and component notices. The standalone checker builds from this tree. |
| [Abreto compiler](https://github.com/Abreto/rattle-prebuilt/releases/tag/build-3237c1496) | Unofficial Rattle compiler for Linux x86-64-v3 | Keep the archive's build information and notices with the tool. No executable is distributed in this source tree. |
| Bazel 9.3.1 and Docker | Resolve public dependencies and run the proof actions | [Pinned files](reference/preflight_split.py) and [setup commands](scripts/prepare_split.sh). The Python image is digest-pinned. Distribution packages in the build image can vary. |

The proof relies on the compiler, AnTT, the model and trusted host tooling.
A matching digest identifies an input. It cannot establish the correctness of
a third-party build. Source bootstrap and independent backend rechecking have
not been performed. The arithmetic model uses native natural-number extensions.
The Rattle executable checks bind a verdict to the corresponding binary.
Unconfined parsing, timing, printing and the independent Rust programs remain
outside the kernel theorem.

Use a clean checkout with trusted tool directories. The preparation step
downloads and runs external code and may reuse a local build image. Individual
archive checks do not re-attest every file in a populated cache. The unproved
runtime and offline proof containers use no network. Keep raw host logs and
build directories out of source releases. Review the upstream licenses and
notices before separately redistributing external artifacts.
