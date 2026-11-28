# Example Conversion

## Scenario

The project currently runs from:

```text
F:\team_share\GIS\Example_Project
```

You want development to move to:

```text
C:\Projects\Example_Project
```

GitHub already exists and should stay `origin`.

## Result

Use this workflow:

1. Check the network repo:

```powershell
cd F:\team_share\GIS\Example_Project
git status -sb
git remote -v
```

2. Create the local clone:

```powershell
git clone https://github.com/example-org/example-project.git C:\Projects\Example_Project
```

3. Add:

- `gitreadme.md`
- `sync-network.ps1`
- `sync-network.cmd`

4. Do all future edits in the local clone:

```powershell
cd C:\Projects\Example_Project
git add .
git commit -m "Describe the change"
```

5. Sync the runtime checkout:

```powershell
.\sync-network.cmd
```

## Manual fallback

If the helper is not wanted, the manual steps are:

```powershell
git push origin main
cd F:\team_share\GIS\Example_Project
git pull origin main
```
