# Local-First Git Workflow

Replace the paths in this file for the new project.

- Local development repo: `C:\Projects\REPLACE_PROJECT_NAME`
- GitHub remote: `origin`
- Network runtime repo: `F:\REPLACE_WITH_NETWORK_REPO`

## Standard workflow

1. Create and edit the project in the local repo
2. Commit locally
3. Push to GitHub
4. Pull into the network runtime checkout

## Helper

Run:

```powershell
.\sync-network.cmd
```

## Rules

- The local repo is the main development repo
- The network repo is the runtime checkout
- Keep both repos clean before syncing
