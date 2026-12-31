set positional-arguments

# `vendored` builds the pinned Ghostty with Zig, so no installed library is needed.
features := "libghostty-vt/vendored,libghostty-vt/png,libghostty-vt/allocator_api,libghostty-vt/log,libghostty-vt/tracing"
workspace := "--locked --manifest-path " + quote(justfile_directory() / "Cargo.toml")
examples := "--locked --manifest-path " + quote(justfile_directory() / "example/Cargo.toml")
pinned_cargo := quote(just_executable()) + " pinned-cargo"

# List the recipes
default:
    @just --list --unsorted

# Run what Fork CI runs
check: lint test examples wasm miri

# Check formatting, lints and docs
lint:
    cargo fmt --check
    cargo fmt --check --all --manifest-path example/Cargo.toml
    cargo clippy --locked --workspace --all-targets --features {{features}},libghostty-vt-sys/bindgen-tool -- -D warnings
    RUSTDOCFLAGS="-D warnings" cargo doc --locked --workspace --no-deps --features {{features}}

# Format the code
fmt:
    cargo fmt
    cargo fmt --all --manifest-path example/Cargo.toml

# Run the tests, such as `just test resize`
test *args:
    {{pinned_cargo}} test {{workspace}} --workspace --no-fail-fast --features {{features}} "$@"

# Build the examples
examples:
    {{pinned_cargo}} build {{examples}} --workspace --features wasm_rs/vendored
    {{pinned_cargo}} test {{examples}} -p wasm_rs --features vendored

# Build the Wasm example and run it in Node
wasm:
    {{pinned_cargo}} build {{examples}} -p wasm_rs --lib --example smoke --target wasm32-unknown-unknown --features wasm_rs/vendored
    node example/wasm_rs/run.mjs example/target/wasm32-unknown-unknown/debug/examples/smoke.wasm example/target/wasm32-unknown-unknown/debug/wasm_rs.wasm

# Run the soundness tests, as `nix run .#miri` does
miri:
    cargo +nightly miri test --locked -p libghostty-vt-sys --lib
    cargo +nightly miri test --locked -p libghostty-vt --lib alloc::tests::
    cargo +nightly miri test --locked -p libghostty-vt --lib miri_soundness

# Run Cargo without the user's own config, so that it links the pinned Ghostty
#
# A `[target.<triple>.ghostty-vt]` table there replaces the vendored build with
# some other library, and a config in this repository can't unset it. Cargo
# reads configs from `CARGO_HOME` and from every parent of the working
# directory, which often includes `~/.cargo`, so this avoids both. Settings such
# as `RUSTC_WRAPPER` still work as environment variables.
[private]
[no-exit-message]
pinned-cargo +args:
    #!/usr/bin/env bash
    set -euo pipefail
    user_home="${CARGO_HOME:-$HOME/.cargo}"
    home="$PWD/target/cargo-home"
    # Share the downloads, with the locks and usage records that keep other
    # Cargo runs from changing or cleaning up what this one uses.
    mkdir -p "$home" "$user_home/registry" "$user_home/git"
    records=(.package-cache .package-cache-mutate .global-cache)
    (cd "$user_home" && touch "${records[@]}")
    for name in registry git "${records[@]}"; do
        ln -sfn "$user_home/$name" "$home/$name"
    done
    # rustup finds rust-toolchain.toml from the working directory too.
    if command -v rustup &>/dev/null; then
        RUSTUP_TOOLCHAIN="$(rustup show active-toolchain | cut -d' ' -f1)"
        export RUSTUP_TOOLCHAIN
    fi
    cd /
    CARGO_HOME="$home" exec cargo "$@"

# Build the book, in Nix
book:
    nix develop .#book -c nix develop -c mdbook build
