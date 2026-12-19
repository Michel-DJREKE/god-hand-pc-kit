# Configure automatiquement la manette dans PCSX2 selon le modèle branché.
# Fonctionne avec les manettes Xbox, PlayStation (DualShock 3/4, DualSense),
# Nintendo Switch Pro, 8BitDo et la plupart des manettes USB.
# Option -Test : vérifie tout sans rien modifier.
param([switch]$Test, [string]$InstallDir = (Split-Path -Parent $PSScriptRoot))

$ErrorActionPreference = 'Stop'
try { $Host.UI.RawUI.WindowTitle = 'God Hand PC Kit - Manette' } catch {}
$p   = Join-Path $InstallDir 'PCSX2'
$ini = "$p\inis\PCSX2.ini"
function Write-Etape($t) { Write-Host ""; Write-Host "==> $t" -ForegroundColor Cyan }
function Stop-Script($t) { Write-Host ""; Write-Host $t -ForegroundColor Red; if (-not $Test) { Read-Host "Appuyez sur Entrée pour fermer" }; exit 1 }

Write-Host "=============================================" -ForegroundColor Yellow
Write-Host "      God Hand PC Kit : configuration manette"  -ForegroundColor Yellow
Write-Host "=============================================" -ForegroundColor Yellow
if (-not (Test-Path $ini)) { Stop-Script "PCSX2 n'est pas installé ou pas encore configuré ($ini). Lancez d'abord Installer.bat." }

# ---------------------------------------------------------------------
# 1. Détection du modèle de manette
Write-Etape "Recherche de la manette..."
Add-Type -Namespace GHK -Name X -MemberDefinition @'
[StructLayout(LayoutKind.Sequential)] public struct ST { public uint p; public ushort b; public byte lt; public byte rt; public short lx; public short ly; public short rx; public short ry; }
[DllImport("xinput1_4.dll")] public static extern uint XInputGetState(uint i, out ST s);
'@
$xinput = $false
for ($i = 0; $i -lt 4; $i++) { $s = New-Object GHK.X+ST; if ([GHK.X]::XInputGetState($i, [ref]$s) -eq 0) { $xinput = $true } }
$hid = @(Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -match 'VID_([0-9A-F]{4})&PID_([0-9A-F]{4})' })
function Find-Vid($vid, $prod) { $hid | Where-Object { $_.InstanceId -match "VID_$vid" -and (-not $prod -or $_.InstanceId -match "PID_($prod)") } | Select-Object -First 1 }

$modele = $null; $conseil = $null; $sony = $false
if     (Find-Vid '054C' '0268')           { $modele = 'Sony DualShock 3 (PS3)'; $sony = $true
                                            $conseil = "La DualShock 3 a besoin du pilote gratuit DsHidMini (github.com/nefarius/DsHidMini), réglé en mode XInput ou SDL. Utilisez un câble qui transmet les données." }
elseif (Find-Vid '054C' '05C4|09CC|0BA0') { $modele = 'Sony DualShock 4 (PS4)'; $sony = $true }
elseif (Find-Vid '054C' '0CE6|0DF2')      { $modele = 'Sony DualSense (PS5)';   $sony = $true }
elseif (Find-Vid '054C')                  { $modele = 'Manette Sony PlayStation'; $sony = $true }
elseif (Find-Vid '057E')                  { $modele = 'Nintendo Switch Pro'; $conseil = "Sur une manette Nintendo, A et B sont inversés par rapport à Xbox : la disposition suit la position des boutons (bas = Croix)." }
elseif (Find-Vid '2DC8')                  { $modele = '8BitDo' }
elseif ($xinput -or (Find-Vid '045E'))    { $modele = 'Xbox / compatible XInput' }
else {
  $generique = Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object { $_.FriendlyName -match 'game|jeu|controller|manette|gamepad|joystick' -and $_.FriendlyName -notmatch 'Synthetic|Bluetooth|Root|Host' } | Select-Object -First 1
  if ($generique) { $modele = "Manette USB générique ($($generique.FriendlyName))"; $conseil = "Si certaines touches sont mal placées, choisissez « Personnaliser » ci-dessous." }
}
if ($modele) { Write-Host "Manette détectée : $modele" -ForegroundColor Green } else {
  Write-Host "Aucune manette détectée." -ForegroundColor Yellow
  Write-Host "Vérifiez le câble (il doit transmettre les données, pas seulement charger) et appuyez sur le bouton central."
  if (-not $Test -and (Read-Host "Continuer quand même ? (O/N)") -notmatch '^[oOyY]') { exit 0 }
}
if ($conseil) { Write-Host "Conseil : $conseil" -ForegroundColor DarkYellow }

# ---------------------------------------------------------------------
# 2. Disposition (les noms SDL sont les mêmes pour toutes les manettes : SDL s'adapte au modèle)
$map = [ordered]@{
  Up='DPadUp'; Right='DPadRight'; Down='DPadDown'; Left='DPadLeft'
  Triangle='FaceNorth'; Circle='FaceEast'; Cross='FaceSouth'; Square='FaceWest'
  Select='Back'; Start='Start'
  L1='LeftShoulder'; R1='RightShoulder'; L2='+LeftTrigger'; R2='+RightTrigger'
  L3='LeftStick'; R3='RightStick'
  LUp='-LeftY'; LRight='+LeftX'; LDown='+LeftY'; LLeft='-LeftX'
  RUp='-RightY'; RRight='+RightX'; RDown='+RightY'; RLeft='-RightX'
  Analog='Guide'; LargeMotor='LargeMotor'; SmallMotor='SmallMotor'
}
$nomsPS2 = [ordered]@{ Triangle='Triangle'; Circle='Rond'; Cross='Croix'; Square='Carré'; L1='L1'; R1='R1'; L2='L2'; R2='R2'; Start='Start'; Select='Select'; L3='L3 (clic stick gauche)'; R3='R3 (clic stick droit)'; Up='Croix directionnelle haut'; Down='Croix directionnelle bas'; Left='Croix directionnelle gauche'; Right='Croix directionnelle droite' }
$boutons = @(
  ,@('FaceSouth',     $(if ($sony) {'Croix (bas)'} else {'A (bas)'}))
  ,@('FaceEast',      $(if ($sony) {'Rond (droite)'} else {'B (droite)'}))
  ,@('FaceWest',      $(if ($sony) {'Carré (gauche)'} else {'X (gauche)'}))
  ,@('FaceNorth',     $(if ($sony) {'Triangle (haut)'} else {'Y (haut)'}))
  ,@('LeftShoulder',  $(if ($sony) {'L1'} else {'LB'}))
  ,@('RightShoulder', $(if ($sony) {'R1'} else {'RB'}))
  ,@('+LeftTrigger',  $(if ($sony) {'L2'} else {'LT'}))
  ,@('+RightTrigger', $(if ($sony) {'R2'} else {'RT'}))
  ,@('DPadUp','Croix directionnelle haut'); ,@('DPadDown','Croix directionnelle bas')
  ,@('DPadLeft','Croix directionnelle gauche'); ,@('DPadRight','Croix directionnelle droite')
  ,@('Start','Start / Options / Menu'); ,@('Back','Select / Share / Vue')
  ,@('LeftStick','Clic stick gauche'); ,@('RightStick','Clic stick droit'); ,@('Guide','Bouton central (PS / Xbox)')
)

Write-Etape "Choix de la disposition"
Write-Host "  1. Disposition standard (recommandée) : chaque bouton à sa place PS2"
Write-Host "  2. Personnaliser : déplacer des boutons (utile si une touche de votre manette est cassée)"
$choix = if ($Test) { '1' } else { Read-Host "Votre choix (1 ou 2, Entrée = 1)" }
if ($choix -eq '2') {
  while ($true) {
    Write-Host ""
    Write-Host "Bouton PS2 à déplacer :" -ForegroundColor Cyan
    $k = @($nomsPS2.Keys); for ($i = 0; $i -lt $k.Count; $i++) {
      $actuel = ($boutons | Where-Object { $_[0] -eq $map[$k[$i]] } | ForEach-Object { $_[1] }) -join ''
      Write-Host ("  {0,2}. {1,-28} -> {2}" -f ($i+1), $nomsPS2[$k[$i]], $actuel) }
    $r = Read-Host "Numéro (Entrée = terminé)"
    if (-not $r) { break }
    if ($r -notmatch '^\d+$' -or [int]$r -lt 1 -or [int]$r -gt $k.Count) { continue }
    $cible = $k[[int]$r - 1]
    Write-Host "Sur quel bouton de VOTRE manette mettre « $($nomsPS2[$cible]) » ?" -ForegroundColor Cyan
    for ($i = 0; $i -lt $boutons.Count; $i++) { Write-Host ("  {0,2}. {1}" -f ($i+1), $boutons[$i][1]) }
    $b = Read-Host "Numéro"
    if ($b -match '^\d+$' -and [int]$b -ge 1 -and [int]$b -le $boutons.Count) {
      $map[$cible] = $boutons[[int]$b - 1][0]
      Write-Host ("  {0} -> {1}" -f $nomsPS2[$cible], $boutons[[int]$b - 1][1]) -ForegroundColor Green
    }
  }
}

# ---------------------------------------------------------------------
# 3. PCSX2 doit être fermé (sinon il écraserait le réglage)
if (Get-Process pcsx2-qt -ErrorAction SilentlyContinue) {
  if ($Test) { Write-Host "PCSX2 est ouvert (mode test : rien n'est modifié)." }
  else { Write-Host "PCSX2 est ouvert : sauvegardez votre partie et fermez-le. J'attends..." -ForegroundColor Yellow
         while (Get-Process pcsx2-qt -ErrorAction SilentlyContinue) { Start-Sleep 2 }; Start-Sleep 2 }
}

# 4. Écriture : on remplace les lignes manette de [Pad1], le clavier est conservé
$out = New-Object System.Collections.Generic.List[string]; $sec = ''; $trouve = $false
function Add-Pad { foreach ($k in $map.Keys) { $out.Add("$k = SDL-0/$($map[$k])") } }
foreach ($l in [IO.File]::ReadAllLines($ini)) {
  if ($l -match '^\[(.+)\]') { if ($sec -eq 'Pad1') { Add-Pad }; $sec = $Matches[1]; if ($sec -eq 'Pad1') { $trouve = $true } }
  if ($sec -eq 'Pad1' -and $l -match '^\w+\s*=\s*SDL-') { continue }
  $out.Add($l)
}
if ($sec -eq 'Pad1') { Add-Pad }
if (-not $trouve) { $out.Add(''); $out.Add('[Pad1]'); $out.Add('Type = DualShock2'); Add-Pad }

if ($Test) { Write-Host ""; Write-Host "MODE TEST : configuration valide, rien n'a été modifié." -ForegroundColor Green; exit 0 }
Copy-Item $ini "$ini.bak" -Force
[IO.File]::WriteAllLines($ini, $out, (New-Object Text.UTF8Encoding $false))
Write-Host ""
Write-Host "Manette configurée ! (ancienne configuration : PCSX2.ini.bak)" -ForegroundColor Green
Write-Host "Le clavier fonctionne toujours en secours."
Read-Host "Appuyez sur Entrée pour fermer"
