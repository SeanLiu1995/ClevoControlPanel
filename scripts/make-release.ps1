<#
.SYNOPSIS
    打包 ClevoControlPanel 发行包（exe + dll → zip），并输出 SHA-256。

.DESCRIPTION
    把编译产物目录里的 clevo-app.exe 与 InsydeDCHU.dll 收集到一个命名规范的目录，
    压缩为 ClevoControlPanel-v<版本>-win-x64.zip，并生成 SHA256SUMS.txt 供发行页使用。

.PARAMETER Version
    版本号，默认 2.0.0。只影响产物命名，不修改二进制。

.PARAMETER SourceDir
    编译产物所在目录，默认 <仓库>/dist/win-x64。

.PARAMETER OutputDir
    发行包输出目录，默认 <仓库>/release（已被 .gitignore 忽略）。

.EXAMPLE
    pwsh -File .\scripts\make-release.ps1 -Version 2.0.1
#>
[CmdletBinding()]
param(
    [string]$Version  = '2.0.0',
    [string]$SourceDir = (Join-Path $PSScriptRoot '..\dist\win-x64'),
    [string]$OutputDir = (Join-Path $PSScriptRoot '..\release')
)

$ErrorActionPreference = 'Stop'

$requiredFiles = @('clevo-app.exe', 'InsydeDCHU.dll')
$packageName   = "ClevoControlPanel-v$Version-win-x64"

function Write-Step([string]$Text) { Write-Host "==> $Text" -ForegroundColor Cyan }

# 1. 校验输入
if (-not (Test-Path -LiteralPath $SourceDir)) {
    throw "找不到编译产物目录：$SourceDir（用 -SourceDir 指定实际的产物目录）"
}

$missing = @()
foreach ($f in $requiredFiles) {
    if (-not (Test-Path -LiteralPath (Join-Path $SourceDir $f))) { $missing += $f }
}
if ($missing.Count -gt 0) {
    throw "产物目录缺少必需文件：$($missing -join ', ')"
}

# 2. 准备干净的暂存目录
$stagingRoot = Join-Path ([IO.Path]::GetTempPath()) ("clevo-rel-" + [guid]::NewGuid().ToString('N'))
$staging     = Join-Path $stagingRoot $packageName
New-Item -ItemType Directory -Path $staging -Force | Out-Null

try {
    Write-Step "收集文件到 $staging"
    foreach ($f in $requiredFiles) {
        Copy-Item -LiteralPath (Join-Path $SourceDir $f) -Destination $staging
    }

    # 3. 压缩
    if (-not (Test-Path -LiteralPath $OutputDir)) {
        New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
    }
    $zipPath = Join-Path $OutputDir "$packageName.zip"
    if (Test-Path -LiteralPath $zipPath) { Remove-Item -LiteralPath $zipPath -Force }

    Write-Step "压缩为 $zipPath"
    Compress-Archive -Path $staging -DestinationPath $zipPath -CompressionLevel Optimal

    # 4. 校验和
    $hash = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash
    $sumFile = Join-Path $OutputDir 'SHA256SUMS.txt'
    "$hash  $packageName.zip" | Set-Content -LiteralPath $sumFile -Encoding utf8NoBOM

    Write-Step '完成'
    [pscustomobject]@{
        Package = $zipPath
        SizeMB  = [math]::Round((Get-Item -LiteralPath $zipPath).Length / 1MB, 2)
        SHA256  = $hash
        SumFile = $sumFile
    } | Format-List

    Write-Host ''
    Write-Host '下一步：把 zip 上传到 GitHub Release，并把上面的 SHA-256 一起写进发行说明。' -ForegroundColor Yellow
}
finally {
    if (Test-Path -LiteralPath $stagingRoot) {
        Remove-Item -LiteralPath $stagingRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}