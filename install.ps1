<#
.SYNOPSIS
    Installs skills from this repository into your local AI coding tools on Windows.

.DESCRIPTION
    Links (via NTFS directory junctions, no Admin rights needed) or copies skills from
    .\skills\ into the skill directories of Claude Code, Cursor, GitHub Copilot, and/or Codex.

    Note on Cursor: Cursor automatically discovers skills in ~/.claude/skills in addition to
    ~/.cursor/skills. If you use both Claude Code and Cursor, passing -Tools claude avoids
    duplicate entries in Cursor. If you use Cursor alone, pass -Tools cursor.

.EXAMPLE
    .\install.ps1
    Install all skills into Claude Code (+ Cursor), Copilot, and Codex using junctions.

.EXAMPLE
    .\install.ps1 -Tools cursor -Skills neumorphic-ui,neumorphic-toggle
    Install only the UI skills into Cursor.

.EXAMPLE
    .\install.ps1 -Mode Copy -Tools claude,copilot
    Copy skills instead of creating junctions.

.EXAMPLE
    .\install.ps1 -Uninstall -Tools claude,copilot,codex
    Remove skills installed from this repository.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [ValidateSet('Junction', 'Copy')]
    [string]$Mode = 'Junction',

    [ValidateSet('claude', 'cursor', 'copilot', 'codex')]
    [string[]]$Tools = @('claude', 'copilot', 'codex'),

    [string[]]$Skills,

    [switch]$ReplaceExisting,

    [switch]$Uninstall
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$RepoRoot  = Split-Path -Parent $MyInvocation.MyCommand.Path
$SkillsDir = Join-Path $RepoRoot 'skills'

if (-not (Test-Path -LiteralPath $SkillsDir)) {
    throw "Skills directory not found: $SkillsDir"
}

$ToolPaths = @{
    'claude'  = Join-Path (Join-Path $env:USERPROFILE '.claude')  'skills'
    'cursor'  = Join-Path (Join-Path $env:USERPROFILE '.cursor')  'skills'
    'copilot' = Join-Path (Join-Path $env:USERPROFILE '.copilot') 'skills'
    'codex'   = Join-Path (Join-Path $env:USERPROFILE '.codex')   'skills'
}

function Normalize-FullPath {
    param([Parameter(Mandatory = $true)][string]$Path)
    return [System.IO.Path]::GetFullPath($Path).TrimEnd('\')
}

function Test-IsReparsePoint {
    param([Parameter(Mandatory = $true)][string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { return $false }
    $item = Get-Item -LiteralPath $Path -Force
    return (($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0)
}

function Get-ReparseTarget {
    param([Parameter(Mandatory = $true)][string]$Path)
    $item = Get-Item -LiteralPath $Path -Force
    $t = $item.Target
    if ($t -is [System.Array]) {
        if ($t.Count -gt 0) { $t = [string]$t[0] } else { $t = '' }
    }
    if ([string]::IsNullOrWhiteSpace($t)) { return '' }
    return (Normalize-FullPath $t)
}

function Remove-SkillTarget {
    param([Parameter(Mandatory = $true)][string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { return }
    if (Test-IsReparsePoint $Path) {
        [System.IO.Directory]::Delete($Path, $false)
    } else {
        Remove-Item -LiteralPath $Path -Recurse -Force
    }
}

$available = @(Get-ChildItem -LiteralPath $SkillsDir -Directory | Where-Object {
    (-not $_.Name.StartsWith('.')) -and (Test-Path -LiteralPath (Join-Path $_.FullName 'SKILL.md'))
} | Sort-Object Name)

if ($Skills -and $Skills.Count -gt 0) {
    $selected = @()
    foreach ($req in $Skills) {
        $match = $available | Where-Object { $_.Name -eq $req }
        if (-not $match) {
            $names = ($available | ForEach-Object { $_.Name }) -join ', '
            throw "Unknown skill '$req'. Available skills: $names"
        }
        $selected += $match
    }
} else {
    $selected = $available
}

if ($selected.Count -eq 0) {
    Write-Warning "No skills found in $SkillsDir."
    exit 0
}

$normalizedRepoRoot = Normalize-FullPath $RepoRoot

foreach ($tool in $Tools) {
    $toolDir = $ToolPaths[$tool]
    if (-not $Uninstall -and -not (Test-Path -LiteralPath $toolDir)) {
        if ($PSCmdlet.ShouldProcess($toolDir, "Create tool skills directory")) {
            New-Item -ItemType Directory -Path $toolDir -Force | Out-Null
        }
    }

    foreach ($folder in $selected) {
        $src = Normalize-FullPath $folder.FullName
        $dst = Join-Path $toolDir $folder.Name

        if ($Uninstall) {
            if (-not (Test-Path -LiteralPath $dst)) { continue }
            $isLink = Test-IsReparsePoint $dst
            $ownedByRepo = $isLink -and (Get-ReparseTarget $dst).StartsWith($normalizedRepoRoot, [System.StringComparison]::OrdinalIgnoreCase)
            if ($ownedByRepo -or $ReplaceExisting) {
                if ($PSCmdlet.ShouldProcess($dst, "Uninstall skill '$($folder.Name)'")) {
                    Remove-SkillTarget $dst
                }
                Write-Host "[$tool] Removed $($folder.Name)"
            } else {
                Write-Warning "[$tool] Skipping '$($folder.Name)': not linked to this repo. Pass -ReplaceExisting to force removal."
            }
            continue
        }

        if (Test-Path -LiteralPath $dst) {
            $isLink = Test-IsReparsePoint $dst
            if ($Mode -eq 'Junction' -and $isLink -and (Get-ReparseTarget $dst).Equals($src, [System.StringComparison]::OrdinalIgnoreCase)) {
                Write-Host "[$tool] OK (already linked): $($folder.Name)" -ForegroundColor DarkGray
                continue
            }

            $ownedByRepo = $isLink -and (Get-ReparseTarget $dst).StartsWith($normalizedRepoRoot, [System.StringComparison]::OrdinalIgnoreCase)
            if ($ownedByRepo -or $ReplaceExisting) {
                $action = if ($Mode -eq 'Junction') { "Replace with junction -> $src" } else { "Copy skill <- $src" }
                if ($PSCmdlet.ShouldProcess($dst, $action)) {
                    Remove-SkillTarget $dst
                    if ($Mode -eq 'Junction') {
                        New-Item -ItemType Junction -Path $dst -Target $src | Out-Null
                    } else {
                        Copy-Item -LiteralPath $src -Destination $dst -Recurse -Force
                    }
                }
                Write-Host "[$tool] Updated ($Mode): $($folder.Name)" -ForegroundColor Green
            } else {
                Write-Warning "[$tool] Skipping '$($folder.Name)': already exists at $dst. Re-run with -ReplaceExisting to overwrite."
            }
        } else {
            $action = if ($Mode -eq 'Junction') { "Create junction -> $src" } else { "Copy skill <- $src" }
            if ($PSCmdlet.ShouldProcess($dst, $action)) {
                if ($Mode -eq 'Junction') {
                    New-Item -ItemType Junction -Path $dst -Target $src | Out-Null
                } else {
                    Copy-Item -LiteralPath $src -Destination $dst -Recurse -Force
                }
            }
            Write-Host "[$tool] Installed ($Mode): $($folder.Name)" -ForegroundColor Green
        }
    }
}
