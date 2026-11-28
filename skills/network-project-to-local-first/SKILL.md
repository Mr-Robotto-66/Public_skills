---
name: network-project-to-local-first
description: Convert an existing network-drive Git project to a local-first workflow with a local C drive clone, GitHub as origin, and a pull-only network runtime checkout. Use when the user mentions a network drive repo, moving a project off the network drive, setting up a local-first git workflow, runtime checkouts, or a sync helper.
---
# Network Project To Local First

## When to use

Use this skill when a project already exists on a network drive and the user wants to convert it to a local-first Git workflow:

- local clone on `C:`
- GitHub as the main remote
- network repo kept as the runtime checkout
- optional one-step sync helper

## Default decision

Unless the user says otherwise, use this model:

```mermaid
flowchart LR
    localClone["LocalCloneOnC"] -->|"push"| githubOrigin["GitHubOrigin"]
    githubOrigin -->|"pull"| networkRuntime["NetworkRuntimeCopy"]
```

Do not recommend pushing directly into a checked-out non-bare network repo as the main workflow.

## Deliverables

Create these files in the project root:

- `gitreadme.md`
- `sync-network.ps1`
- `sync-network.cmd`

If the project has no top-level `README.md`, add one and point it at `gitreadme.md`.

## Workflow

1. Inspect the existing network repo:
   - `git status -sb`
   - `git remote -v`
   - confirm the repo root and default branch
2. Confirm the target local folder:
   - if missing, create it by cloning from GitHub
   - if present, verify whether it is empty or already a Git repo
3. Use the local clone for all new edits and commits.
4. Keep GitHub as `origin`.
5. Treat the network repo as a pull-only runtime copy.
6. Add the workflow docs and sync helper to the local repo.
7. Commit from the local repo, then push and update the network repo.

## Validation checklist

- [ ] Local clone exists on `C:`
- [ ] Local clone `origin` points to GitHub
- [ ] Network repo is still a normal checkout, not the main development repo
- [ ] `gitreadme.md` explains manual push then network pull
- [ ] `sync-network.ps1` blocks dirty local repos and refuses to run from the network repo
- [ ] `sync-network.cmd` wraps the PowerShell helper
- [ ] Local and network repos are clean after sync

## Implementation notes

- Reuse the working `sync-network.ps1` pattern from this project, especially the PowerShell stderr handling and the guard against running from the network repo.
- Use project-specific paths; do not hardcode paths from one repo into another.
- Keep the helper generic by parameterizing the network repo path.

## Additional resources

- See [examples.md](examples.md) for a worked conversion example.
- See [reference.md](reference.md) for pitfalls and file expectations.
- Use the templates in `scripts/` as starting points, then replace placeholders.
