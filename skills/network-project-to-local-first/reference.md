# Reference

## Core rule

The network repo is the runtime checkout, not the normal coding checkout.

## Why this pattern

- local editing is faster and more reliable
- Git operations are less fragile on `C:`
- the runtime path still stays available for tools that must run from the network location

## Preflight checks

Before converting a project:

- confirm the network repo is clean or understand any existing changes
- confirm GitHub is reachable and should remain `origin`
- confirm the local destination path is correct
- confirm nobody relies on direct commits from the network repo as the primary workflow

## Required file expectations

### `gitreadme.md`

Should explain:

- local clone path
- network runtime path
- normal manual workflow
- one-step sync workflow
- troubleshooting for dirty local or network repos

### `sync-network.ps1`

Should:

- require a clean local repo
- discover the current branch when not supplied
- push to `origin`
- fetch and pull the matching branch in the network repo
- refuse to run from the network checkout itself

### `sync-network.cmd`

Should call:

```text
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0sync-network.ps1" %*
```

## Common mistakes

- pushing directly into a checked-out network repo as if it were the main remote
- leaving uncommitted test edits in the network repo
- hardcoding repo-specific paths into the skill template without replacing them
- capturing Git stderr in PowerShell in a way that treats normal progress output as a failure
