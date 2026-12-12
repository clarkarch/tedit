# tedit

A cross-platform terminal text editor/IDE in Rust, built on the [OpenTUI fork](https://github.com/clarkarch/opentui-fork) crate.

## Platforms

Linux (x64 and arm64; glibc released, musl buildable), macOS (x64 and arm64, released as a universal binary), and
Windows (x64 and arm64, MSVC). Linux releases build on Ubuntu 22.04 so the glibc floor stays at 2.35.

Only Linux commits native artifacts. On macOS and Windows, point `OPENTUI_LIB_DIR` at the fetched artifacts before building:

```sh
export OPENTUI_LIB_DIR=$(sh scripts/fetch-native.sh x86_64-macos)
```

Use `aarch64-macos` on Apple silicon and `x86_64-windows` or `aarch64-windows` on Windows. Linux needs nothing.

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

## Releases

A `v*` tag runs `release.yml` and leaves the result as a draft. Publish it explicitly:

```sh
gh release edit v0.1.0 --draft=false
```

or run the `publish` workflow with the tag. A draft keeps assets and notes, and stays off the releases page until published.
