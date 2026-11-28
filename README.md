# AI Coding Skills (Public)

A curated collection of reusable `SKILL.md` skills compatible with **Claude Code**, **Cursor**, **GitHub Copilot**, and **Codex**.

## Included Skills

| Skill | Category | Description |
|---|---|---|
| [`neumorphic-ui`](skills/neumorphic-ui/SKILL.md) | Web / UI | Neumorphic (soft UI) design system with copy-ready tokens for light and dark themes, dual-shadow depth, and an accessible palette derived from one accent color |
| [`neumorphic-toggle`](skills/neumorphic-toggle/SKILL.md) | Web / UI | Drop-in neumorphic light/dark mode sky toggle (drifting clouds, sun, twinkling stars, textured moon) with saved preference and keyboard support |
| [`bcgw-wms-html`](skills/bcgw-wms-html/SKILL.md) | Web / GIS | Stream live public BC Geographic Warehouse (BCGW) layers into standalone HTML / Leaflet maps via OpenMaps WMS with CQL filters, custom SLD symbology, and lazy collapsible legend groups |
| [`pyt-params`](skills/pyt-params/SKILL.md) | ArcGIS Pro | Update ArcGIS Python Toolbox (`.pyt`) parameter help descriptions in companion XML metadata files |
| [`pyt-reload`](skills/pyt-reload/SKILL.md) | ArcGIS Pro | Enforce the `importlib.reload()` hot-reload pattern in `.pyt` toolboxes so `.py` edits apply without restarting ArcGIS Pro |
| [`network-project-to-local-first`](skills/network-project-to-local-first/SKILL.md) | Git Workflow | Convert an existing network-drive Git repo to a local-first `C:` clone + GitHub `origin` + pull-only network runtime checkout |
| [`setup-local-first-project`](skills/setup-local-first-project/SKILL.md) | Git Workflow | Set up a new project with a local-first Git workflow and one-step network sync helper from day one |

## Tool Compatibility

All skills follow the open Agent Skills specification (`<skill-name>/SKILL.md` with YAML frontmatter) and work across:

- **Claude Code** (`~/.claude/skills/`)
- **Cursor** (`~/.cursor/skills/` — also automatically reads `~/.claude/skills/`)
- **GitHub Copilot** (`~/.copilot/skills/`)
- **Codex** (`~/.codex/skills/`)

## Installation

### Windows (PowerShell)

Clone the repository and run `install.ps1` (creates NTFS directory junctions by default — no Administrator privileges required, and `git pull` automatically updates all tools):

```powershell
git clone https://github.com/Mr-Robotto-66/Public_skills.git
cd Public_skills
.\install.ps1
```

Install a subset of skills or target specific tools:

```powershell
# Cursor only, UI skills only
.\install.ps1 -Tools cursor -Skills neumorphic-ui,neumorphic-toggle

# Copy files instead of creating junctions
.\install.ps1 -Mode Copy -Tools claude,copilot

# Preview changes without modifying anything
.\install.ps1 -WhatIf
```

### macOS / Linux

```bash
git clone https://github.com/Mr-Robotto-66/Public_skills.git
cd Public_skills
chmod +x install.sh
./install.sh
```

### Agent Skills CLI (optional)

Because skills live under the standard root `skills/` directory, anyone with Node.js can also install directly via:

```bash
npx skills add Mr-Robotto-66/Public_skills
```

## Updating

If you installed using junctions/symlinks (the default), simply pull the latest changes:

```bash
git pull
```

Re-run `install.ps1` / `install.sh` only when new skills are added to the repository.
