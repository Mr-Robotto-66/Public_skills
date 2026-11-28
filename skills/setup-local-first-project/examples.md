# Example New Project Setup

## Scenario

You are starting a new GIS automation project named `Forest_Reports`.

Use:

```text
C:\Projects\Forest_Reports
```

for development, and:

```text
F:\team_share\GIS\Forest_Reports
```

for the runtime checkout.

## Result

1. Create the local repo:

```powershell
mkdir C:\Projects\Forest_Reports
cd C:\Projects\Forest_Reports
git init
git remote add origin https://github.com/example-org/forest-reports.git
```

2. Add starter files:

- `README.md`
- `gitreadme.md`
- `sync-network.ps1`
- `sync-network.cmd`

3. Commit from the local repo:

```powershell
git add .
git commit -m "Initialize local-first project workflow"
git push -u origin main
```

4. Create or update the network checkout:

```powershell
git clone https://github.com/example-org/forest-reports.git F:\team_share\GIS\Forest_Reports
```

5. After future changes, sync with:

```powershell
cd C:\Projects\Forest_Reports
.\sync-network.cmd
```
