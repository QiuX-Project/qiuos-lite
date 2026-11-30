<#
.SYNOPSIS
    Buduje prawdziwy, bootowalny obraz .iso systemu QiuOS Lite 1.0 na Windows.
.DESCRIPTION
    Automatycznie wykrywa Docker Desktop lub WSL i uruchamia oficjalny builder
    Alpine Linux mkimage.sh, zapisujac gotowy obraz w folderze .\dist\
#>

$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$DistDir  = Join-Path $RepoRoot "dist"
New-Item -ItemType Directory -Force -Path $DistDir | Out-Null

Write-Host ""
Write-Host "  ============================================================" -ForegroundColor Cyan
Write-Host "    QiuOS Lite 1.0 (Cyber Edition) - Windows ISO Builder" -ForegroundColor Cyan
Write-Host "  ============================================================" -ForegroundColor Cyan
Write-Host ""

# 1. Try Docker Desktop first (cleanest, 100% reproducible Alpine 3.21 container)
$dockerCmd = Get-Command docker -ErrorAction SilentlyContinue
if ($dockerCmd) {
    Write-Host "[*] Wykryto Docker — uruchamiam budowanie w kontenerze alpine:3.21..." -ForegroundColor Green
    & docker run --rm --privileged `
        -e OUT_DIR=/workspace/dist `
        -v "${RepoRoot}:/workspace" `
        -w /workspace `
        alpine:3.21 `
        sh -c "sed -i 's/\r$//' /workspace/build/build-iso.sh && sh /workspace/build/build-iso.sh"

    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "[OK] Gotowe! Plik ISO znajduje sie w: $DistDir" -ForegroundColor Green
        Get-ChildItem "$DistDir\*.iso" | Format-Table Name, @{Label="Size (MB)";Expression={[math]::Round($_.Length/1MB, 1)}}
        exit 0
    } else {
        Write-Error "Budowanie w Dockerze zakonczylo sie bledem (kod: $LASTEXITCODE)."
    }
}

# 2. Check if WSL has an installed Linux distro
$wslList = (& wsl --list --quiet 2>$null) | Where-Object { $_ -and $_.Trim() -ne "" }
if ($wslList) {
    Write-Host "[*] Wykryto WSL ($($wslList[0].Trim())) — sprawdzam czy Alpine lub Docker jest dostepny w WSL..." -ForegroundColor Yellow
    $wslPath = ($RepoRoot -replace '\\', '/') -replace '^([A-Za-z]):', { "/mnt/" + $_.Groups[1].Value.ToLower() }
    & wsl -u root sh -c "cd '$wslPath' && sed -i 's/\r$//' build/build-iso.sh && sh build/build-iso.sh"
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[OK] Gotowe! Plik ISO znajduje sie w: $DistDir" -ForegroundColor Green
        exit 0
    }
}

# 3. Neither Docker nor WSL Linux distro is installed yet
Write-Host "[!] Na tym Windowsie nie ma jeszcze zainstalowanego Docker Desktop ani dystrybucji WSL." -ForegroundColor Yellow
Write-Host ""
Write-Host "Masz 2 szybkie opcje, aby wygenerowac prawdziwy plik qiuos-lite-1.0-x86_64.iso:" -ForegroundColor White
Write-Host ""
Write-Host "  OPCJA A (Chmura - najprostsza, bez instalowania czegokolwiek):" -ForegroundColor Cyan
Write-Host "    1. Wrzuc ten folder na GitHub (nowe repozytorium)."
Write-Host "    2. Wejdz w zakladke Actions -> 'Build QiuOS Lite ISO' -> 'Run workflow'."
Write-Host "    3. Po ~3 minutach pobierz gotowy plik .iso z sekcji Artifacts!"
Write-Host ""
Write-Host "  OPCJA B (Lokalnie na tym Windowsie):" -ForegroundColor Cyan
Write-Host "    1. Zainstaluj Docker Desktop:  winget install Docker.DockerDesktop"
Write-Host "    2. Uruchom Docker Desktop, a potem ponownie odpal ten skrypt:"
Write-Host "       .\build\build-windows.ps1"
Write-Host ""
exit 1
