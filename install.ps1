# Requires PowerShell 5.1+
# 把仓里的 .codebuddy/* 合并安装到 ~/.codebuddy/
# 合并策略：已存在的文件不动，新增的文件拷过去；输出 added/skipped/conflict 清单
#
# 注意：仓里的 .codebuddy/ 既是源，也是仓库自身作"测试工程"时 CodeBuddy 直接读的项目级配置。
# 跟 ~/.codebuddy/（用户级全局）是两个不同位置，本脚本职责是把前者复制到后者。

[CmdletBinding()]
param(
    [switch]$DryRun,    # 只打印不执行
    [switch]$Force      # 覆盖已存在文件（默认合并模式不覆盖）
)

$ErrorActionPreference = 'Stop'
$ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$Source = Join-Path $ScriptRoot '.codebuddy'
$Target = Join-Path $HOME '.codebuddy'

if (-not (Test-Path $Source)) {
    Write-Error "Source not found: $Source"
    exit 1
}

Write-Host "Source : $Source" -ForegroundColor Cyan
Write-Host "Target : $Target" -ForegroundColor Cyan
Write-Host "Mode   : $(if ($Force) {'FORCE (overwrite)'} elseif ($DryRun) {'DRY-RUN'} else {'MERGE (keep existing)'})" -ForegroundColor Cyan
Write-Host ""

if (-not (Test-Path $Target)) {
    if (-not $DryRun) { New-Item -ItemType Directory -Path $Target -Force | Out-Null }
    Write-Host "[CREATE] $Target" -ForegroundColor Green
}

$Added = New-Object System.Collections.Generic.List[string]
$Skipped = New-Object System.Collections.Generic.List[string]
$Overwritten = New-Object System.Collections.Generic.List[string]

Get-ChildItem -Path $Source -Recurse -File | ForEach-Object {
    $relative = $_.FullName.Substring($Source.Length).TrimStart('\','/')
    $dest = Join-Path $Target $relative
    $destDir = Split-Path -Parent $dest

    if (-not (Test-Path $destDir)) {
        if (-not $DryRun) { New-Item -ItemType Directory -Path $destDir -Force | Out-Null }
    }

    if (Test-Path $dest) {
        if ($Force) {
            if (-not $DryRun) { Copy-Item -Path $_.FullName -Destination $dest -Force }
            $Overwritten.Add($relative)
        } else {
            $Skipped.Add($relative)
        }
    } else {
        if (-not $DryRun) { Copy-Item -Path $_.FullName -Destination $dest }
        $Added.Add($relative)
    }
}

Write-Host ""
Write-Host "===== Summary =====" -ForegroundColor Yellow
Write-Host "Added    : $($Added.Count)" -ForegroundColor Green
$Added | ForEach-Object { Write-Host "  + $_" -ForegroundColor Green }

if ($Force) {
    Write-Host "Overwritten : $($Overwritten.Count)" -ForegroundColor Magenta
    $Overwritten | ForEach-Object { Write-Host "  ~ $_" -ForegroundColor Magenta }
} else {
    Write-Host "Skipped (already exists, use -Force to overwrite) : $($Skipped.Count)" -ForegroundColor DarkGray
    $Skipped | ForEach-Object { Write-Host "  = $_" -ForegroundColor DarkGray }
}

if ($DryRun) {
    Write-Host ""
    Write-Host "DRY-RUN: nothing was actually copied." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Done." -ForegroundColor Green
