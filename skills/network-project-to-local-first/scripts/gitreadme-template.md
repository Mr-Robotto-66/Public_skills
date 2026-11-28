# Local-First Git Workflow

Replace the paths in this file for the target project.

- Local development repo: `C:\Projects\REPLACE_PROJECT_NAME`
- GitHub remote: `origin`
- Network runtime repo: `F:\REPLACE_WITH_NETWORK_REPO`

## Manual workflow

1. Edit and commit in the local clone
2. `git push origin <branch>`
3. `git pull origin <branch>` in the network repo

## One-step workflow

Run:

```powershell
.\sync-network.cmd
```

## Rules

- Do not do normal coding in the network repo
- Keep the network repo clean before pulling
- Only committed changes can be synced
