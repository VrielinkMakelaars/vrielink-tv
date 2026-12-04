# Vrielink TV - start de presentatie schermvullend in Chrome (of Edge)
$Map = Split-Path -Parent $MyInvocation.MyCommand.Path
$Profiel = Join-Path $Map 'browserprofiel-VrielinkTV'
$Pagina = 'file:///' + ((Join-Path $Map 'index.html') -replace '\\','/')

$kandidaten = @(
  "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
  "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
  "$env:LocalAppData\Google\Chrome\Application\chrome.exe",
  "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
  "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe"
)
$browser = $kandidaten | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
if (-not $browser) { exit 1 }

# Oude presentatie-vensters sluiten (andere Chrome-vensters blijven staan)
Get-CimInstance Win32_Process -Filter "Name='chrome.exe' OR Name='msedge.exe'" -ErrorAction SilentlyContinue |
  Where-Object { $_.CommandLine -like '*VrielinkTV*' } |
  ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
Start-Sleep -Seconds 2

# Vertaalbalk (Google Translate) uitzetten in het presentatieprofiel
try {
  $prefMap = Join-Path $Profiel 'Default'
  New-Item -ItemType Directory -Force -Path $prefMap | Out-Null
  $pref = Join-Path $prefMap 'Preferences'
  $json = '{}'
  if (Test-Path $pref) { $json = [IO.File]::ReadAllText($pref) }
  $obj = $json | ConvertFrom-Json
  $obj | Add-Member -NotePropertyName translate -NotePropertyValue ([pscustomobject]@{ enabled = $false }) -Force
  $obj | Add-Member -NotePropertyName intl -NotePropertyValue ([pscustomobject]@{ accept_languages = 'nl,en'; selected_languages = 'nl,en' }) -Force
  [IO.File]::WriteAllText($pref, ($obj | ConvertTo-Json -Depth 50 -Compress), (New-Object System.Text.UTF8Encoding($false)))
} catch { }

$argumenten = @(
  '--kiosk', $Pagina,
  "--user-data-dir=`"$Profiel`"",
  '--lang=nl', '--no-first-run', '--no-default-browser-check', '--noerrdialogs',
  '--disable-session-crashed-bubble', '--disable-infobars', '--disable-translate',
  '--disable-features=Translate,TranslateUI', '--overscroll-history-navigation=0',
  '--disable-pinch', '--autoplay-policy=no-user-gesture-required',
  '--check-for-update-interval=31536000', '--allow-file-access-from-files'
)
Start-Process -FilePath $browser -ArgumentList $argumenten
