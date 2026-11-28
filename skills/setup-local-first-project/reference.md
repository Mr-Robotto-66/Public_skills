# Reference

## Order matters

For new projects, build the workflow in this sequence:

1. local repo
2. GitHub `origin`
3. runtime checkout on the network path
4. workflow docs
5. sync helper

This avoids treating the network path as the primary repo.

## Expected project docs

### `README.md`

Keep it short:

- what the project is
- where the main docs live
- point to `gitreadme.md` for the workflow

### `gitreadme.md`

Should explain:

- local repo path
- network runtime path
- manual push then network pull
- one-step sync helper

## Helper expectations

The project should ship with:

- `sync-network.ps1`
- `sync-network.cmd`

The PowerShell helper should be the source of truth, with the `.cmd` file as a wrapper.

## Common mistakes

- initializing the network repo first and then coding there by habit
- forgetting to set `origin` before writing workflow docs
- leaving the helper with placeholder paths
- not documenting where the runtime checkout lives
