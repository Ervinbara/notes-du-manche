# Notes du manche : installation Windows en une commande.
#   irm https://raw.githubusercontent.com/Ervinbara/notes-du-manche/main/install.ps1 | iex
# Télécharge l'app dans Documents\NotesDuManche, crée les raccourcis et l'ouvre.
$ErrorActionPreference = 'Stop'
$depot = 'Ervinbara/notes-du-manche'
$dest = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'NotesDuManche'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$tete = @{ 'User-Agent' = 'notes-du-manche' }
Write-Host 'Téléchargement de Notes du manche...'
$r = Invoke-WebRequest -UseBasicParsing -Headers ($tete + @{ Accept = 'application/vnd.github.sha' }) "https://api.github.com/repos/$depot/commits/HEAD"
$sha = if ($r.Content -is [byte[]]) { [Text.Encoding]::ASCII.GetString($r.Content).Trim() } else { "$($r.Content)".Trim() }
$tmp = Join-Path $env:TEMP ('notes-du-manche-' + [guid]::NewGuid())
New-Item -ItemType Directory $tmp | Out-Null
try {
  Invoke-WebRequest -UseBasicParsing -Headers $tete "https://codeload.github.com/$depot/zip/$sha" -OutFile "$tmp\app.zip"
  Expand-Archive "$tmp\app.zip" "$tmp\x"
  $src = (Get-ChildItem "$tmp\x" -Directory | Select-Object -First 1).FullName
  Get-ChildItem -LiteralPath $src -Recurse -File | ForEach-Object {
    $rel = $_.FullName.Substring($src.Length + 1)
    if ($rel -like 'imports\*' -and $rel -ne 'imports\LISEZMOI.md') { return }
    $d = Join-Path $dest $rel
    New-Item -ItemType Directory -Force (Split-Path $d) | Out-Null
    Copy-Item -LiteralPath $_.FullName $d -Force
  }
  Set-Content -LiteralPath (Join-Path $dest 'outils\.version') $sha
} finally { Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue }
Write-Host "Installé dans $dest"
& (Join-Path $dest 'outils\installer.ps1')
