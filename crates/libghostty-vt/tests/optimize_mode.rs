//! Ghostty's Debug mode checks a whole page's integrity on every line feed, so
//! writes run thousands of times slower than in an optimized build.
// These call into libghostty, which Miri cannot execute. Only vendored builds
// choose the mode: an installed library can be in any.
#![cfg(all(not(miri), feature = "vendored"))]

use libghostty_vt::build_info::{OptimizeMode, optimize_mode};

/// The `profiling` profile is optimized and has debug info, so
/// `cargo test --profile profiling` covers the two together.
#[test]
#[cfg_attr(debug_assertions, ignore = "needs an optimized profile")]
fn optimized_builds_do_not_link_a_debug_ghostty() {
    assert_ne!(
        optimize_mode().expect("optimize mode should be known"),
        OptimizeMode::Debug
    );
}
