# Lance God Hand en mode Normal (sans triches) ou Triche (codes cochés dans PCSX2).
# Si le BIOS ou le jeu manquent, ils sont demandés automatiquement.
param(
  [ValidateSet('Normal','Triche')][string]$Mode = 'Normal',
  [string]$InstallDir = (Split-Path -Parent $PSScriptRoot)
)
. (Join-Path $PSScriptRoot 'commun.ps1')
Add-Type -AssemblyName PresentationFramework
function Show-Message($t, [string]$type = 'Information') { [System.Windows.MessageBox]::Show($t, "God Hand ($Mode)", 'OK', $type) | Out-Null }

$p   = Join-Path $InstallDir 'PCSX2'
$exe = "$p\pcsx2-qt.exe"
if (-not (Test-Path $exe)) { Show-Message "PCSX2 est introuvable.`nRelancez Installer.bat depuis le kit." 'Error'; exit 1 }
if (Get-Process pcsx2-qt -ErrorAction SilentlyContinue) { Show-Message "PCSX2 est déjà ouvert.`nFermez-le d'abord, puis relancez ce raccourci." 'Warning'; exit }

# BIOS et jeu : demandés s'ils manquent (une console s'ouvre alors pour guider)
$bios = Set-KitBios -InstallDir $InstallDir -SansQuestion
$iso  = Set-KitIso  -InstallDir $InstallDir -SansQuestion
if (-not $bios -or -not $iso) {
  Show-Message ("Avant de jouer, le kit a besoin de :`n" + $(if (-not $bios) { "  - votre BIOS PS2 (fichier .bin d'environ 4 Mo)`n" } else { '' }) + $(if (-not $iso) { "  - votre image du jeu God Hand (.iso)`n" } else { '' }) + "`nUne fenêtre va vous demander de les choisir.")
  Start-Process "$env:windir\System32\WindowsPowerShell\v1.0\powershell.exe" -Wait -ArgumentList '-NoProfile','-ExecutionPolicy','Bypass','-File',"`"$PSScriptRoot\choisir-bios-jeu.ps1`"",'-Manquants'
  $bios = Set-KitBios -InstallDir $InstallDir -SansQuestion
  $iso  = Set-KitIso  -InstallDir $InstallDir -SansQuestion
  if (-not $bios -or -not $iso) { Show-Message "Il manque encore le BIOS ou le jeu. Le jeu ne peut pas démarrer.`nConsultez le guide README du kit." 'Warning'; exit 1 }
}

# Active ou désactive les triches juste avant le lancement
$gs = "$p\gamesettings\SLUS-21503_6FB69282.ini"
if (Test-Path $gs) { Set-IniValue $gs 'EmuCore' 'EnableCheats' $(if ($Mode -eq 'Triche') { 'true' } else { 'false' }) }

Start-Process $exe -ArgumentList '--', "`"$iso`"" -WorkingDirectory $p
