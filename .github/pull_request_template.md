Closes # <!-- or Part of #N when the PR does not complete the Issue -->

## What was done

<!-- One logical change; the PR title is a Conventional Commit with scope,
     breaking changes get `!` and the breaking label. -->

## Scope

<!-- Areas (labels): -->

## Breaking

<!-- No / yes: what breaks and how to migrate. -->

## Verification

<!-- `just check` run locally in the worktree; attach the real output or its
     summary. GitHub Actions is an optional mirror, not proof. -->

## Risks and open questions

<!-- What can go wrong; what was deliberately not done; what the reviewer
     or owner must decide. -->

## Cleanup after merge (PR author)

- [ ] Branch deleted on GitHub and locally (after human confirmation, AGENTS.md hard rule)
- [ ] Worktree removed (`git worktree list` shows only the main checkout)
