---
name: bump-deps
description: Upgrade the pinned Ghostty, Rust and Zig toolchains, crates, Nix inputs and GitHub Actions, report what changed upstream, verify, and open a PR. Use for /bump-deps or any request to bump, upgrade or update dependencies, the toolchain or Ghostty.
---

# Bump dependencies

## 1. Start

- Require a clean tree. `git fetch --all`, then branch from `origin/ghostty-main` as `deps/YYYY-MM-DD`.
- If `upstream/master` has commits that `ghostty-main` lacks, ask whether to merge them first, in a PR of their own.

## 2. Bump

Each bullet is its own commit, with the old and new versions in its body.

- **Ghostty.** In `crates/libghostty-vt-sys/build.rs`, set `GHOSTTY_COMMIT`, `GHOSTTY_VERSION` (from the new headers' `version.h`) and `GHOSTTY_TARBALL_SHA256`. Then regenerate the bindings:

  ```sh
  cargo run -p libghostty-vt-sys --features vendored,bindgen-tool --bin gen-bindings
  cargo fmt -p libghostty-vt-sys
  ```

  On macOS the generator needs Homebrew's LLVM, since Xcode's libclang fails on the musl targets: `LIBCLANG_PATH="$(brew --prefix llvm)/lib"`. Read the diff of `include/ghostty/vt/` between the two commits, and check each changed function against its wrapper.
- **Crates.** Raise the versions in both workspaces, then run `cargo update` in both: the root and `--manifest-path example/Cargo.toml`. Keep `rust-version` as it is unless a dependency forces it up, and keep the two workspaces' values equal.
- **Rust.** `channel` in `rust-toolchain.toml` and `rustVersion` in `flake.nix` must match.
- **Zig.** `zigPkg` in `flake.nix`, `version` in `fork-ci.yml` and `windows-ci.yml`, and the version in `AGENTS.md`. Use the version that the pinned Ghostty's `build.zig.zon` asks for.
- **Nix.** `nix flake update`, and `nix/mdbookkit.nix`. The flake's `ghostty` input stays on a release, because on macOS it links that release's prebuilt archive. `bindings-fresh` therefore fails whenever `build.rs` pins a later commit.
- **GitHub Actions.** Every `uses:` in `.github/`, pinned by full commit SHA with a `# vX.Y.Z` comment, and the Vercel CLI version in `book.yml`.

## 3. Verify

- `just check`. Look for `[target.<triple>.ghostty-vt]` in `~/.cargo/config.toml` first: it makes Cargo skip `build.rs` and link the library it names, so the tests don't cover the new Ghostty. To avoid it, run Cargo from a folder outside your home folder with another `CARGO_HOME`, and pass `--manifest-path`. The bindings generator is affected too: give it the new headers with `GHOSTTY_SOURCE_DIR`.
- `cargo +1.96 check --workspace --all-targets --features libghostty-vt/vendored`, with the `rust-version` from `Cargo.toml`.
- Compile a generated bindings change for the other targets that you can, such as `aarch64-apple-ios`.

## 4. Report and open a PR

Report breaking API changes, behaviour changes that still compile, and new Ghostty APIs that have no wrapper yet. Ask with the question tool which of those to take on, as separate work.

Open the PR through the `pr` skill. Projects that depend on this fork pin a commit, so say what they need to change when they move to the new one.
