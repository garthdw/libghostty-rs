set positional-arguments

# `vendored` builds the pinned Ghostty with Zig, so no installed library is needed.
features := "libghostty-vt/vendored,libghostty-vt/png,libghostty-vt/allocator_api,libghostty-vt/log,libghostty-vt/tracing"
examples := "--locked --manifest-path example/Cargo.toml"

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
    cargo test --locked --workspace --no-fail-fast --features {{features}} "$@"

# Build the examples
examples:
    cargo build {{examples}} --workspace --features wasm_rs/vendored
    cargo test {{examples}} -p wasm_rs --features vendored

# Build the Wasm example and run it in Node
wasm:
    cargo build {{examples}} -p wasm_rs --lib --example smoke --target wasm32-unknown-unknown --features wasm_rs/vendored
    node example/wasm_rs/run.mjs example/target/wasm32-unknown-unknown/debug/examples/smoke.wasm example/target/wasm32-unknown-unknown/debug/wasm_rs.wasm

# Run the soundness tests, as `nix run .#miri` does
miri:
    cargo +nightly miri test --locked -p libghostty-vt-sys --lib
    cargo +nightly miri test --locked -p libghostty-vt --lib alloc::tests::
    cargo +nightly miri test --locked -p libghostty-vt --lib miri_soundness

# Build the book, in Nix
book:
    nix develop .#book -c nix develop -c mdbook build
