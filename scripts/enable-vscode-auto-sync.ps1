[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

$repoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot "..")).Path
$syncScript = Join-Path $repoRoot "auto-sync.ps1"
$vscodeDir = Join-Path $repoRoot ".vscode"
$tasksPath = Join-Path $vscodeDir "tasks.json"
$taskLabel = "ERPqob GitHub Auto-Sync"

if (-not (Test-Path -LiteralPath $syncScript -PathType Leaf)) {
    throw "auto-sync.ps1 was not found at the repository root. Pull the latest GitHub changes first."
}

if (-not (Test-Path -LiteralPath $vscodeDir -PathType Container)) {
    New-Item -ItemType Directory -Path $vscodeDir | Out-Null
}

$task = [ordered]@{
    label = $taskLabel
    type = "shell"
    command = "powershell.exe"
    args = @(
        "-NoProfile",
        "-ExecutionPolicy",
        "Bypass",
        "-File",
        '\${workspaceFolder}\auto-sync.ps1'
    )
    runOptions = @{
        runOn = "folderOpen"
    }
    problemMatcher = @()
    presentation = @{
        echo = $true
        reveal = "always"
        focus = $false
        panel = "dedicated"
    }
}

if (Test-Path -LiteralPath $tasksPath -PathType Leaf) {
    try {
        $config = Get-Content -LiteralPath $tasksPath -Raw | ConvertFrom-Json -ErrorAction Stop
    }
    catch {
        throw "Your existing .vscode/tasks.json is not valid JSON. It was not changed. Fix its JSON syntax, then run this installer again. Details: $_"
    }

    if ($null -eq $config -or $config -is [array]) {
        throw "Your existing tasks.json must contain a JSON object. It was not changed."
    }

    if ($null -eq $config.PSObject.Properties["tasks"]) {
        $config | Add-Member -MemberType NoteProperty -Name "tasks" -Value @()
    }

    $existingTasks = @($config.tasks | Where-Object { $_.label -ne $taskLabel })
    $config.tasks = @($existingTasks) + @($task)
}
else {
    $config = [ordered]@{
        version = "2.0.0"
        tasks = @($task)
    }
}

$json = $config | ConvertTo-Json -Depth 50
$encoding = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($tasksPath, $json + [Environment]::NewLine, $encoding)

Write-Host ""
Write-Host "ERPqob VS Code auto-sync task installed."
Write-Host "Task file: $tasksPath"
Write-Host ""
Write-Host "Next steps:"
Write-Host "1. In VS Code, allow automatic tasks for this workspace when prompted."
Write-Host "2. Close and reopen this ERPqob workspace."
Write-Host "3. The auto-sync task will check GitHub every 60 seconds."
Write-Host ""
Write-Host "To stop syncing, terminate the 'ERPqob GitHub Auto-Sync' task terminal."
