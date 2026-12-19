# Fonctions communes du God Hand PC Kit (chargées par les autres scripts)

function Get-KitConfig($InstallDir) {
  $f = Join-Path $InstallDir 'kit\config.json'
  if (Test-Path $f) { try { return Get-Content $f -Raw | ConvertFrom-Json } catch {} }
  return [pscustomobject]@{ IsoPath = '' }
}
function Save-KitConfig($InstallDir, $Cfg) {
  $d = Join-Path $InstallDir 'kit'; New-Item -ItemType Directory -Force $d | Out-Null
  [IO.File]::WriteAllText((Join-Path $d 'config.json'), ($Cfg | ConvertTo-Json), (New-Object Text.UTF8Encoding $false))
}

# Modifie une valeur dans un fichier .ini en respectant les sections (sans toucher au reste)
function Set-IniValue($Path, $Section, $Key, $Value) {
  if (-not (Test-Path $Path)) { return }
  $out = New-Object System.Collections.Generic.List[string]
  $sec = ''; $fait = $false; $secVue = $false
  foreach ($l in [IO.File]::ReadAllLines($Path)) {
    if ($l -cmatch '^\[(.+)\]\s*$') {
      if ($sec -ceq $Section -and -not $fait) { $out.Add("$Key = $Value"); $fait = $true }
      $sec = $Matches[1]; if ($sec -ceq $Section) { $secVue = $true }
    }
    elseif ($sec -ceq $Section -and $l -cmatch "^\s*$([regex]::Escape($Key))\s*=") { if (-not $fait) { $out.Add("$Key = $Value"); $fait = $true }; continue }
    $out.Add($l)
  }
  if (-not $fait) { if (-not $secVue) { $out.Add(''); $out.Add("[$Section]") }; $out.Add("$Key = $Value") }
  [IO.File]::WriteAllLines($Path, $out, (New-Object Text.UTF8Encoding $false))
}

function Select-Fichier($Titre, $Filtre) {
  Add-Type -AssemblyName System.Windows.Forms
  $d = New-Object System.Windows.Forms.OpenFileDialog
  $d.Title = $Titre; $d.Filter = $Filtre; $d.InitialDirectory = [Environment]::GetFolderPath('UserProfile')
  $owner = New-Object System.Windows.Forms.Form -Property @{ TopMost = $true }
  $r = $d.ShowDialog($owner); $owner.Dispose()
  if ($r -eq 'OK') { return $d.FileName } else { return $null }
}

# Recherche l'identifiant du jeu dans l'image disque (ISO non compressée uniquement)
function Get-IsoSerial($Path) {
  if ($Path -notmatch '\.(iso|bin|img)$') { return $null }
  try {
    $fs = [IO.File]::OpenRead($Path); $buf = New-Object byte[] (32MB)
    $n = $fs.Read($buf, 0, $buf.Length); $fs.Close()
    $txt = [Text.Encoding]::ASCII.GetString($buf, 0, $n)
    $m = [regex]::Match($txt, 'BOOT2\s*=\s*cdrom0:\\([A-Z]{4})_(\d{3})\.(\d{2})')
    if ($m.Success) { return "$($m.Groups[1].Value)-$($m.Groups[2].Value)$($m.Groups[3].Value)" }
  } catch {}
  return $null
}

function Update-KitIni($InstallDir) {
  $p = Join-Path $InstallDir 'PCSX2'; $ini = "$p\inis\PCSX2.ini"
  if (-not (Test-Path $ini)) { return }
  $bios = Get-ChildItem "$p\bios" -File -ErrorAction SilentlyContinue | Where-Object Length -ge 4MB | Select-Object -First 1
  if ($bios) { Set-IniValue $ini 'Filenames' 'BIOS' $bios.Name }
  $cfg = Get-KitConfig $InstallDir
  if ($cfg.IsoPath) { Set-IniValue $ini 'GameList' 'RecursivePaths' (Split-Path -Parent $cfg.IsoPath) }
  Set-IniValue $ini 'UI' 'SetupWizardIncomplete' 'false'
}

# BIOS : copie le fichier choisi dans PCSX2\bios. Renvoie le nom du BIOS ou $null.
function Set-KitBios {
  param($InstallDir, $Chemin, [switch]$SansQuestion, [switch]$Forcer)
  $dest = Join-Path $InstallDir 'PCSX2\bios'; New-Item -ItemType Directory -Force $dest | Out-Null
  $existant = Get-ChildItem $dest -File -ErrorAction SilentlyContinue | Where-Object Length -ge 4MB | Select-Object -First 1
  if (-not $Chemin -and $existant -and -not $Forcer) { return $existant.Name }
  while (-not $Chemin) {
    if ($SansQuestion) { return $null }
    Write-Host ""
    Write-Host "  Choisissez votre fichier BIOS PS2 (souvent nommé SCPHxxxxx.bin, environ 4 Mo)." -ForegroundColor Yellow
    Write-Host "  Il s'extrait de votre propre console PS2 (voir le guide README)."
    $Chemin = Select-Fichier 'Choisissez votre BIOS PS2' 'BIOS PS2 (*.bin;*.rom0;*.BIN)|*.bin;*.rom0;*.BIN|Tous les fichiers (*.*)|*.*'
    if (-not $Chemin) { if ((Read-Host "  Aucun fichier choisi. Réessayer ? (O/N)") -notmatch '^[oOyY]') { return $null } }
  }
  if (-not (Test-Path $Chemin)) { Write-Host "  Fichier introuvable : $Chemin" -ForegroundColor Red; return $null }
  $f = Get-Item $Chemin
  if ($f.Extension -match '\.zip$') { Write-Host "  C'est une archive .zip : extrayez-la d'abord, puis choisissez le fichier .bin." -ForegroundColor Red; return $null }
  if ($f.Length -lt 4MB -or $f.Length -gt 16MB) { Write-Host "  Ce fichier ne ressemble pas à un BIOS PS2 (taille $([math]::Round($f.Length/1MB,1)) Mo, attendu environ 4 Mo)." -ForegroundColor Red; return $null }
  Copy-Item $f.FullName (Join-Path $dest $f.Name) -Force
  Update-KitIni $InstallDir
  return $f.Name
}

# Jeu : enregistre le chemin de l'image disque (elle n'est pas copiée). Renvoie le chemin ou $null.
function Set-KitIso {
  param($InstallDir, $Chemin, [switch]$SansQuestion, [switch]$Forcer)
  $cfg = Get-KitConfig $InstallDir
  if (-not $Chemin -and $cfg.IsoPath -and (Test-Path $cfg.IsoPath) -and -not $Forcer) { return $cfg.IsoPath }
  while (-not $Chemin) {
    if ($SansQuestion) { return $null }
    Write-Host ""
    Write-Host "  Choisissez votre image du jeu God Hand (.iso, .chd, .cso...)." -ForegroundColor Yellow
    Write-Host "  Elle se crée à partir de votre propre disque (voir le guide README)."
    $Chemin = Select-Fichier 'Choisissez votre jeu God Hand' 'Image PS2 (*.iso;*.chd;*.cso;*.zso;*.bin;*.gz)|*.iso;*.chd;*.cso;*.zso;*.bin;*.gz|Tous les fichiers (*.*)|*.*'
    if (-not $Chemin) { if ((Read-Host "  Aucun fichier choisi. Réessayer ? (O/N)") -notmatch '^[oOyY]') { return $null } }
  }
  if (-not (Test-Path $Chemin)) { Write-Host "  Fichier introuvable : $Chemin" -ForegroundColor Red; return $null }
  $f = Get-Item $Chemin
  if ($f.Extension -match '\.(zip|rar|7z)$') { Write-Host "  C'est une archive : extrayez-la d'abord, puis choisissez le fichier .iso." -ForegroundColor Red; return $null }
  $serie = Get-IsoSerial $f.FullName
  if ($serie -eq 'SLUS-21503') { Write-Host "  Version reconnue : God Hand USA (SLUS-21503). Les triches sont compatibles." -ForegroundColor Green }
  elseif ($serie) { Write-Host "  Attention : ce disque est $serie, pas la version USA SLUS-21503. Le jeu marchera, mais les triches non." -ForegroundColor Yellow }
  else { Write-Host "  (Version non vérifiable pour ce format ; les triches ne marchent qu'avec la version USA SLUS-21503.)" }
  $cfg | Add-Member IsoPath $f.FullName -Force
  Save-KitConfig $InstallDir $cfg
  Update-KitIni $InstallDir
  return $f.FullName
}
