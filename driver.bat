@echo off
color 0B
title Strumento Avanzato Aggiornamento Driver

:: 1. Controllo automatico dei privilegi di Amministratore
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo Richiesta dei permessi di Amministratore in corso...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

echo ===================================================
echo       STRUMENTO AVANZATO AGGIORNAMENTO DRIVER
echo ===================================================
echo.

:: 2. Creazione dello script PowerShell temporaneo
set "PS_SCRIPT=%temp%\DriverUpdateScript.ps1"

echo Write-Host '1. Configurazione della sicurezza e dell''ambiente...' -ForegroundColor Cyan > "%PS_SCRIPT%"
echo [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 >> "%PS_SCRIPT%"
echo if (-not (Get-PackageProvider -Name NuGet -ErrorAction SilentlyContinue)) { Write-Host '   - Installazione provider NuGet...' -ForegroundColor Yellow; Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force -Scope AllUsers -ErrorAction SilentlyContinue ^| Out-Null } >> "%PS_SCRIPT%"

echo Write-Host '2. Controllo modulo PSWindowsUpdate...' -ForegroundColor Cyan >> "%PS_SCRIPT%"
echo if (-not (Get-Module -ListAvailable -Name PSWindowsUpdate)) { Write-Host '   - Download modulo in corso...' -ForegroundColor Yellow; Install-Module PSWindowsUpdate -Force -Scope AllUsers -AcceptLicense -ErrorAction SilentlyContinue } >> "%PS_SCRIPT%"

echo Write-Host '3. Risveglio del servizio Windows Update...' -ForegroundColor Cyan >> "%PS_SCRIPT%"
echo Start-Service -Name wuauserv -ErrorAction SilentlyContinue >> "%PS_SCRIPT%"

echo Write-Host '4. Ricerca e installazione dei driver in corso...' -ForegroundColor Cyan >> "%PS_SCRIPT%"
echo Import-Module PSWindowsUpdate >> "%PS_SCRIPT%"

:: Cattura i risultati dell'installazione in una variabile
echo $updates = Get-WindowsUpdate -AcceptAll -Install -Category 'Drivers' -IgnoreReboot >> "%PS_SCRIPT%"

:: Mostra la tabella dei driver installati (se ce ne sono)
echo if ($updates) { $updates ^| Format-Table -AutoSize } >> "%PS_SCRIPT%"

:: Logica Intelligente per il Riavvio
echo if ($updates) { >> "%PS_SCRIPT%"
echo     Write-Host "`n===================================================" -ForegroundColor Yellow >> "%PS_SCRIPT%"
echo     Write-Host "  AGGIORNAMENTI INSTALLATI! E' RICHIESTO UN RIAVVIO  " -ForegroundColor Yellow >> "%PS_SCRIPT%"
echo     Write-Host "===================================================" -ForegroundColor Yellow >> "%PS_SCRIPT%"
echo } else { >> "%PS_SCRIPT%"
echo     Write-Host "`n===================================================" -ForegroundColor Green >> "%PS_SCRIPT%"
echo     Write-Host "  NESSUN NUOVO DRIVER. IL PC E' GIA' AGGIORNATO!     " -ForegroundColor Green >> "%PS_SCRIPT%"
echo     Write-Host "  (Nessun riavvio necessario)                        " -ForegroundColor Green >> "%PS_SCRIPT%"
echo     Write-Host "===================================================" -ForegroundColor Green >> "%PS_SCRIPT%"
echo } >> "%PS_SCRIPT%"

:: 3. Esecuzione in blocco unico
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_SCRIPT%"

:: 4. Pulizia
del "%PS_SCRIPT%"

echo.
pause