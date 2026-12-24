#!/bin/sh
# Configure a fresh clone as a downstream project of this template.
# Usage: sh scripts/repo-template/setup.sh [project-remote-url]
#
# What it does:
#   1. Installs the hooks from .githooks/ into git's default hooks
#      directory (.git/hooks) and clears any local core.hooksPath, so the
#      repo copy of .githooks/ stays in place for later template syncs.
#   2. Turns the clone origin into the `template` remote (the template
#      repository is always this one; no configuration needed).
#   3. Fetches the template and warns about missing gate tools.
set -eu

# The one upstream every downstream project syncs from.
template_url=https://github.com/kusamatovv/rust-template.git

# Work from the repository root no matter where the script was called from.
repo_root=$(git rev-parse --show-toplevel)
cd "$repo_root"

# --- Hooks ------------------------------------------------------------------
# Default hooks location only: drop any local core.hooksPath override
# first, otherwise rev-parse would report the configured directory
# instead of the default one.
git config --unset core.hooksPath || true

# Install hook copies into the default hooks directory. The tracked
# .githooks/ folder stays untouched so update.sh can sync it later.
hooks_dir=$(git rev-parse --git-path hooks)
mkdir -p "$hooks_dir"
cp .githooks/* "$hooks_dir"/
chmod +x "$hooks_dir"/*
echo "hooks: installed into $hooks_dir"

if configured=$(git config --get core.hooksPath); then
    echo "warning: core.hooksPath is set to $configured and overrides $hooks_dir" >&2
fi

# --- Template remote --------------------------------------------------------
# No template remote yet: rename a template origin when the clone came
# straight from the template, otherwise just add the remote.
if git remote get-url template >/dev/null 2>&1; then
    echo "remote template: already configured ($(git remote get-url template))"
elif origin_url=$(git remote get-url origin 2>/dev/null) && [ "$origin_url" = "$template_url" ]; then
    git remote rename origin template
    echo "remote template: renamed origin to template"
    if [ "$#" -ge 1 ]; then
        git remote add origin "$1"
        echo "remote origin: added $1"
    else
        echo "next: git remote add origin <project-repository-url>"
    fi
else
    git remote add template "$template_url"
    echo "remote template: added $template_url"
    if [ "$#" -ge 1 ]; then
        if git remote get-url origin >/dev/null 2>&1; then
            git remote set-url origin "$1"
        else
            git remote add origin "$1"
        fi
        echo "remote origin: set to $1"
    fi
fi

# Fetch now so the first update.sh run starts from a known template tip.
# Offline clones still finish setup; update.sh fetches again later.
if git fetch template; then
    echo "remote template: fetched"
else
    echo "warning: git fetch template failed; run it later when online" >&2
fi

# The gate (just check) needs these tools; only warn, never install for the user.
command -v just >/dev/null 2>&1 || echo "warning: just not found; install it to run the gate" >&2
command -v alint >/dev/null 2>&1 || echo "warning: alint not found; install it with: cargo install alint --locked" >&2

echo "setup done"
