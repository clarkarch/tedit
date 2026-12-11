# tedit

A terminal text editor/IDE in Rust, built on the [OpenTUI fork](https://github.com/clarkarch/opentui-fork) crate.

## Rules

- If the fork API is missing something, fix it in `clarkarch/opentui-fork`, tag a release, and update `Cargo.toml`. Do not work around it here.
- No `unsafe`.

## Commands

```sh
cargo run                            # run the app, Ctrl+Q quits
cargo fmt --check                    # format gate
cargo clippy --all-targets           # lint gate, warnings already deny
cargo test                           # tests
cargo build --release --locked       # release build, lands at target/release/tedit
```

Run the narrowest check first while iterating, then the full set before calling it done.

## Git commits

Conventional Commits with a required scope, lowercase subject, imperative, one logical change per commit:

```
feat(editor): add save shortcut
fix(view): keep cursor in view on resize
refactor(keymap): split keymap out of main
```

Use the body only for the why, not a replay of the diff.
