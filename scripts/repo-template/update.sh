#!/bin/sh
# Sync template-owned files from the template remote (its main branch).
# Usage: sh scripts/repo-template/update.sh
#
# Flow: fetch -> cherry-pick new template commits onto a sync branch ->
# squash them into one `chore(template): sync rust-template` commit stamped
# with a Template-Sync trailer -> run the gate -> fast-forward the
# current branch. Run setup.sh first so the template remote exists.
set -eu

# Work from the repository root no matter where the script was called from.
repo_root=$(git rev-parse --show-toplevel)
cd "$repo_root"

# Preconditions: a template remote to sync from, and nothing uncommitted
# that a cherry-pick could sweep into the sync commit.
if ! git remote get-url template >/dev/null 2>&1; then
    echo "error: no template remote; run scripts/repo-template/setup.sh first" >&2
    exit 1
fi
if [ -n "$(git status --porcelain)" ]; then
    echo "error: working tree is not clean; commit or stash your changes first" >&2
    exit 1
fi

# Remember where to land the fast-forward and what to squash back to.
start_branch=$(git branch --show-current)
if [ -z "$start_branch" ]; then
    echo "error: run this script from a branch, not a detached HEAD" >&2
    exit 1
fi
start_sha=$(git rev-parse HEAD)

# Fetch the newest template tip; every run syncs to it (main as-is).
git fetch template
target=$(git rev-parse template/main)

# Last synced template commit: the Template-Sync trailer of the previous
# sync commit, or the merge-base before the first sync.
last=$(git log -1 --format=%B --grep='^Template-Sync:' | sed -n 's/^Template-Sync: //p' | head -n 1)
if [ -z "$last" ]; then
    # No merge-base: histories are unrelated (repo created by copying template
    # files). Tolerate git merge-base exiting 1 under set -e and stop with
    # manual first-sync instructions instead of dying silently.
    last=$(git merge-base HEAD template/main || true)
    if [ -z "$last" ]; then
        echo "error: no Template-Sync trailer and no merge-base with template/main;" >&2
        echo "the first sync is manual: cherry-pick the template commits onto a" >&2
        echo "chore/sync-template branch, squash them into one" >&2
        echo "'chore(template): sync rust-template' commit carrying a" >&2
        echo "'Template-Sync: <template-main-sha>' trailer, run just check," >&2
        echo "then fast-forward the current branch." >&2
        exit 1
    fi
fi
if [ "$last" = "$target" ]; then
    echo "already synced to $target"
    exit 0
fi

# Do the work on a throwaway branch so main only moves by fast-forward.
sync_branch=chore/sync-template
if git show-ref --verify --quiet "refs/heads/$sync_branch"; then
    echo "error: branch $sync_branch already exists; delete it or finish it first" >&2
    exit 1
fi
git checkout -b "$sync_branch"

# Replay the new template commits. A stop here means a conflict (only
# shared files should conflict) or a failed hook; print the manual finish.
if ! git cherry-pick "$last"..template/main; then
    cat >&2 <<'EOF'
error: cherry-pick stopped (conflict or failed hook).
Resolve conflicts only in shared files (Cargo.toml, README.md),
then finish manually:
  git add -A
  GIT_EDITOR=true git cherry-pick --continue
  git reset --soft <branch-before-sync>
  git commit -m "chore(template): sync rust-template" -m "Template-Sync: <template-main-sha>"
  just check
EOF
    exit 1
fi

# Squash the replayed commits into one sync commit carrying the trailer.
git reset --soft "$start_sha"
git commit -m "chore(template): sync rust-template" -m "Template-Sync: $target"

# Gate the squashed state before it may land; leave the branch for fixes.
if ! just check; then
    echo "error: gate failed; fixes belong on branch $sync_branch before merging" >&2
    exit 1
fi

# Land by fast-forward only (linear history), then drop the sync branch.
git checkout "$start_branch"
git merge --ff-only "$sync_branch"
git branch -d "$sync_branch"
echo "synced to $target on $start_branch"
