# rust-template

Cargo workspace template with preset configs, dev tools, lints and
conventions for Rust projects developed with agents.

Companion repository: [rust-harness](https://github.com/kusamatovv/rust-harness)
(agent configs: skills, instructions, OpenCode/Pi folders). A project from
this template typically also copies `rust-harness` configs in (globally or
per project); the Rust-specific `AGENTS.md` rules ship here, the universal
agent rules live in `rust-harness`.

## Layout

- `crates/` - workspace members.
- `Cargo.toml`, `clippy.toml`, `rustfmt.toml`, `rust-toolchain.toml` - Rust tool configs.
- `justfile`, `.alint.yml`, `.githooks/` - local gate and git hooks.
- `scripts/repo-template/` - `setup.sh` / `update.sh` for downstream sync.
- `AGENTS.md` - Rust project instructions; merge into the project's `AGENTS.md`.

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
3. Link the shared agent configs from `rust-harness` (see *Agent configs*).
4. Run `just check` before every commit.

Starting a project edits only the `# rust-template` heading, the crate list in
`Cargo.toml` (rename or replace the skeleton crate under `crates/app`),
`[workspace.package]` in `Cargo.toml` and a project `LICENSE`, plus new crates under
`crates/`. Everything else is template-owned and arrives by sync.

## Sync a project with this template

Template files (`scripts/repo-template/`, root configs, `.githooks/`,
`justfile`, `AGENTS.md` Rust section) are not edited in projects. Send a fix to this
repository first, then sync it downstream with a clean working tree:

```sh
sh scripts/repo-template/update.sh
```

The script cherry-picks new `template/main` commits onto a `chore/sync-template` branch,
squashes them into one sync commit stamped with a `Template-Sync:` trailer, runs
`just check`, and fast-forwards the current branch. On a cherry-pick conflict it stops
and prints the manual finish steps; resolve conflicts only in shared files (`Cargo.toml`,
`README.md`, `AGENTS.md`).

## Agent configs

Skills and harness configs are not part of this template; they come from
[rust-harness](https://github.com/kusamatovv/rust-harness) as symlinks, never
copies. Clone `rust-harness` next to the project and link its folders at the
project root (`.rpi` stays real: rpi rejects a symlinked `.rpi`):

```sh
for d in .agents .opencode .pi; do ln -s ../rust-harness/$d $d; done
mkdir -p .rpi && cp ../rust-harness/.rpi/settings.json .rpi/settings.json
```

The versioned `.rpi/settings.json` points `skillDirs` at `.agents/skills`.
This template ships only the Rust `AGENTS.md` section; merge it with the
universal `AGENTS.md` from `rust-harness` when creating a project.

## License

MIT — see [LICENSE](LICENSE). The RTK OpenCode/Pi hooks that complement this
template live in `rust-harness` under Apache-2.0; see
[LICENSES/NOTICE.txt](LICENSES/NOTICE.txt).
