# AGENTS.md

Rust project instructions, shipped with
[rust-template](https://github.com/kusamatovv/rust-template). Merge these
rules into the project's `AGENTS.md` (the universal rules come from
[rust-harness](https://github.com/kusamatovv/rust-harness): it is the
single machine-wide config, linked from the global config paths; project
roots carry no agent folders. See the template README). The `rust` skill owns the detailed Rust rules; this file only
pins the project-wide invariants a checker or lint enforces.

## Index
- Keep context small: read the files the task needs, not the whole repository, exploiting project entry points (`Cargo.toml`, `lib.rs`/`main.rs` or equivalents) to understand which parts are affected by the task.
- Short description for each crate must be provided in workspace `Cargo.toml`. Read it to understand project structure and keep it up to date.
- Short description for each module must be provided in crate's `lib.rs` or `main.rs`. No glob exports (except in tests), each export has a comment-description. Read it to understand crate structure and keep it up to date.

## Rust
- Keep configuration files at repository root.
- Do not reformat code outside the task's change. Use `cargo.fmt`.
- Inherit version, edition, rust-version and lints from the workspace.
- Reference dependencies only through workspace.dependencies.
- Keep each crate small, single-purpose and loosely coupled.
- Keep `lib.rs` to module declarations and re-exports. `lib.rs` must contain only exports and comment-descriptions.
- Keep main.rs to wiring and I/O.
- Push invariants into types where the language allows; validate at boundaries; do not swallow errors.
- Keep lints as warnings and deny them at the gate.
- Suppress a lint with #[expect] and a reason.
- Do not unwrap outside tests.
- Make every expect state why the call cannot fail.
- Do not panic in a function that returns Result.
- Do not use glob imports outside tests.
- Log from libraries and print only at the binary edge.
- Replace bool parameters with an enum or two methods.
- Use `thiserror` in libraries and `anyhow` at the binary edge.

### API
- Crates must have "flat" API. All internal modules must be hidden and `lib.rs` must reexport everything.
- Each module in its own file, each type and its closely related types (implementations, errors) in the same module.
- Files are organized to a hierarchy, where the most common types in the root and most specific are in leafs.
- Do not create `module/mod.rs`, create `module.rs` + `module/` instead.
- Do not reexport symbols from different crates.
- Do not define module-level functions. Put every function in an `impl` block of a type that owns the behavior.
- Exception: proc-macro entry points must be free functions in the proc-macro crate's `lib.rs` (`#[proc_macro_derive]` cannot annotate methods); test functions and helpers inside `#[cfg(test)]` modules, and `main` in binaries and examples, are likewise exempt because the test and binary harness requires free functions.
- All structs must have public fields by default. Fields must be hidden only if the struct needs an invariant which depends on two or more fields. For single-field invariants create a wrapper type for the field type (the wrapper's own field may stay private).
- Do not define constructors for types. Instances are created either through "TryFrom"/"From" or through Rust struct construction syntax.

## Docs
- Implementation notes (features, deviations, caveats) live only in code next to the behaviour; do not duplicate them in READMEs.
- Document errors, panics and safety in dedicated sections.
- Keep doc examples compiled and tested.
- Keep documentation loosely coupled and next to the code it describes.

## Tests
- Keep unit tests in a cfg(test) module next to the code.
- Put integration tests in the crate's tests/ directory.
- Name tests after the behavior and condition they check.
- Check one behavior per test.
- Keep tests free of network, clock and environment.
- Add a regression test for every fixed bug.
- Keep test fixtures in the repository.
- Do not widen the public API for tests.
- Give every assertion a message.
