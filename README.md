# rust-template

Cargo workspace template with preset configs, dev tools, lints and
conventions for Rust projects developed with agents.

Companion repository: [rust-harness](https://github.com/kusamatovv/rust-harness)
(agent configs: skills, instructions, OpenCode/Pi folders). A project from
this template typically also relies on the global `rust-harness` config; all agent rules (universal and Rust-specific) live there.

## Layout

- `crates/` - workspace members.
- `Cargo.toml`, `clippy.toml`, `rustfmt.toml`, `rust-toolchain.toml` - Rust tool configs.
- `justfile`, `.alint.yml`, `.githooks/` - local gate and git hooks.
- `scripts/repo-template/` - `setup.sh` / `update.sh` for downstream sync.
- `AGENTS.md` - pointer only: agent rules live in `rust-harness`; projects add only their project-specific rules to their own copy.

## Requirements

- Rust through `rustup`; the pinned toolchain is in `rust-toolchain.toml`.
- `just` for the task recipes.
- `alint` 0.25.0 for the repository check (`cargo install alint --locked`).

## Usage

This repository is a GitHub template: create a project from it with the green
**Use this template** button (history is severed, which is fine — syncs arrive
through `scripts/repo-template/update.sh` over the `template` remote, see
below), or clone it and run `setup.sh` to keep the shared history:

```sh
git clone https://github.com/kusamatovv/rust-template.git <project>
cd <project>
```

Then:

1. Adjust `Cargo.toml`, `rust-toolchain.toml` and the crate list.
2. Run `sh scripts/repo-template/setup.sh` once: it enables the git hooks and turns the
   clone origin into the `template` remote (for a template-button clone it
   adds the remote next to `origin`).
3. Nothing to link: agent configs are global (see *Agent configs*).
4. Run `just check` before every commit.

Starting a project edits only the `# rust-template` heading, the crate list in
`Cargo.toml` (rename or replace the skeleton crate under `crates/app`),
`[workspace.package]` in `Cargo.toml` and a project `LICENSE`, plus new crates under
`crates/`. Everything else is template-owned and arrives by sync.

## Sync a project with this template

Template files (`scripts/repo-template/`, root configs, `.githooks/`,
`justfile`) are not edited in projects. Send a fix to this
repository first, then sync it downstream with a clean working tree:

```sh
sh scripts/repo-template/update.sh
```

The script cherry-picks new `template/main` commits onto a `chore/sync-template` branch,
squashes them into one sync commit stamped with a `Template-Sync:` trailer, runs
`just check`, and fast-forwards the current branch. On a cherry-pick conflict it stops
and prints the manual finish steps; resolve conflicts only in shared files (`Cargo.toml`,
`README.md`).

## Agent configs

Skills and harness configs are not part of this template and are NOT copied
or linked per project. There is exactly one machine-wide configuration in
[rust-harness](https://github.com/kusamatovv/rust-harness); the global config
paths (`~/.agents`, `~/.pi/agent`, `~/.config/opencode`) are
symlinks into that checkout. Project roots carry no agent folders at all.

This template ships no agent instructions: the universal and Rust rules are
the `AGENTS.md` and `rust` skill in `rust-harness`, loaded globally on the
machine. A project created from this template keeps only its
project-specific rules in its own `AGENTS.md`.

## License

MIT — see [LICENSE](LICENSE). The RTK OpenCode/Pi hooks that complement this
template live in `rust-harness` under Apache-2.0; see
[LICENSES/NOTICE.txt](LICENSES/NOTICE.txt).
