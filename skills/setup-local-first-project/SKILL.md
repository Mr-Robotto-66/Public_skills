---
name: setup-local-first-project
description: Set up a brand-new project with a local-first Git workflow from day one, using a local C drive repo for development, GitHub as origin, and a separate network runtime checkout. Use when the user wants to create a project from scratch, start a new repo, set up a local-first git workflow, or add a sync helper for a runtime checkout.
---
# Setup Local First Project

## When to use

Use this skill when the project is new or being initialized from scratch and the user wants to avoid network-drive development issues from the beginning.

## Default architecture

```mermaid
flowchart LR
    localClone["LocalProjectOnC"] -->|"push"| githubOrigin["GitHubOrigin"]
    githubOrigin -->|"pull"| networkRuntime["NetworkRuntimeCopy"]
```

## Default rule

Create the project locally first, then connect GitHub, then create the network runtime checkout.

## Deliverables

Create these project files:

- `README.md`
- `gitreadme.md`
- `sync-network.ps1`
- `sync-network.cmd`

## Workflow

1. Create the project in a local `C:` path.
2. Initialize Git there or clone the empty/new remote.
3. Set `origin` to GitHub.
4. Create the network runtime checkout as a separate clone or checkout.
5. Add the workflow docs and sync helper to the local repo.
6. Make the first commit from the local repo.
7. Push to GitHub.
8. Pull into the network runtime checkout.

## Validation checklist

- [ ] Local project path exists and is the main development repo
- [ ] GitHub `origin` is configured
- [ ] Network runtime checkout exists as a separate repo path
- [ ] `README.md` points to `gitreadme.md`
- [ ] `gitreadme.md` explains the local-first model
- [ ] sync helper files exist and use the correct network path
- [ ] first push and first network pull succeed

## Implementation notes

- Reuse the helper layout from `scripts/` (`sync-network.ps1`, `sync-network.cmd`, and `gitreadme-template.md`).
- Keep repo-specific paths in one place so they are easy to replace.
- If the project is not supposed to be on GitHub, ask what remote should replace `origin` before building the final helper.

## Additional resources

- See [examples.md](examples.md) for a concrete new-project setup.
- See [reference.md](reference.md) for sequencing, decisions, and pitfalls.
- Use the templates in `scripts/` as the default starting point.
