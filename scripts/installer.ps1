# =====================================================================
#  GOD HAND PC KIT - Installateur automatique
#  Installe PCSX2 (source officielle), le configure, ajoute les triches,
#  la configuration manette et les raccourcis sur le Bureau.
#  Ce kit ne contient NI le jeu NI le BIOS : vous fournissez les vôtres.
# =====================================================================
param(
  [string]$InstallDir   = "$env:LOCALAPPDATA\Programs\GodHandKit",
  [string]$BiosPath,              # optionnel : chemin d'un BIOS PS2 (sinon une fenêtre le demande)
  [string]$IsoPath,               # optionnel : chemin du jeu (sinon une fenêtre le demande)
  [string]$Pcsx2Archive,          # optionnel : archive PCSX2 .7z déjà téléchargée (installation hors ligne)
  [switch]$NoShortcuts,           # tests : ne crée pas les raccourcis
  [switch]$NoPrompt               # tests : ne pose aucune question
)

$ErrorActionPreference = 'Stop'
$ProgressPreference    = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$Kit      = Split-Path -Parent $PSScriptRoot          # dossier du kit téléchargé
$Pcsx2Dir = Join-Path $InstallDir 'PCSX2'
$KitDir   = Join-Path $InstallDir 'kit'
$Serial   = 'SLUS-21503'; $Crc = '6FB69282'
$Pcsx2Fallback = 'https://github.com/PCSX2/pcsx2/releases/download/v2.8.2/pcsx2-v2.8.2-windows-x64-Qt.7z'

try { $Host.UI.RawUI.WindowTitle = 'God Hand PC Kit - Installation' } catch {}
function Write-Etape($n, $t) { Write-Host ""; Write-Host "[$n/7] $t" -ForegroundColor Cyan }
function Write-Ok($t)   { Write-Host "  OK  $t" -ForegroundColor Green }
function Write-Info($t) { Write-Host "      $t" }
function Write-Avert($t){ Write-Host "  !   $t" -ForegroundColor Yellow }
function Stop-Kit($t)   { Write-Host ""; Write-Host "ERREUR : $t" -ForegroundColor Red; if (-not $NoPrompt) { Read-Host "Appuyez sur Entrée pour fermer" }; exit 1 }

. (Join-Path $PSScriptRoot 'commun.ps1')

Clear-Host
Write-Host "=============================================================" -ForegroundColor Yellow
Write-Host "                 GOD HAND PC KIT - INSTALLATION"                -ForegroundColor Yellow
Write-Host "=============================================================" -ForegroundColor Yellow
Write-Host "Ce kit installe et configure l'émulateur PCSX2 pour God Hand."
Write-Host "Il ne contient ni le jeu ni le BIOS : vous utilisez les vôtres."
Write-Host "Dossier d'installation : $InstallDir"

# ---------------------------------------------------------------------
Write-Etape 1 "Vérification du PC"
if (-not [Environment]::Is64BitOperatingSystem) { Stop-Kit "Windows 64 bits est obligatoire (PCSX2 n'existe plus en 32 bits)." }
$os = [Environment]::OSVersion.Version
if ($os.Major -lt 10) { Stop-Kit "Windows 10 ou 11 est obligatoire." }
$ram = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB, 1)
$cpu = (Get-CimInstance Win32_Processor | Select-Object -First 1).Name.Trim()
$gpu = (Get-CimInstance Win32_VideoController | Select-Object -Expand Name) -join ', '
Write-Info "Processeur : $cpu"
Write-Info "Carte graphique : $gpu"
Write-Info "Mémoire : $ram Go"
if ($ram -lt 4) { Write-Avert "Moins de 4 Go de mémoire : le jeu risque de ramer." } else { Write-Ok "Configuration suffisante pour God Hand." }
$libre = (Get-PSDrive ($InstallDir.Substring(0,1))).Free
if ($libre -lt 1GB) { Stop-Kit "Il faut au moins 1 Go d'espace libre." }

# ---------------------------------------------------------------------
Write-Etape 2 "Téléchargement de PCSX2 (site officiel github.com/PCSX2)"
if (Get-Process pcsx2-qt -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$Pcsx2Dir\*" }) { Stop-Kit "PCSX2 (celui du kit) est ouvert. Fermez-le puis relancez l'installation." }
$tmp = Join-Path $env:TEMP ("godhandkit-" + [guid]::NewGuid().ToString('N').Substring(0,8))
New-Item -ItemType Directory -Force $tmp | Out-Null
try {
  if ($Pcsx2Archive) { $archive = $Pcsx2Archive; Write-Info "Archive locale utilisée : $archive" }
  else {
    $url = $null
    try {
      $rel = Invoke-RestMethod 'https://api.github.com/repos/PCSX2/pcsx2/releases/latest' -Headers @{ 'User-Agent' = 'GodHandPCKit' }
      $url = ($rel.assets | Where-Object { $_.name -match 'windows-x64-Qt\.7z$' } | Select-Object -First 1).browser_download_url
      Write-Info "Dernière version stable : $($rel.tag_name)"
    } catch { Write-Avert "Impossible de lire la dernière version, utilisation de la v2.8.2." }
    if (-not $url) { $url = $Pcsx2Fallback }
    $archive = Join-Path $tmp 'pcsx2.7z'
    Write-Info "Téléchargement (environ 25 Mo)..."
    Invoke-WebRequest $url -OutFile $archive -UseBasicParsing
  }
  Write-Ok "PCSX2 téléchargé."

  # Outil d'extraction : 7-Zip s'il est installé, sinon 7zr.exe officiel (7-zip.org, 600 Ko)
  $7z = @("$env:ProgramFiles\7-Zip\7z.exe", "${env:ProgramFiles(x86)}\7-Zip\7z.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
  if (-not $7z) {
    $7z = Join-Path $tmp '7zr.exe'
    Write-Info "Téléchargement de l'extracteur officiel 7-Zip (7zr.exe)..."
    Invoke-WebRequest 'https://www.7-zip.org/a/7zr.exe' -OutFile $7z -UseBasicParsing
  }

# ---------------------------------------------------------------------
  Write-Etape 3 "Installation de PCSX2"
  $ext = Join-Path $tmp 'pcsx2'
  & $7z x $archive "-o$ext" -y | Out-Null
  if (-not (Test-Path "$ext\pcsx2-qt.exe")) {
    $sub = Get-ChildItem $ext -Recurse -Filter 'pcsx2-qt.exe' | Select-Object -First 1
    if (-not $sub) { Stop-Kit "Archive PCSX2 invalide." }
    $ext = $sub.DirectoryName
  }
  New-Item -ItemType Directory -Force $Pcsx2Dir | Out-Null
  # Mise à jour : on remplace le programme, on garde sauvegardes et réglages
  Copy-Item "$ext\*" $Pcsx2Dir -Recurse -Force
  Set-Content "$Pcsx2Dir\portable.txt" '' -Encoding ascii
  foreach ($d in 'bios','cheats','gamesettings','inis','memcards','sstates') { New-Item -ItemType Directory -Force (Join-Path $Pcsx2Dir $d) | Out-Null }
  Write-Ok "PCSX2 installé (version portable) dans $Pcsx2Dir"
} finally { Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue }

# ---------------------------------------------------------------------
Write-Etape 4 "Copie des scripts, triches et réglages"
New-Item -ItemType Directory -Force $KitDir | Out-Null
Copy-Item "$Kit\scripts\*.ps1" $KitDir -Force
Copy-Item "$Kit\config\cheats\*" "$Pcsx2Dir\cheats" -Force
# Réglages par jeu : on ne les écrase pas s'ils existent (vos choix de triches sont gardés)
foreach ($f in Get-ChildItem "$Kit\config\gamesettings") { $dst = Join-Path "$Pcsx2Dir\gamesettings" $f.Name; if (-not (Test-Path $dst)) { Copy-Item $f.FullName $dst } }
$cfg = Get-KitConfig $InstallDir
Write-Ok "Triches installées : vie, orbes, or et tension infinis (mode Triche)."

# ---------------------------------------------------------------------
Write-Etape 5 "Votre BIOS PS2"
$bios = Set-KitBios -InstallDir $InstallDir -Chemin $BiosPath -SansQuestion:$NoPrompt
if ($bios) { Write-Ok "BIOS installé : $bios" } else { Write-Avert "Pas de BIOS pour l'instant. Il sera demandé au premier lancement du jeu." }

# ---------------------------------------------------------------------
Write-Etape 6 "Votre jeu God Hand"
$iso = Set-KitIso -InstallDir $InstallDir -Chemin $IsoPath -SansQuestion:$NoPrompt
if ($iso) { Write-Ok "Jeu enregistré : $iso" } else { Write-Avert "Pas de jeu pour l'instant. Il sera demandé au premier lancement." }

# Configuration principale de PCSX2 (créée une seule fois, puis conservée)
$ini = "$Pcsx2Dir\inis\PCSX2.ini"
if (-not (Test-Path $ini)) {
  $modele = [IO.File]::ReadAllText("$Kit\config\PCSX2.ini")
  $dossierJeu = if ($iso) { Split-Path -Parent $iso } else { '' }
  $modele = $modele.Replace('{{BIOS}}', $(if ($bios) { $bios } else { '' })).Replace('{{GAMEDIR}}', $dossierJeu)
  [IO.File]::WriteAllText($ini, $modele, (New-Object Text.UTF8Encoding $false))
  Write-Ok "Réglages PCSX2 créés (graphismes automatiques, manette et clavier prêts)."
} else {
  Update-KitIni -InstallDir $InstallDir
  Write-Ok "Réglages PCSX2 existants conservés."
}

# ---------------------------------------------------------------------
Write-Etape 7 "Raccourcis sur le Bureau"
if (-not $NoShortcuts) {
  $ws = New-Object -ComObject WScript.Shell
  $bureau = [Environment]::GetFolderPath('Desktop')
  $ps = "$env:windir\System32\WindowsPowerShell\v1.0\powershell.exe"
  $icone = "$Pcsx2Dir\pcsx2-qt.exe,0"
  $liste = @(
    @{ Nom = 'God Hand - Normal (vrai défi)'; Args = "-WindowStyle Hidden -File `"$KitDir\lancer-godhand.ps1`" -Mode Normal"; Style = 7 }
    @{ Nom = 'God Hand - Triche (infini)';    Args = "-WindowStyle Hidden -File `"$KitDir\lancer-godhand.ps1`" -Mode Triche"; Style = 7 }
    @{ Nom = 'God Hand - Configurer la manette'; Args = "-File `"$KitDir\configurer-manette.ps1`""; Style = 1 }
  )
  foreach ($r in $liste) {
    $l = $ws.CreateShortcut("$bureau\$($r.Nom).lnk")
    $l.TargetPath = $ps; $l.Arguments = "-NoProfile -ExecutionPolicy Bypass " + $r.Args
    $l.IconLocation = $icone; $l.WindowStyle = $r.Style; $l.WorkingDirectory = $KitDir; $l.Save()
    Write-Ok $r.Nom
  }
  # Désinstallation depuis le menu Démarrer
  $menu = Join-Path ([Environment]::GetFolderPath('Programs')) 'God Hand PC Kit'
  New-Item -ItemType Directory -Force $menu | Out-Null
  $l = $ws.CreateShortcut("$menu\Désinstaller God Hand PC Kit.lnk")
  $l.TargetPath = $ps; $l.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$KitDir\desinstaller.ps1`""; $l.Save()
  $l = $ws.CreateShortcut("$menu\Changer de BIOS ou de jeu.lnk")
  $l.TargetPath = $ps; $l.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$KitDir\choisir-bios-jeu.ps1`""; $l.IconLocation = $icone; $l.Save()
  $l = $ws.CreateShortcut("$menu\PCSX2.lnk"); $l.TargetPath = "$Pcsx2Dir\pcsx2-qt.exe"; $l.WorkingDirectory = $Pcsx2Dir; $l.Save()
  Write-Ok "Menu Démarrer : God Hand PC Kit (changer de BIOS/jeu, PCSX2, désinstaller)"
} else { Write-Info "(raccourcis non créés : mode test)" }

Write-Host ""
Write-Host "=============================================================" -ForegroundColor Green
Write-Host "  INSTALLATION TERMINÉE !" -ForegroundColor Green
Write-Host "=============================================================" -ForegroundColor Green
Write-Host "  Sur le Bureau :"
Write-Host "   - God Hand - Normal (vrai défi)    : le jeu original"
Write-Host "   - God Hand - Triche (infini)       : vie, orbes, or infinis"
Write-Host "   - God Hand - Configurer la manette : à lancer quand vous branchez une manette"
Write-Host ""
Write-Host "  Clavier : flèches/WASD = bouger, K=X  L=O  J=Carré  I=Triangle, Entrée=Start, Échap=menu"
if (-not $NoPrompt) {
  $r = Read-Host "Configurer la manette maintenant ? (O/N)"
  if ($r -match '^[oOyY]') { & "$KitDir\configurer-manette.ps1" -InstallDir $InstallDir }
}
