# Requires PowerShell 5.1+
# 反向同步：把 ~/.codebuddy/ 里已经存在于本仓 .codebuddy/ 下的文件拉回仓库
# 仅对仓里已有的文件做 update，不会把 ~/.codebuddy/ 里仓里没有的新文件加进来
# （需要主动新增的文件请手动 cp + git add）

[CmdletBinding()]
param(
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
$ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$Source = Join-Path $HOME '.codebuddy'
$Target = Join-Path $ScriptRoot '.codebuddy'

if (-not (Test-Path $Source)) {
    Write-Error "Source not found: $Source"
    exit 1
}
if (-not (Test-Path $Target)) {
    Write-Error "Target not found: $Target"
    exit 1
}

Write-Host "Source : $Source" -ForegroundColor Cyan
Write-Host "Target : $Target" -ForegroundColor Cyan
Write-Host "Mode   : $(if ($DryRun) {'DRY-RUN'} else {'PULL-BACK (overwrite repo files)'})" -ForegroundColor Cyan
Write-Host ""

$Updated = New-Object System.Collections.Generic.List[string]
$Identical = New-Object System.Collections.Generic.List[string]
$Missing = New-Object System.Collections.Generic.List[string]

Get-ChildItem -Path $Target -Recurse -File | ForEach-Object {
    $relative = $_.FullName.Substring($Target.Length).TrimStart('\','/')
    $live = Join-Path $Source $relative

    if (-not (Test-Path $live)) {
        $Missing.Add($relative)
        return
    }

    $repoHash = (Get-FileHash $_.FullName -Algorithm SHA256).Hash
    $liveHash = (Get-FileHash $live -Algorithm SHA256).Hash
    if ($repoHash -ne $liveHash) {
        if (-not $DryRun) { Copy-Item -Path $live -Destination $_.FullName -Force }
        $Updated.Add($relative)
    } else {
        $Identical.Add($relative)
    }
}

Write-Host ""
Write-Host "===== Summary =====" -ForegroundColor Yellow
Write-Host "Updated   : $($Updated.Count)" -ForegroundColor Green
$Updated | ForEach-Object { Write-Host "  ~ $_" -ForegroundColor Green }

Write-Host "Identical : $($Identical.Count)" -ForegroundColor DarkGray
Write-Host "Missing in ~/.codebuddy (kept in repo) : $($Missing.Count)" -ForegroundColor Yellow
$Missing | ForEach-Object { Write-Host "  ! $_" -ForegroundColor Yellow }

Write-Host ""
if ($DryRun) {
    Write-Host "DRY-RUN: nothing was actually copied." -ForegroundColor Yellow
} else {
    Write-Host "Done. Now check 'git status' and commit if intended." -ForegroundColor Green
}
