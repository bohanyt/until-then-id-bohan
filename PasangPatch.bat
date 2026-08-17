@echo off
setlocal EnableExtensions EnableDelayedExpansion
title Until Then - Pasang Lokalisasi Indonesia

rem ===== Ganti baris di bawah kalau game terinstal di tempat lain =====
set "GAMEDIR=C:\Program Files (x86)\Steam\steamapps\common\Until Then"
rem ====================================================================

rem --- diisi otomatis oleh make_release.py, jangan diedit manual ---
set "PATCH_VERSION=0.5"
set "PATCHED_SIZE=3492618752"
set "VANILLA_SIZE=3488040345"
rem ----------------------------------------------------------------

set "PCK=%GAMEDIR%\UntilThen.pck"
set "BAK=%GAMEDIR%\UntilThen-ASLI-backup.pck"
set "BARU=%GAMEDIR%\UntilThen-baru.pck"
set "INFO=%GAMEDIR%\patch-info-bohan.txt"
set "TOOL=%~dp0tools\GodotPCKExplorer.Console.exe"
set "DLL=%~dp0tools\mbedTLS\win_x64\mbedTLS_AES.dll"
set "OVERLAY=%~dp0overlay"

echo.
echo  === Until Then - Lokalisasi Bahasa Indonesia v%PATCH_VERSION% (by Bohan) ===
echo.

if not exist "%PCK%" (
    echo [ERROR] Tidak ketemu file game di:
    echo         %PCK%
    echo.
    echo Kemungkinan game-nya terinstal di drive lain. Cara benerin:
    echo   1. Buka Steam, klik kanan Until Then - Manage - Browse local files.
    echo   2. Salin alamat foldernya dari Explorer.
    echo   3. Klik kanan PasangPatch.bat - Edit / Open with Notepad.
    echo   4. Ganti alamat di baris GAMEDIR dengan alamat tadi, lalu simpan.
    goto :selesai_error
)
if not exist "%TOOL%" (
    echo [ERROR] Folder "tools" tidak ketemu.
    echo Ekstrak SEMUA isi ZIP dulu ke satu folder, jangan dijalankan dari dalam ZIP.
    goto :selesai_error
)
if not exist "%DLL%" (
    echo [ERROR] File tools\mbedTLS\win_x64\mbedTLS_AES.dll tidak ketemu.
    echo Ekstraknya kurang lengkap. Ekstrak ulang SEMUA isi ZIP.
    goto :selesai_error
)
if not exist "%OVERLAY%\Constants.gd" (
    echo [ERROR] Folder "overlay" tidak ketemu atau tidak lengkap.
    echo Ekstrak ulang SEMUA isi ZIP ke satu folder.
    goto :selesai_error
)

tasklist /FI "IMAGENAME eq UntilThen.exe" 2>nul | find /I "UntilThen.exe" >nul
if not errorlevel 1 (
    echo [ERROR] Game-nya masih jalan. Tutup dulu Until Then sampai benar-benar keluar,
    echo         lalu jalankan file ini lagi.
    goto :selesai_error
)

rem --- Cek apakah file game sekarang ini hasil patch kita, atau file asli ---
for %%A in ("%PCK%") do set "CURSIZE=%%~zA"
set "LASTPATCHED="
if exist "%INFO%" (
    for /f "usebackq tokens=1,2 delims==" %%a in ("%INFO%") do (
        if "%%a"=="patched_size" set "LASTPATCHED=%%b"
    )
)

set "SUDAH_DIPATCH=0"
if "!CURSIZE!"=="!LASTPATCHED!" set "SUDAH_DIPATCH=1"
if "!CURSIZE!"=="%PATCHED_SIZE%" set "SUDAH_DIPATCH=1"

if "!SUDAH_DIPATCH!"=="1" (
    if not exist "%BAK%" (
        echo [ERROR] File game sudah dipatch, tapi file backup aslinya hilang.
        echo Benerin dulu lewat Steam: klik kanan Until Then - Properties -
        echo Installed Files - "Verify integrity of game files", lalu jalankan file ini lagi.
        goto :selesai_error
    )
    echo [1/3] Game sudah pernah dipatch. Memakai backup asli yang sudah ada.
) else (
    if not "!CURSIZE!"=="%VANILLA_SIZE%" (
        echo [PERHATIAN] Ukuran file game tidak sama dengan yang patch ini harapkan.
        echo             Kemungkinan besar game-nya baru saja update dari Steam.
        echo             Patch v%PATCH_VERSION% dibuat untuk build 23785927.
        echo.
        echo             Kalau dilanjut, terjemahan mungkin tidak pas atau game error.
        echo             Amannya: tunggu patch versi baru.
        echo.
        echo Tekan tombol apa saja untuk tetap lanjut, atau tutup jendela ini untuk batal.
        pause >nul
    )
    echo [1/3] Membackup file asli game. Menyalin sekitar 3.5 GB, sabar ya...
    copy /B /Y "%PCK%" "%BAK%" >nul
    if errorlevel 1 (
        echo [ERROR] Gagal membuat backup.
        echo Coba: klik kanan PasangPatch.bat - "Run as administrator".
        echo Pastikan juga sisa ruang disk minimal 4 GB.
        goto :selesai_error
    )
)

echo [2/3] Memasang terjemahan Indonesia. Biasanya 2-5 menit...
"%TOOL%" -pc "%BAK%" "%OVERLAY%" "%BARU%" 2.4.1.4 >nul
if errorlevel 1 (
    echo [ERROR] Proses pemasangan gagal.
    echo Coba "Run as administrator". Kalau masih gagal, verifikasi game lewat Steam
    echo (klik kanan Until Then - Properties - Installed Files - Verify), lalu ulangi.
    goto :selesai_error
)

echo [3/3] Mengganti file game...
move /Y "%BARU%" "%PCK%" >nul
if errorlevel 1 (
    echo [ERROR] Gagal mengganti file game. Coba "Run as administrator".
    goto :selesai_error
)

for %%A in ("%PCK%") do set "NEWSIZE=%%~zA"
> "%INFO%" echo version=%PATCH_VERSION%
>> "%INFO%" echo patched_size=!NEWSIZE!
>> "%INFO%" echo sumber=https://github.com/bohanyt/until-then-id-bohan

echo.
echo  ============================================================
echo   SELESAI! Terjemahan Indonesia v%PATCH_VERSION% sudah terpasang.
echo.
echo   Buka game - Settings - Language - pilih "Bahasa Indonesia".
echo   Selamat menikmati! - youtube.com/@bohanyt
echo  ============================================================
echo.
pause
exit /b 0

:selesai_error
echo.
echo Kalau bingung, salin SEMUA tulisan di layar ini, lalu tanyakan ke
echo AI chatbot mana pun dengan kalimat:
echo   "Aku mau pasang patch bahasa Indonesia untuk game Until Then di Steam,
echo    tapi muncul pesan ini. Tolong bantu langkah demi langkah."
echo Atau laporkan di halaman Issues GitHub patch ini.
echo.
pause
exit /b 1
