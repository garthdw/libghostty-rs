---
name: pr
description: Open, update or stack pull requests on this fork. Covers which repository and base to target, what the description says, showing a visible change, and updating pushed branches without rewriting them. Use before any `gh pr create`, and when adding commits to an open PR.
---

# Pull requests

PRs go to this fork, `garthdw/libghostty-rs`, with `ghostty-main` as the base. Never open one on `Uzaaft/libghostty-rs`: `gh` picks the parent repository by default in a fresh clone, so pass `--repo garthdw/libghostty-rs --base ghostty-main` every time.

## Before opening it

1. Run `just check`.
2. If a public API changed, check that the README, `book-src/` and the examples still match.
3. Read `git diff <base>...HEAD`. Look for names or code from a private project: this repository is public.

## Description

Follow `.github/pull_request_template.md`. `gh pr create --body-file` skips the template, so write its sections yourself:

- **What changes, and why**, in a sentence or two, then bullets. Say what a user of the crates sees, not which functions changed.
- Mark a breaking API change as such, with what callers have to do.
- `Closes #N` or `Part of #N`, and `Stacked on #M`, where they apply.
- **Checks:** what you ran and what you tried live. Always say what you couldn't check. Fork CI covers Linux x86_64 only, so say whether you tested macOS.

For a change made for speed, give the numbers before and after, and what they were measured on.

For a change in what an example prints, show its output before and after in code blocks, taking "before" from a worktree of the base. `ghostling_rs` opens a window, so ask before launching it.

## Stacked PRs

- Before `gh pr create`, run `git fetch --prune` and `git ls-remote --exit-code --heads origin <base>`. If the base is gone it was merged, so target `ghostty-main`.
- To fix a lower PR, commit on its branch, then merge it into each branch above, in order. Never force push.
- Merge a stack bottom-up, retargeting each PR to `ghostty-main` (`gh pr edit N --base ghostty-main`) before merging the one below it: deleting a merged base branch closes the PRs stacked on it.

## Adding commits

Check `gh pr view N --json state` first: pushing to a merged PR's branch makes commits that no PR will merge. If it has merged, branch from `origin/ghostty-main` and open a new one.
