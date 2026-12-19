# Choisir (ou changer) le BIOS PS2 et l'image du jeu God Hand.
# -Manquants : ne demande que ce qui manque (utilisé par le lanceur).
param([switch]$Manquants, [string]$InstallDir = (Split-Path -Parent $PSScriptRoot))
. (Join-Path $PSScriptRoot 'commun.ps1')
try { $Host.UI.RawUI.WindowTitle = 'God Hand PC Kit - BIOS et jeu' } catch {}
Write-Host "=============================================" -ForegroundColor Yellow
Write-Host "   God Hand PC Kit : votre BIOS et votre jeu"   -ForegroundColor Yellow
Write-Host "=============================================" -ForegroundColor Yellow
if (Get-Process pcsx2-qt -ErrorAction SilentlyContinue) { Write-Host "Fermez PCSX2 d'abord." -ForegroundColor Red; Read-Host "Entrée pour fermer"; exit 1 }

$bios = Set-KitBios -InstallDir $InstallDir -Forcer:(-not $Manquants)
if (-not $bios) { $bios = Set-KitBios -InstallDir $InstallDir -SansQuestion }   # garde l'ancien s'il existe
if ($bios) { Write-Host "  BIOS : $bios" -ForegroundColor Green } else { Write-Host "  BIOS : non choisi" -ForegroundColor Yellow }
$iso = Set-KitIso -InstallDir $InstallDir -Forcer:(-not $Manquants)
if (-not $iso) { $iso = Set-KitIso -InstallDir $InstallDir -SansQuestion }
if ($iso) { Write-Host "  Jeu  : $iso" -ForegroundColor Green } else { Write-Host "  Jeu  : non choisi" -ForegroundColor Yellow }

Write-Host ""
if ($bios -and $iso) { Write-Host "Tout est prêt ! Lancez le jeu avec un raccourci God Hand du Bureau." -ForegroundColor Green; Start-Sleep 3 }
else { Read-Host "Il manque encore quelque chose (voir le guide README). Entrée pour fermer" }
