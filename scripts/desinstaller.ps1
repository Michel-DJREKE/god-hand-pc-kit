# Désinstalle le God Hand PC Kit (votre jeu et votre BIOS d'origine ne sont pas touchés).
param([string]$InstallDir = (Split-Path -Parent $PSScriptRoot))
try { $Host.UI.RawUI.WindowTitle = 'God Hand PC Kit - Désinstallation' } catch {}
Write-Host "Désinstallation du God Hand PC Kit ($InstallDir)" -ForegroundColor Yellow
if (Get-Process pcsx2-qt -ErrorAction SilentlyContinue) { Write-Host "Fermez PCSX2 d'abord." -ForegroundColor Red; Read-Host "Entrée pour fermer"; exit 1 }
if ((Read-Host "Confirmer la désinstallation ? (O/N)") -notmatch '^[oOyY]') { exit 0 }

$garder = (Read-Host "Garder vos sauvegardes (cartes mémoire et états) ? (O/N, conseillé : O)") -match '^[oOyY]'
if ($garder) {
  $dst = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'God Hand - sauvegardes'
  New-Item -ItemType Directory -Force $dst | Out-Null
  foreach ($d in 'memcards','sstates') { $s = Join-Path $InstallDir "PCSX2\$d"; if (Test-Path $s) { Copy-Item $s $dst -Recurse -Force } }
  Write-Host "Sauvegardes copiées dans : $dst" -ForegroundColor Green
}
$bureau = [Environment]::GetFolderPath('Desktop')
Get-ChildItem $bureau -Filter 'God Hand - *.lnk' | Remove-Item -Force
Remove-Item (Join-Path ([Environment]::GetFolderPath('Programs')) 'God Hand PC Kit') -Recurse -Force -ErrorAction SilentlyContinue
Set-Location $env:TEMP
Remove-Item $InstallDir -Recurse -Force -ErrorAction SilentlyContinue
Write-Host "Désinstallation terminée. Votre jeu (.iso) n'a pas été supprimé." -ForegroundColor Green
Read-Host "Entrée pour fermer"
