[CmdletBinding()]
param(
    [string]$Branch = "wip/match-index-scope-4",
    [string]$Remote = "origin",
    [ValidateRange(15, 3600)]
    [int]$IntervalSeconds = 60
)

$ErrorActionPreference = "Stop"

function Invoke-Git {
    param(
        [Parameter(Mandatory = $true)]
        [string[]]$GitArgs,
        [switch]$CaptureOutput
    )

    $output = & git @GitArgs 2>&1
    $exitCode = $LASTEXITCODE

    if ($exitCode -ne 0) {
        $detail = ($output | ForEach-Object { "$_" }) -join [Environment]::NewLine
        throw "git $($GitArgs -join ' ') failed (exit $exitCode). $detail"
    }

    if ($CaptureOutput) {
        return (($output | ForEach-Object { "$_" }) -join [Environment]::NewLine)
    }

    if ($output) {
        $output | ForEach-Object { Write-Host $_ }
    }
}

Write-Host "============================================================"
Write-Host " ERPqob GitHub Auto-Sync"
Write-Host " Branch: $Branch"
Write-Host " Remote: $Remote"
Write-Host " Interval: $IntervalSeconds seconds"
Write-Host "============================================================"

try {
    $repoRoot = (Invoke-Git -GitArgs @("rev-parse", "--show-toplevel") -CaptureOutput).Trim()
    $repoRoot = (Resolve-Path -LiteralPath $repoRoot).Path
    $scriptRoot = (Resolve-Path -LiteralPath $PSScriptRoot).Path

    if ($repoRoot -ne $scriptRoot) {
        throw "Place auto-sync.ps1 in the repository root. Detected root: $repoRoot"
    }

    $currentBranch = (Invoke-Git -GitArgs @("branch", "--show-current") -CaptureOutput).Trim()
    if ($currentBranch -ne $Branch) {
        throw "This folder is on branch '$currentBranch', not '$Branch'. Switch branches before starting auto-sync."
    }

    $null = Invoke-Git -GitArgs @("--version") -CaptureOutput
}
catch {
    Write-Error $_
    exit 1
}

$trackingRef = "refs/remotes/$Remote/$Branch"
$lastDirtyWarning = $false

while ($true) {
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

    try {
        # Update only the configured branch's remote-tracking ref.
        $fetchRefspec = "+refs/heads/" + $Branch + ":" + $trackingRef
        Invoke-Git -GitArgs @(
            "fetch",
            "--prune",
            $Remote,
            $fetchRefspec
        )

        # Never overwrite local edits, staged changes, or untracked files.
        $localChanges = Invoke-Git -GitArgs @(
            "status",
            "--porcelain",
            "--untracked-files=normal"
        ) -CaptureOutput

        if (-not [string]::IsNullOrWhiteSpace($localChanges)) {
            if (-not $lastDirtyWarning) {
                Write-Warning "[$timestamp] Local changes detected. Auto-pull is paused to protect your work. Commit, stash, or move those files, then syncing will resume."
                $lastDirtyWarning = $true
            }
        }
        else {
            $lastDirtyWarning = $false

            $behindText = Invoke-Git -GitArgs @(
                "rev-list",
                "--count",
                "HEAD..$trackingRef"
            ) -CaptureOutput
            $behind = [int]$behindText.Trim()

            if ($behind -gt 0) {
                # Only fast-forward. Never create a merge commit or rewrite local history.
                & git merge-base --is-ancestor HEAD $trackingRef 2>$null
                if ($LASTEXITCODE -ne 0) {
                    Write-Warning "[$timestamp] Local and GitHub histories have diverged. No files were changed; resolve the Git history manually."
                }
                else {
                    Write-Host "[$timestamp] Found $behind new GitHub commit(s). Updating local files..."
                    Invoke-Git -GitArgs @("merge", "--ff-only", $trackingRef)
                    Write-Host "[$timestamp] Local files are up to date. Your running dev server can reload changed files."
                }
            }
        }
    }
    catch {
        Write-Warning "[$timestamp] Sync check failed: $_"
    }

    Start-Sleep -Seconds $IntervalSeconds
}
