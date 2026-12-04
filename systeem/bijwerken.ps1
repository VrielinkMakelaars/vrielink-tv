# Vrielink TV - haalt het actuele aanbod op van vrielinkmakelaars.nl
# Draait automatisch elk uur (Taakplanner) en bij het opstarten.
# Lukt het ophalen niet (geen internet), dan blijft de vorige versie gewoon staan.

$ErrorActionPreference = 'Stop'
$Basis   = 'https://www.vrielinkmakelaars.nl'
$Map     = Split-Path -Parent $MyInvocation.MyCommand.Path
$Data    = Join-Path $Map 'data'
$Fotos   = Join-Path $Data 'fotos'
$Log     = Join-Path $Data 'log.txt'
$FotosPerWoning = 3

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
New-Item -ItemType Directory -Force -Path $Fotos | Out-Null

function Schrijf-Log($tekst) {
    $regel = (Get-Date -Format 'yyyy-MM-dd HH:mm') + '  ' + $tekst
    Add-Content -Path $Log -Value $regel -Encoding UTF8
    Write-Host $regel
}
# log klein houden
if ((Test-Path $Log) -and ((Get-Item $Log).Length -gt 200KB)) {
    Get-Content $Log -Tail 300 | Set-Content ($Log + '.tmp') -Encoding UTF8
    Move-Item ($Log + '.tmp') $Log -Force
}

function Haal($url) {
    $wc = New-Object System.Net.WebClient
    $wc.Encoding = [System.Text.Encoding]::UTF8
    $wc.Headers.Add('User-Agent', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) VrielinkTV/2.0')
    try { return $wc.DownloadString($url) } finally { $wc.Dispose() }
}
function Download($url, $pad) {
    $wc = New-Object System.Net.WebClient
    $wc.Headers.Add('User-Agent', 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) VrielinkTV/2.0')
    try { $wc.DownloadFile($url, $pad + '.part'); Move-Item ($pad + '.part') $pad -Force } finally { $wc.Dispose() }
}
function Tekst($s) {
    if ($null -eq $s) { return '' }
    $s = [regex]::Replace($s, '<[^>]+>', ' ')
    $s = [System.Net.WebUtility]::HtmlDecode($s)
    return ([regex]::Replace($s, '\s+', ' ')).Trim()
}
function Json($s) {
    $s = [string]$s
    $sb = New-Object System.Text.StringBuilder
    foreach ($c in $s.ToCharArray()) {
        $n = [int]$c
        if ($c -eq '"') { [void]$sb.Append('\"') }
        elseif ($c -eq '\') { [void]$sb.Append('\\') }
        elseif ($c -eq '<') { [void]$sb.Append('<') }
        elseif ($n -lt 32 -or $n -gt 126) { [void]$sb.Append('\u' + $n.ToString('x4')) }
        else { [void]$sb.Append($c) }
    }
    return '"' + $sb.ToString() + '"'
}
function Eerste($html, $patroon) {
    $m = [regex]::Match($html, $patroon, 'IgnoreCase, Singleline')
    if ($m.Success) { return Tekst $m.Groups[1].Value } else { return '' }
}


# 0. Nieuwe versie van de presentatie ophalen (GitHub, met reserve-adres), max 1x per uur
$Bronnen = @(
    'https://raw.githubusercontent.com/VrielinkMakelaars/vrielink-tv/main',
    'https://cdn.jsdelivr.net/gh/VrielinkMakelaars/vrielink-tv@main'
)
$Stempel = Join-Path $Data 'laatste-updatecheck.txt'
$Wortel = Split-Path -Parent $Map
try {
    $nodig = $true
    if (Test-Path $Stempel) { $nodig = ((Get-Date) - (Get-Item $Stempel).LastWriteTime).TotalMinutes -ge 50 }
    if ($nodig) {
        Set-Content $Stempel (Get-Date -Format 'yyyy-MM-dd HH:mm')
        $lokaal = ''
        if (Test-Path (Join-Path $Map 'versie.txt')) { $lokaal = ([IO.File]::ReadAllText((Join-Path $Map 'versie.txt'))).Trim() }
        $online = ''; $bron = ''
        foreach ($b in $Bronnen) {
            try { $online = (Haal ($b + '/systeem/versie.txt?t=' + (Get-Date -Format 'yyyyMMddHHmm'))).Trim(); $bron = $b; break } catch { }
        }
        if ($online -and $online -ne $lokaal -and $online -match '^[0-9.-]+$') {
            Schrijf-Log ('Nieuwe versie gevonden: ' + $online + ' (was ' + $lokaal + ') via ' + $bron)
            $tmp = Join-Path $env:TEMP 'vrielinktv-update'
            if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
            New-Item -ItemType Directory -Force -Path $tmp | Out-Null
            $lijst = (Haal ($bron + '/systeem/bestanden.txt')) -split "`r?`n" | Where-Object { $_ -match '^[A-Za-z0-9 ._/-]+$' -and $_ -notmatch '\.\.' }
            foreach ($rel in $lijst) {
                $doelpad = Join-Path $tmp ($rel -replace '/','\')
                New-Item -ItemType Directory -Force -Path (Split-Path -Parent $doelpad) | Out-Null
                Download ($bron + '/' + ($rel -replace ' ','%20')) $doelpad
            }
            if ((Test-Path (Join-Path $tmp 'systeem\index.html')) -and (Test-Path (Join-Path $tmp 'systeem\bijwerken.ps1')) -and (Test-Path (Join-Path $tmp 'instellingen.js'))) {
                # reservekopie van de huidige versie
                $reserve = Join-Path $Wortel 'reserve-vorige-versie'
                if (Test-Path $reserve) { Remove-Item $reserve -Recurse -Force }
                New-Item -ItemType Directory -Force -Path $reserve | Out-Null
                Copy-Item (Join-Path $Wortel 'instellingen.js') $reserve -Force
                Get-ChildItem $Map -File | Copy-Item -Destination $reserve -Force
                # nieuwe bestanden erover (gegevens en foto's blijven staan)
                Copy-Item (Join-Path $tmp '*') $Wortel -Recurse -Force
                Get-ChildItem $Wortel -Recurse -File -ErrorAction SilentlyContinue | Unblock-File -ErrorAction SilentlyContinue
                Schrijf-Log ('Bijgewerkt naar versie ' + $online)
            } else { Schrijf-Log 'Update onvolledig, niet toegepast' }
            Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
} catch { Schrijf-Log ('Updatecheck overgeslagen: ' + $_.Exception.Message) }

try {
    Schrijf-Log 'Bijwerken gestart'

    # 1. Lijst van alle woningen via de website (WordPress)
    $links = @()
    $pagina = 1
    do {
        $json = Haal ($Basis + '/wp-json/wp/v2/woning?per_page=100&_fields=slug,link&page=' + $pagina)
        $gevonden = [regex]::Matches($json, '"slug":"([^"]+)"')
        foreach ($g in $gevonden) { $links += $g.Groups[1].Value }
        $pagina++
    } while ($gevonden.Count -eq 100 -and $pagina -lt 10)

    if ($links.Count -eq 0) { throw 'Geen woningen gevonden op de website' }
    Schrijf-Log ('Woningen op website: ' + $links.Count)

    # Projectwoningen uit instellingen.js: daarvan is 1 foto genoeg
    $projectSlugs = @{}
    $inst = Join-Path (Split-Path -Parent $Map) 'instellingen.js'
    if (Test-Path $inst) {
        $tekst = [IO.File]::ReadAllText($inst)
        foreach ($blok in [regex]::Matches($tekst, 'woningen\s*:\s*\[(.*?)\]', 'Singleline')) {
            foreach ($q in [regex]::Matches($blok.Groups[1].Value, '"([a-z0-9-]+)"')) { $projectSlugs[$q.Groups[1].Value] = 1 }
        }
    }

    # 2. Elke woningpagina lezen
    $woningen = @()
    $gebruikteFotos = @{}
    foreach ($slug in $links) {
        try {
            $html = Haal ($Basis + '/woningen/' + $slug + '/')
        } catch {
            Schrijf-Log ('  overgeslagen ' + $slug + ': ' + $_.Exception.Message); continue
        }
        $statusKlasse = ''
        $m = [regex]::Match($html, 'woning-status-pill\s+status-([a-z0-9-]+)', 'IgnoreCase')
        if ($m.Success) { $statusKlasse = $m.Groups[1].Value }
        $w = @{
            slug         = $slug
            status       = Eerste $html 'class="woning-status-pill[^"]*"[^>]*>(.*?)</span>'
            statusKlasse = $statusKlasse
            titel        = Eerste $html '<h1 class="entry-title">(.*?)</h1>'
            plaats       = Eerste $html 'class="gemeente">(.*?)</div>'
            prijs        = Eerste $html 'class="rw-woning-price">(.*?)</div>'
            woonopp      = Eerste $html 'Woonoppervlakte</b></span>\s*<span class="rw-value">(.*?)</span>'
            slaapkamers  = Eerste $html 'Aantal slaapkamers</b></span>\s*<span class="rw-value">(.*?)</span>'
            bouwjaar     = Eerste $html 'Bouwjaar</b></span>\s*<span class="rw-value">(.*?)</span>'
        }
        if (-not $w.titel) { Schrijf-Log ('  geen titel: ' + $slug); continue }

        # Foto's: alleen uit de grote fotoslider
        $blok = $html
        $s = $html.IndexOf('rw-slider-main'); $e = $html.IndexOf('rw-slider-thumbs')
        if ($s -ge 0 -and $e -gt $s) { $blok = $html.Substring($s, $e - $s) }
        $urls = @()
        foreach ($im in [regex]::Matches($blok, '<img[^>]+src="([^"]+)"', 'IgnoreCase')) {
            $u = $im.Groups[1].Value
            if ($u -match '/wp-content/uploads/' -and $urls -notcontains $u) { $urls += $u }
        }
        # Verkochte woningen en projectwoningen: 1 foto is genoeg
        $aantal = $FotosPerWoning
        if ($statusKlasse -eq 'verkocht' -or $projectSlugs.ContainsKey($slug)) { $aantal = 1 }
        $lokaal = @()
        foreach ($u in ($urls | Select-Object -First $aantal)) {
            $naam = $slug + '-' + [IO.Path]::GetFileName(($u -split '\?')[0])
            $pad = Join-Path $Fotos $naam
            if (-not (Test-Path $pad)) {
                try { Download $u $pad } catch { Schrijf-Log ('  foto mislukt ' + $naam); continue }
            }
            $gebruikteFotos[$naam] = 1
            $lokaal += ('data/fotos/' + $naam)
        }
        $w.fotos = $lokaal
        $woningen += $w
    }
    if ($woningen.Count -eq 0) { throw 'Geen enkele woningpagina kon gelezen worden' }

    # 2b. Foto's van Funda-woningen (lijst in funda.js) lokaal bewaren
    $fj = Join-Path $Map 'funda.js'
    if (Test-Path $fj) {
        $ft = [IO.File]::ReadAllText($fj)
        foreach ($m in [regex]::Matches($ft, '"([0-9]+/[0-9]+/[0-9]+_[0-9x]+\.jpg)"')) {
            $id = $m.Groups[1].Value
            $naam = 'funda-' + ($id -replace '/','-')
            $pad = Join-Path $Fotos $naam
            if (-not (Test-Path $pad)) {
                try { Download ('https://cloud.funda.nl/valentina_media/' + $id) $pad } catch { Schrijf-Log ('  Funda-foto mislukt ' + $id) }
            }
            $gebruikteFotos[$naam] = 1
        }
    }

    # 3. Logo (eenmalig)
    $logo = Join-Path $Data 'logo.png'
    if (-not (Test-Path $logo)) {
        try { Download ($Basis + '/wp-content/uploads/2024/10/Vrielink_makelaar_2024-1.png') $logo } catch { Schrijf-Log 'Logo ophalen mislukt' }
    }

    # 4. Gegevens wegschrijven (eerst tijdelijk bestand, dan pas vervangen)
    $regels = @()
    foreach ($w in $woningen) {
        $f = ($w.fotos | ForEach-Object { Json $_ }) -join ','
        $regels += '{"slug":' + (Json $w.slug) + ',"status":' + (Json $w.status) + ',"statusKlasse":' + (Json $w.statusKlasse) +
                   ',"titel":' + (Json $w.titel) + ',"plaats":' + (Json $w.plaats) + ',"prijs":' + (Json $w.prijs) +
                   ',"woonopp":' + (Json $w.woonopp) + ',"slaapkamers":' + (Json $w.slaapkamers) + ',"bouwjaar":' + (Json $w.bouwjaar) +
                   ',"fotos":[' + $f + ']}'
    }
    $heeftLogo = 'false'; if (Test-Path $logo) { $heeftLogo = 'true' }
    $inhoud = "window.WONINGEN = {`"bijgewerkt`":" + (Json (Get-Date -Format 'yyyy-MM-dd HH:mm')) + ",`"logo`":" + $heeftLogo +
              ",`"woningen`":[`n" + ($regels -join ",`n") + "`n]};`n"
    $doel = Join-Path $Data 'woningen.js'
    [IO.File]::WriteAllText($doel + '.tmp', $inhoud, (New-Object System.Text.UTF8Encoding($false)))
    Move-Item ($doel + '.tmp') $doel -Force

    # 5. Oude foto's opruimen
    Get-ChildItem $Fotos -File | Where-Object { -not $gebruikteFotos.ContainsKey($_.Name) } | Remove-Item -Force -ErrorAction SilentlyContinue

    $tel = @{}
    foreach ($w in $woningen) { $tel[$w.status] = 1 + [int]$tel[$w.status] }
    Schrijf-Log ('Klaar: ' + $woningen.Count + ' woningen (' + (($tel.Keys | ForEach-Object { $_ + ' ' + $tel[$_] }) -join ', ') + ')')
}
catch {
    Schrijf-Log ('MISLUKT, vorige gegevens blijven staan: ' + $_.Exception.Message)
}

# 6. Waakhond: draait de presentatie niet (meer)? Dan opnieuw starten.
if ($args -notcontains '-geenstart') {
    try {
        $loopt = Get-CimInstance Win32_Process -Filter "Name='chrome.exe' OR Name='msedge.exe'" |
                 Where-Object { $_.CommandLine -like '*VrielinkTV*' }
        if (-not $loopt) {
            Schrijf-Log 'Presentatie draaide niet, wordt gestart'
            & (Join-Path $Map 'start-tv.ps1')
        }
    } catch { }
}
