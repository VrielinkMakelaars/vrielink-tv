@echo off
title Vrielink TV installeren
color 1F
echo.
echo  ==========================================================
echo     VRIELINK TV  -  installatie op deze pc
echo  ==========================================================
echo.
echo  Dit duurt een paar minuten. Je hoeft niets te doen.
echo.

set "DOEL=C:\VrielinkTV"
set "BRON=%~dp0"

if not exist "%BRON%systeem\index.html" (
  echo  [!] Pak eerst de zip uit: rechtermuisknop op Vrielink-TV.zip ^> Alles uitpakken.
  echo      Start daarna dit bestand vanuit de uitgepakte map.
  pause
  exit /b
)

rem --- 1. Chrome aanwezig? ---
set "BROWSER="
if exist "%ProgramFiles%\Google\Chrome\Application\chrome.exe" set "BROWSER=ok"
if exist "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe" set "BROWSER=ok"
if exist "%LocalAppData%\Google\Chrome\Application\chrome.exe" set "BROWSER=ok"
if exist "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe" set "BROWSER=ok"
if not defined BROWSER (
  echo  [!] Google Chrome is niet gevonden op deze pc.
  echo      Installeer eerst Chrome via google.com/chrome en start daarna
  echo      dit bestand opnieuw.
  start "" "https://www.google.com/chrome/"
  pause
  exit /b
)
echo  [1/6] Chrome gevonden

rem --- 2. Bestanden kopieren ---
if exist "%DOEL%\instellingen.js" copy /y "%DOEL%\instellingen.js" "%DOEL%\instellingen-vorige.js" >nul
robocopy "%BRON%." "%DOEL%" /E /NFL /NDL /NJH /NJS /NP /XD browserprofiel-VrielinkTV >nul
if not exist "%DOEL%\systeem\index.html" (
  echo  [!] Kopieren naar %DOEL% is mislukt.
  pause
  exit /b
)
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-ChildItem -Recurse '%DOEL%' | Unblock-File" >nul 2>&1
echo  [2/6] Bestanden staan in %DOEL%

rem --- 3. Scherm nooit uit / geen slaapstand / geen schermbeveiliging ---
powercfg /change monitor-timeout-ac 0 >nul 2>&1
powercfg /change standby-timeout-ac 0 >nul 2>&1
powercfg /change hibernate-timeout-ac 0 >nul 2>&1
reg add "HKCU\Control Panel\Desktop" /v ScreenSaveActive /t REG_SZ /d 0 /f >nul 2>&1
echo  [3/6] Slaapstand en schermbeveiliging uitgezet

rem --- 4. Automatisch starten bij aanzetten pc ---
powershell -NoProfile -ExecutionPolicy Bypass -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut([Environment]::GetFolderPath('Startup')+'\Vrielink TV.lnk'); $s.TargetPath='wscript.exe'; $s.Arguments='%DOEL%\systeem\verborgen.vbs opstarten'; $s.WorkingDirectory='%DOEL%\systeem'; $s.Save()"
echo  [4/6] Start voortaan vanzelf op

rem --- 5. Elk uur aanbod bijwerken (Taakplanner) ---
schtasks /create /tn "Vrielink TV bijwerken" /tr "wscript.exe %DOEL%\systeem\verborgen.vbs bijwerken" /sc hourly /mo 1 /st 06:15 /f >nul 2>&1
if errorlevel 1 (
  echo  [!] Taak voor bijwerken kon niet worden aangemaakt.
) else (
  echo  [5/6] Aanbod wordt elk uur bijgewerkt
)

rem --- 6. Eerste keer aanbod ophalen ---
echo  [6/6] Aanbod en foto's ophalen van de website (eerste keer kan 2-5 min duren)...
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%DOEL%\systeem\bijwerken.ps1" -geenstart
echo.
echo  ==========================================================
echo     KLAAR. De presentatie start nu.
echo     Afsluiten: toets Alt + F4.  Opnieuw starten: herstart pc
echo     of dubbelklik "Start TV" in C:\VrielinkTV
echo  ==========================================================
timeout /t 8 >nul
wscript.exe "%DOEL%\systeem\verborgen.vbs" start-tv
