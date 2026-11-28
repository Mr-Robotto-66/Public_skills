[CmdletBinding()]
param(
    [string]$Branch,
    [string]$NetworkRepoPath = 'F:\REPLACE_WITH_NETWORK_REPO'
)

$ErrorActionPreference = 'Stop'

function Invoke-Git {
    param(
        [Parameter(Mandatory = $true)]
        [string]$RepoPath,

        [Parameter(Mandatory = $true)]
        [string[]]$Arguments
    )

    $previousNativeErrorPreference = $PSNativeCommandUseErrorActionPreference
    $PSNativeCommandUseErrorActionPreference = $false

    try {
        $output = & git -C $RepoPath @Arguments | Out-String
        $exitCode = $LASTEXITCODE
    }
    finally {
        $PSNativeCommandUseErrorActionPreference = $previousNativeErrorPreference
    }

    if ($exitCode -ne 0) {
        $commandText = ($Arguments -join ' ')
        throw "git $commandText failed in '$RepoPath'.`n$output"
    }

    return $output.Trim()
}

function Get-RepoRoot {
    param(
        [Parameter(Mandatory = $true)]
        [string]$RepoPath
    )

    $result = & git -C $RepoPath rev-parse --show-toplevel 2>$null
    if ($LASTEXITCODE -ne 0) {
        throw "'$RepoPath' is not a Git repository."
    }

    return $result.Trim()
}

function Get-NormalizedPath {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path
    )

    return ($Path -replace '/', '\').TrimEnd('\')
}

$scriptRepoRoot = Get-RepoRoot -RepoPath $PSScriptRoot
$networkRepoRoot = Get-RepoRoot -RepoPath $NetworkRepoPath

$normalizedScriptRepoRoot = Get-NormalizedPath -Path $scriptRepoRoot
$normalizedNetworkRepoRoot = Get-NormalizedPath -Path $networkRepoRoot

if ($normalizedScriptRepoRoot -eq $normalizedNetworkRepoRoot) {
    throw "Run this helper from the local clone, not from the network repo."
}

$localStatus = Invoke-Git -RepoPath $scriptRepoRoot -Arguments @('status', '--porcelain')
if ($localStatus) {
    throw "The local repo has uncommitted changes. Commit or stash them before syncing."
}

if (-not $Branch) {
    $Branch = (Invoke-Git -RepoPath $scriptRepoRoot -Arguments @('branch', '--show-current')).Trim()
}

if (-not $Branch) {
    throw "Could not determine the current branch."
}

Write-Host "Local repo:   $scriptRepoRoot"
Write-Host "Network repo: $networkRepoRoot"
Write-Host "Branch:       $Branch"
Write-Host ''
Write-Host "Pushing '$Branch' to GitHub..."
Invoke-Git -RepoPath $scriptRepoRoot -Arguments @('push', 'origin', $Branch) | Out-Null

Write-Host "Fetching '$Branch' in the network repo..."
Invoke-Git -RepoPath $networkRepoRoot -Arguments @('fetch', 'origin', $Branch) | Out-Null

$networkBranch = (Invoke-Git -RepoPath $networkRepoRoot -Arguments @('branch', '--show-current')).Trim()

if ($networkBranch -ne $Branch) {
    $localBranchMatch = Invoke-Git -RepoPath $networkRepoRoot -Arguments @('branch', '--list', $Branch)
    if ($localBranchMatch) {
        Write-Host "Switching network repo from '$networkBranch' to '$Branch'..."
        Invoke-Git -RepoPath $networkRepoRoot -Arguments @('checkout', $Branch) | Out-Null
    }
    else {
        Write-Host "Creating network branch '$Branch' to track origin/$Branch..."
        Invoke-Git -RepoPath $networkRepoRoot -Arguments @('checkout', '-b', $Branch, '--track', "origin/$Branch") | Out-Null
    }
}

Write-Host "Pulling '$Branch' into the network repo..."
Invoke-Git -RepoPath $networkRepoRoot -Arguments @('pull', 'origin', $Branch) | Out-Null

Write-Host ''
Write-Host 'Sync complete.'
