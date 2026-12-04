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

$argumenten = @(
  '--kiosk', $Pagina,
  "--user-data-dir=`"$Profiel`"",
  '--no-first-run', '--no-default-browser-check', '--noerrdialogs',
  '--disable-session-crashed-bubble', '--disable-infobars', '--disable-translate',
  '--disable-features=Translate,TranslateUI', '--overscroll-history-navigation=0',
  '--disable-pinch', '--autoplay-policy=no-user-gesture-required',
  '--check-for-update-interval=31536000', '--allow-file-access-from-files'
)
Start-Process -FilePath $browser -ArgumentList $argumenten
