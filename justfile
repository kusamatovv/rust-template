# Run tests before clippy: clippy artifacts can break the next test binary on Windows.
check:
    cargo fmt --all -- --check
    cargo nextest run --workspace --all-targets --all-features --locked
    cargo check --workspace --all-targets --all-features --locked
    # Doc tests run once the workspace has a library target.
    @if [ -d crates ] && find crates -name lib.rs -print -quit | grep -q .; then cargo test --workspace --doc --all-features --locked; fi
    cargo clippy --workspace --all-targets --all-features --locked -- -D warnings
    alint check

fix:
    cargo fmt --all
    alint fix
