# Notes du manche : petit serveur local pour Windows (aucune installation nécessaire).
# Il sert le dossier de l'app sur http://localhost:4790/, ouvre l'app dans sa propre fenêtre,
# puis s'arrête tout seul quelques minutes après la fermeture de l'app.
param([int]$Port = 4790, [switch]$SansNavigateur, [string]$Rappel = '')

$racine = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
# Port personnel facultatif (outils\port.txt, jamais publié) : garde la même adresse, donc la même progression.
$fport = Join-Path $PSScriptRoot 'port.txt'
if (-not $PSBoundParameters.ContainsKey('Port') -and (Test-Path $fport)) { $lu = (Get-Content $fport -Raw).Trim(); if ($lu -match '^\d{4,5}$') { $Port = [int]$lu } }
$base = "http://localhost:$Port/"
$inactif = 180   # secondes sans nouvelle de l'app avant l'arrêt

# ---------- Rappels de séance ----------
# Commande qui ouvre l'app sans fenêtre de console (raccourcis, notification, tâches planifiées).
$cmdApp = '--headless powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "' + $PSCommandPath + '"'
$conhost = "$env:WINDIR\System32\conhost.exe"
$dossierTaches = '\Notes du manche\'

# Lancé par une tâche planifiée : affiche la notification puis s'arrête.
if ($Rappel) {
  $titre = switch ($Rappel) { 'matin' { 'Séance du matin' } 'apresmidi' { 'Séance de l''après-midi' } 'soir' { 'Séance du soir' } default { 'Ta séance de guitare' } }
  [void][Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]
  [void][Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime]
  $xml = @"
<toast activationType="protocol" launch="notesdumanche:ouvrir" scenario="reminder">
  <visual><binding template="ToastGeneric">
    <text>$titre</text>
    <text>C'est l'heure de prendre ta guitare : ton programme t'attend.</text>
  </binding></visual>
  <actions>
    <action content="Commencer" activationType="protocol" arguments="notesdumanche:ouvrir"/>
    <action content="Plus tard" activationType="system" arguments="dismiss"/>
  </actions>
</toast>
"@
  $doc = New-Object Windows.Data.Xml.Dom.XmlDocument
  $doc.LoadXml($xml)
  [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier('NotesDuManche').Show([Windows.UI.Notifications.ToastNotification]::new($doc))
  exit
}

# Nom et icône de l'app dans les notifications, et lien « notesdumanche: » qui ouvre l'app (bouton Commencer).
function Register-Notifications {
  $id = 'HKCU:\Software\Classes\AppUserModelId\NotesDuManche'
  New-Item -Path $id -Force | Out-Null
  Set-ItemProperty $id DisplayName 'Notes du manche'
  Set-ItemProperty $id IconUri (Join-Path $racine 'icones\icone-192.png')
  $proto = 'HKCU:\Software\Classes\notesdumanche'
  New-Item -Path "$proto\shell\open\command" -Force | Out-Null
  Set-ItemProperty $proto '(default)' 'URL:Notes du manche'
  Set-ItemProperty $proto 'URL Protocol' ''
  Set-ItemProperty "$proto\shell\open\command" '(default)' ('"' + $conhost + '" ' + $cmdApp)
}

# Programme (ou retire) les tâches planifiées de l'utilisateur : une par séance, tous les jours.
function Set-Rappels($cfg) {
  Get-ScheduledTask -TaskPath $dossierTaches -ErrorAction SilentlyContinue | Unregister-ScheduledTask -Confirm:$false -ErrorAction SilentlyContinue
  if (-not $cfg.on) { return }
  Register-Notifications
  $seances = @()
  if ($cfg.s) { $seances += , @('matin', $cfg.m); if ($cfg.a) { $seances += , @('apresmidi', $cfg.a) }; $seances += , @('soir', $cfg.s) } else { $seances += , @('seance', $cfg.m) }
  foreach ($s in $seances) {
    $action = New-ScheduledTaskAction -Execute $conhost -Argument ($cmdApp + ' -Rappel ' + $s[0]) -WorkingDirectory $racine
    $declencheur = New-ScheduledTaskTrigger -Daily -At $s[1]
    $reglages = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 5)
    $nom = switch ($s[0]) { 'matin' { 'Rappel du matin' } 'apresmidi' { 'Rappel de l''après-midi' } 'soir' { 'Rappel du soir' } default { 'Rappel de séance' } }
    Register-ScheduledTask -TaskPath $dossierTaches -TaskName $nom -Action $action -Trigger $declencheur -Settings $reglages -Description 'Notes du manche : rappel de ta séance de guitare. Se règle dans l''app, onglet Programme.' -Force | Out-Null
  }
}

function Test-Serveur {
  try { (Invoke-WebRequest -UseBasicParsing -TimeoutSec 2 ($base + '__ping')).Content -eq 'notes-du-manche' } catch { $false }
}

function Open-App([string]$url) {
  if ($SansNavigateur) { return }
  $chemins = @(
    "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
    "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe"
  )
  $nav = $chemins | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
  if ($nav) { Start-Process $nav "--app=$url" } else { Start-Process $url }
}

# Mise à jour automatique depuis GitHub (dépôt indiqué dans outils\depot.txt).
# Ignorée pour une copie git (là, c'est « git pull ») et sans connexion. Le dossier imports n'est jamais touché.
function Update-App {
  if (Test-Path (Join-Path $racine '.git')) { return }
  $f = Join-Path $racine 'outils\depot.txt'; if (-not (Test-Path $f)) { return }
  $depot = (Get-Content $f -Raw).Trim(); if ($depot -notmatch '^[\w.-]+/[\w.-]+$') { return }
  $tmp = Join-Path $env:TEMP ('notes-du-manche-maj-' + [guid]::NewGuid())
  try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $r = Invoke-WebRequest -UseBasicParsing -TimeoutSec 4 -Headers @{ Accept = 'application/vnd.github.sha'; 'User-Agent' = 'notes-du-manche' } "https://api.github.com/repos/$depot/commits/HEAD"
    $sha = if ($r.Content -is [byte[]]) { [Text.Encoding]::ASCII.GetString($r.Content).Trim() } else { "$($r.Content)".Trim() }
    if ($sha -notmatch '^[0-9a-f]{40}$') { return }
    $marque = Join-Path $racine 'outils\.version'
    if ((Test-Path $marque) -and ((Get-Content $marque -Raw).Trim() -eq $sha)) { return }
    New-Item -ItemType Directory $tmp | Out-Null
    Invoke-WebRequest -UseBasicParsing -TimeoutSec 60 -Headers @{ 'User-Agent' = 'notes-du-manche' } "https://codeload.github.com/$depot/zip/$sha" -OutFile "$tmp\maj.zip"
    Expand-Archive "$tmp\maj.zip" "$tmp\x"
    $src = (Get-ChildItem "$tmp\x" -Directory | Select-Object -First 1).FullName
    if (-not (Test-Path (Join-Path $src 'index.html'))) { return }
    Get-ChildItem -LiteralPath $src -Recurse -File | ForEach-Object {
      $rel = $_.FullName.Substring($src.Length + 1)
      if ($rel -like 'imports\*' -and $rel -ne 'imports\LISEZMOI.md') { return }
      $dst = Join-Path $racine $rel
      New-Item -ItemType Directory -Force (Split-Path $dst) | Out-Null
      Copy-Item -LiteralPath $_.FullName $dst -Force
    }
    Set-Content -LiteralPath $marque $sha
  } catch {} finally { Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue }
}

# Déjà lancé : on ouvre juste une fenêtre de plus.
if (Test-Serveur) { Open-App $base; exit }

Update-App
$ecoute = New-Object System.Net.HttpListener
$ecoute.Prefixes.Add($base)
try { $ecoute.Start() } catch {
  Add-Type -AssemblyName PresentationFramework
  [System.Windows.MessageBox]::Show("Le port $Port est déjà pris par un autre programme.`nL'app s'ouvre directement depuis le fichier : le dossier imports ne sera pas lu.", 'Notes du manche') | Out-Null
  Start-Process (Join-Path $racine 'index.html'); exit
}

$types = @{
  '.html' = 'text/html; charset=utf-8'; '.js' = 'text/javascript; charset=utf-8'; '.css' = 'text/css; charset=utf-8'
  '.json' = 'application/json'; '.webmanifest' = 'application/manifest+json'
  '.png' = 'image/png'; '.ico' = 'image/x-icon'; '.svg' = 'image/svg+xml'; '.jpg' = 'image/jpeg'
  '.musicxml' = 'application/xml'; '.xml' = 'application/xml'; '.mxl' = 'application/octet-stream'
  '.txt' = 'text/plain; charset=utf-8'; '.tab' = 'text/plain; charset=utf-8'; '.md' = 'text/plain; charset=utf-8'
}

function Send-Reponse($ctx, [int]$code, [byte[]]$octets, [string]$type) {
  $rep = $ctx.Response
  $rep.StatusCode = $code
  $rep.ContentType = $type
  $rep.Headers['Cache-Control'] = 'no-cache'
  $rep.ContentLength64 = $octets.Length
  if ($ctx.Request.HttpMethod -ne 'HEAD') { $rep.OutputStream.Write($octets, 0, $octets.Length) }
  $rep.Close()
}
function Send-Texte($ctx, [int]$code, [string]$texte, [string]$type = 'text/plain; charset=utf-8') {
  Send-Reponse $ctx $code ([Text.Encoding]::UTF8.GetBytes($texte)) $type
}

function Invoke-Requete($ctx) {
  $chemin = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath)
  if ($chemin -eq '/__ping') { Send-Texte $ctx 200 'notes-du-manche'; return }
  if ($chemin -eq '/__rappels') {
    # Réservé à l'app elle-même : en-tête X-NDM obligatoire (une autre page web ne peut pas l'envoyer ici).
    if ($ctx.Request.HttpMethod -ne 'POST' -or $ctx.Request.Headers['X-NDM'] -ne '1') { Send-Texte $ctx 403 'Interdit'; return }
    try {
      $corps = (New-Object IO.StreamReader($ctx.Request.InputStream, [Text.Encoding]::UTF8)).ReadToEnd() | ConvertFrom-Json
      $h = '^([01]\d|2[0-3]):[0-5]\d$'
      if ($corps.m -notmatch $h -or ($corps.s -and $corps.s -notmatch $h) -or ($corps.a -and $corps.a -notmatch $h)) { throw 'heure invalide' }
      Set-Rappels $corps
      Send-Texte $ctx 200 '{"ok":true}' 'application/json'
    } catch {
      $msg = ($_.Exception.Message -replace '["\\\r\n]', ' ').Trim()
      if ($msg.Length -gt 120) { $msg = $msg.Substring(0, 120) }
      Send-Texte $ctx 200 ('{"ok":false,"err":"' + $msg + '"}') 'application/json; charset=utf-8'
    }
    return
  }
  if ($chemin -eq '/__sauvegarde') {
    # Copie automatique de la progression dans le dossier de l'app (sauvegardes\), réservée à l'app (en-tête X-NDM).
    if ($ctx.Request.Headers['X-NDM'] -ne '1') { Send-Texte $ctx 403 'Interdit'; return }
    $dos = Join-Path $racine 'sauvegardes'
    $fic = Join-Path $dos 'progression.json'
    $utf8 = New-Object Text.UTF8Encoding($false)
    if ($ctx.Request.HttpMethod -eq 'POST') {
      try {
        $corps = (New-Object IO.StreamReader($ctx.Request.InputStream, [Text.Encoding]::UTF8)).ReadToEnd()
        if ($corps.Length -gt 30MB -or $corps -notmatch '^\s*\{"v":1,') { throw 'contenu invalide' }
        New-Item -ItemType Directory -Force $dos | Out-Null
        [IO.File]::WriteAllText("$fic.tmp", $corps, $utf8)
        Move-Item -LiteralPath "$fic.tmp" $fic -Force
        # Une copie par jour, les 14 derniers jours
        Copy-Item -LiteralPath $fic (Join-Path $dos ('progression-' + (Get-Date -Format 'yyyy-MM-dd') + '.json')) -Force
        Get-ChildItem -LiteralPath $dos -Filter 'progression-*.json' | Sort-Object Name -Descending | Select-Object -Skip 14 | Remove-Item -Force
        Send-Texte $ctx 200 '{"ok":true}' 'application/json'
      } catch { Send-Texte $ctx 200 '{"ok":false}' 'application/json' }
      return
    }
    if (-not (Test-Path -LiteralPath $fic)) { Send-Texte $ctx 404 '{}' 'application/json'; return }
    $date = (Get-Item -LiteralPath $fic).LastWriteTimeUtc.ToString('o')
    Send-Texte $ctx 200 ('{"date":"' + $date + '","data":' + [IO.File]::ReadAllText($fic, $utf8) + '}') 'application/json; charset=utf-8'
    return
  }
  $local = [IO.Path]::GetFullPath((Join-Path $racine ($chemin.TrimStart('/') -replace '/', '\')))
  if (-not $local.StartsWith($racine, [StringComparison]::OrdinalIgnoreCase)) { Send-Texte $ctx 403 'Interdit'; return }
  if (Test-Path $local -PathType Container) {
    $index = Join-Path $local 'index.html'
    if (Test-Path $index) { $local = $index } else {
      # Liste du dossier (l'app y lit les fichiers du dossier imports)
      $liens = Get-ChildItem -LiteralPath $local -File | ForEach-Object {
        '<li><a href="' + [Uri]::EscapeDataString($_.Name) + '">' + [Net.WebUtility]::HtmlEncode($_.Name) + '</a></li>'
      }
      Send-Texte $ctx 200 ("<!DOCTYPE html><meta charset=utf-8><ul>" + ($liens -join '') + "</ul>") 'text/html; charset=utf-8'
      return
    }
  }
  if (-not (Test-Path $local -PathType Leaf)) { Send-Texte $ctx 404 'Introuvable'; return }
  $ext = [IO.Path]::GetExtension($local).ToLower()
  $type = $types[$ext]; if (-not $type) { $type = 'application/octet-stream' }
  Send-Reponse $ctx 200 ([IO.File]::ReadAllBytes($local)) $type
}

Open-App ($base + '?t=' + [DateTimeOffset]::Now.ToUnixTimeSeconds())
$dernier = Get-Date
while ($ecoute.IsListening) {
  $attente = $ecoute.GetContextAsync()
  while (-not $attente.Wait(5000)) {
    if (((Get-Date) - $dernier).TotalSeconds -gt $inactif) { $ecoute.Stop(); exit }
  }
  $dernier = Get-Date
  try { Invoke-Requete $attente.Result } catch { try { $attente.Result.Response.Abort() } catch {} }
}
