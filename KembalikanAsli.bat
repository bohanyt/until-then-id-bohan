@echo off
setlocal EnableExtensions
title Until Then - Kembalikan Versi Asli (English)

rem ===== Samakan dengan GAMEDIR di PasangPatch.bat kalau kamu mengubahnya =====
set "GAMEDIR=C:\Program Files (x86)\Steam\steamapps\common\Until Then"
rem ============================================================================

set "PCK=%GAMEDIR%\UntilThen.pck"
set "BAK=%GAMEDIR%\UntilThen-ASLI-backup.pck"

echo.
echo  === Until Then - Kembalikan ke versi asli (English) ===
echo.

tasklist /FI "IMAGENAME eq UntilThen.exe" 2>nul | find /I "UntilThen.exe" >nul
if not errorlevel 1 (
    echo [ERROR] Game-nya masih jalan. Tutup dulu Until Then.
    goto :selesai_error
)

if not exist "%BAK%" (
    echo [INFO] Backup tidak ketemu di:
    echo        %BAK%
    echo.
    echo Gampang, pakai cara Steam saja:
    echo   Klik kanan Until Then di Steam - Properties - Installed Files -
    echo   "Verify integrity of game files". Game otomatis balik ke versi asli.
    goto :selesai_error
)

echo Mengembalikan file asli, sabar ya...
copy /B /Y "%BAK%" "%PCK%" >nul
if errorlevel 1 (
    echo [ERROR] Gagal menyalin. Coba "Run as administrator".
    goto :selesai_error
)

echo.
echo  SELESAI! Game kembali ke versi asli.
echo  File backup tetap disimpan, jadi kamu bisa pasang patch lagi kapan saja.
echo  Kalau mau hapus backup untuk menghemat 3.5 GB, hapus file ini:
echo  %BAK%
echo.
pause
exit /b 0

:selesai_error
echo.
pause
exit /b 1
