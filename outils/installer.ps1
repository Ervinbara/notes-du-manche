# Notes du manche : installation Windows en un clic.
# Crée les raccourcis (Bureau et menu Démarrer) puis ouvre l'app. Avec -Retirer, enlève les raccourcis.
param([switch]$Retirer)

$racine = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$raccourcis = @(
  (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Notes du manche.lnk'),
  (Join-Path ([Environment]::GetFolderPath('Programs')) 'Notes du manche.lnk')
)

if ($Retirer) {
  $raccourcis | Where-Object { Test-Path $_ } | ForEach-Object { Remove-Item $_ -Force; Write-Host "Retiré : $_" }
  # Rappels programmés, nom des notifications et lien « notesdumanche: »
  Get-ScheduledTask -TaskPath '\Notes du manche\' -ErrorAction SilentlyContinue | Unregister-ScheduledTask -Confirm:$false -ErrorAction SilentlyContinue
  Remove-Item 'HKCU:\Software\Classes\AppUserModelId\NotesDuManche', 'HKCU:\Software\Classes\notesdumanche' -Recurse -Force -ErrorAction SilentlyContinue
  Write-Host 'Rappels retirés.'
  Write-Host "`nLes raccourcis sont retirés. Pour tout enlever, supprime aussi le dossier :`n$racine"
  Read-Host "`nAppuie sur Entrée pour fermer" | Out-Null
  exit
}

# Fichiers téléchargés depuis Internet : Windows les bloque parfois, on les débloque.
Get-ChildItem -LiteralPath $racine -Recurse -File | Unblock-File -ErrorAction SilentlyContinue

$ws = New-Object -ComObject WScript.Shell
foreach ($p in $raccourcis) {
  $l = $ws.CreateShortcut($p)
  $l.TargetPath = "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe"
  $l.Arguments = '-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "' + (Join-Path $racine 'outils\serveur.ps1') + '"'
  $l.WorkingDirectory = $racine
  $l.WindowStyle = 7
  $l.IconLocation = (Join-Path $racine 'icones\icone.ico') + ',0'
  $l.Description = 'Notes du manche : apprendre le manche de la guitare'
  $l.Save()
  Write-Host "Raccourci créé : $p"
}

Write-Host "`nC'est installé. L'app s'ouvre : la prochaine fois, clique sur « Notes du manche » sur ton Bureau ou dans le menu Démarrer."
# Arguments en une seule chaîne entre guillemets : le chemin peut contenir des espaces
Start-Process "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe" -WindowStyle Hidden -ArgumentList ('-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "' + (Join-Path $racine 'outils\serveur.ps1') + '"')
Start-Sleep -Seconds 4
