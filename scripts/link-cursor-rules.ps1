# .cursorrules = Cursor 진입점 · *-cursorrules.md = Obsidian 고유 파일명 (동일 내용)
#
#   powershell -ExecutionPolicy Bypass -File scripts\link-cursor-rules.ps1

$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
Set-Location $root

function Remove-LinkOrFile {
    param([string]$Path)
    $full = Join-Path $root $Path
    if (-not (Test-Path $full)) { return }
    Remove-Item $full -Force
}

function New-SymLink {
    param(
        [Parameter(Mandatory)][string]$Link,
        [Parameter(Mandatory)][string]$Target
    )
    $linkPath = Join-Path $root $Link
    $linkDir = Split-Path $linkPath -Parent
    $linkName = Split-Path $linkPath -Leaf

    if (-not (Test-Path $linkDir)) {
        New-Item -ItemType Directory -Path $linkDir -Force | Out-Null
    }

    $resolved = Join-Path $linkDir $Target
    if (-not (Test-Path $resolved)) {
        Write-Warning "Skip (target missing): $Link -> $Target"
        return
    }

    Remove-LinkOrFile $Link

    $out = cmd /c "cd /d `"$linkDir`" && mklink `"$linkName`" `"$Target`"" 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "mklink failed for $Link -> $Target : $out"
    }
    Write-Host "mklink: $Link -> $Target"
}

function Sync-CursorRules {
    param(
        [string]$Dir,
        [string]$ObsidianName,
        [string[]]$LegacyMd = @("cursorrules.md")
    )
    $dotRel = if ($Dir -eq ".") { ".cursorrules" } else { Join-Path $Dir ".cursorrules" }
    $mdRel = if ($Dir -eq ".") { $ObsidianName } else { Join-Path $Dir $ObsidianName }
    $dotPath = Join-Path $root $dotRel
    $mdPath = Join-Path $root $mdRel

    if (-not (Test-Path $dotPath)) {
        Write-Warning "Skip (no .cursorrules): $Dir"
        return
    }

    $dotItem = Get-Item $dotPath -Force
    if ($dotItem.LinkType -eq "SymbolicLink") {
        Write-Warning "Skip (dot is symlink): $dotRel"
        return
    }

    $content = Get-Content $dotPath -Raw -Encoding UTF8
    $utf8 = [System.Text.UTF8Encoding]::new($false)
    [System.IO.File]::WriteAllText($dotPath, $content, $utf8)
    [System.IO.File]::WriteAllText($mdPath, $content, $utf8)

    foreach ($legacy in $LegacyMd) {
        $legacyRel = if ($Dir -eq ".") { $legacy } else { Join-Path $Dir $legacy }
        if ($legacyRel -ne $mdRel) {
            Remove-LinkOrFile $legacyRel
        }
    }

    Write-Host "synced: $dotRel -> $mdRel"
}

$entries = @(
    @{ Dir = "."; Obsidian = "root-cursorrules.md" },
    @{ Dir = "backend"; Obsidian = "backend-cursorrules.md" },
    @{ Dir = "frontend"; Obsidian = "frontend-cursorrules.md" },
    @{ Dir = "backend\apps\titanic\_docs"; Obsidian = "titanic-cursorrules.md" },
    @{ Dir = "backend\apps\project_design\_docs"; Obsidian = "project-design-cursorrules.md" },
    @{ Dir = "backend\apps\protein_design\_docs"; Obsidian = "protein-design-cursorrules.md" }
)
foreach ($e in $entries) {
    Sync-CursorRules -Dir $e.Dir -ObsidianName $e.Obsidian -LegacyMd @("cursorrules.md")
}

$vaultMirrors = @(
    @{ Vault = "vault\cloud.proteier\root-cursorrules.md"; Target = "..\..\root-cursorrules.md"; Code = "root-cursorrules.md" },
    @{ Vault = "vault\cloud.proteier\.cursorrules"; Target = "..\..\.cursorrules"; Code = ".cursorrules" },
    @{ Vault = "vault\backend\backend-cursorrules.md"; Target = "..\..\backend\backend-cursorrules.md"; Code = "backend\backend-cursorrules.md" },
    @{ Vault = "vault\backend\.cursorrules"; Target = "..\..\backend\.cursorrules"; Code = "backend\.cursorrules" },
    @{ Vault = "vault\frontend\frontend-cursorrules.md"; Target = "..\..\frontend\frontend-cursorrules.md"; Code = "frontend\frontend-cursorrules.md" },
    @{ Vault = "vault\frontend\.cursorrules"; Target = "..\..\frontend\.cursorrules"; Code = "frontend\.cursorrules" }
)
$vaultLegacy = @(
    "vault\cloud.proteier\cursorrules.md",
    "vault\backend\cursorrules.md",
    "vault\frontend\cursorrules.md",
    "vault\backend\apps\titanic\_docs\cursorrules.md",
    "vault\backend\apps\titanic\_docs\.cursorrules"
)
foreach ($m in $vaultMirrors) {
    if (-not (Test-Path (Join-Path $root $m.Code))) {
        Write-Warning "Skip vault mirror (code missing): $($m.Code)"
        continue
    }
    New-SymLink -Link $m.Vault -Target $m.Target
}
foreach ($f in $vaultLegacy) {
    Remove-LinkOrFile $f
    if (Test-Path (Join-Path $root $f)) { Write-Host "removed vault legacy: $f" }
}

# 코드 트리 레거시 cursorrules.md (루트·backend·frontend)
foreach ($legacy in @("cursorrules.md", "backend\cursorrules.md", "frontend\cursorrules.md")) {
    Remove-LinkOrFile $legacy
}

Write-Host ""
Write-Host "Done. .cursorrules + *-cursorrules.md (unique Obsidian names)"
