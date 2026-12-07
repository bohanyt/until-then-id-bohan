@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Until Then - Kembalikan Versi Asli (English)

rem ===== Biasanya TIDAK perlu diubah: folder game dicari otomatis. =====
rem Kalau pencarian otomatis gagal, tulis alamat folder game di antara tanda kutip. Contoh:
rem   set "GAMEDIR=D:\SteamLibrary\steamapps\common\Until Then"
set "GAMEDIR="
rem ====================================================================

rem --- diisi otomatis oleh make_release.py, jangan diedit manual ---
set "PATCHED_SIZE=3492618752"
set "VANILLA_SIZE=3488040345"
rem ----------------------------------------------------------------
set "GAME_BUILD=23785927"

rem Bisa juga: seret folder game ke file ini.
rem Argumen dan alamat paket dibaca SEBELUM "delayed expansion" dinyalakan, supaya tanda seru di alamat tidak hilang.
set "ARG1=%~1"
set "KIT=%~dp0"
setlocal EnableDelayedExpansion

echo.
echo  === Until Then - Kembalikan ke versi asli (English) ===
echo.

set "KETEMU="
call :cari_game
if defined KETEMU goto :folder_ketemu

echo Folder game Until Then tidak ketemu otomatis.
echo.
echo Caranya:
echo   1. Buka Steam, klik kanan Until Then - Manage - Browse local files.
echo   2. Di jendela yang terbuka, klik alamat folder di bagian atas, lalu salin (Ctrl+C).
echo   3. Klik kanan di jendela hitam ini untuk menempel alamatnya, lalu tekan Enter.
echo      (Bisa juga: seret file UntilThen.exe dari folder itu ke jendela ini.)
echo.
set "COBA_KE=0"

:tanya_folder
set "MANUAL="
set /p "MANUAL=Alamat folder game: "
if not defined MANUAL goto :folder_gagal
set "MANUAL=!MANUAL:"=!"
:pangkas
if not defined MANUAL goto :folder_gagal
if "!MANUAL:~-1!"==" " set "MANUAL=!MANUAL:~0,-1!" & goto :pangkas
if "!MANUAL:~0,1!"==" " set "MANUAL=!MANUAL:~1!" & goto :pangkas
set "CEK=!MANUAL!"
call :coba
if defined KETEMU goto :folder_ketemu
set /a COBA_KE+=1
if !COBA_KE! GEQ 3 goto :folder_gagal
echo Di folder itu tidak ada file UntilThen.pck. Coba lagi.
echo.
goto :tanya_folder

:folder_gagal
echo.
echo [ERROR] Folder game tidak ketemu.
echo Cara lain yang selalu bisa: klik kanan Until Then di Steam - Properties -
echo Installed Files - "Verify integrity of game files". Game otomatis balik ke versi asli.
goto :selesai_error

:folder_ketemu
set "PCK=!GAMEDIR!\UntilThen.pck"
set "BAK=!GAMEDIR!\UntilThen-ASLI-backup.pck"
set "INFO=!GAMEDIR!\patch-info-bohan.txt"
echo Folder game: !GAMEDIR!
echo.
call :baca_keadaan

if "!KEADAAN!"=="ASLI" (
    echo Game ini sudah versi asli. Tidak ada yang perlu dikembalikan.
    echo.
    pause
    exit /b 0
)

tasklist /FI "IMAGENAME eq UntilThen.exe" 2>nul | findstr /I /C:"UntilThen.exe" >nul
if not errorlevel 1 (
    echo [ERROR] Game-nya masih jalan. Tutup dulu Until Then.
    goto :selesai_error
)

if not defined BAKSIZE (
    echo [INFO] File backup tidak ada di folder game.
    echo.
    echo Gampang, pakai cara Steam saja:
    echo   Klik kanan Until Then di Steam - Properties - Installed Files -
    echo   "Verify integrity of game files". Game otomatis balik ke versi asli.
    goto :selesai_error
)

rem Backup hanya dikembalikan kalau file game sekarang memang hasil patch ini, atau kalau backup-nya
rem file asli yang dikenal dan Steam mencatat game belum update. Kalau game sudah update dari Steam,
rem backup lama tidak cocok lagi dengan game-nya.
set "BOLEH=0"
if "!KEADAAN!"=="TERPASANG" set "BOLEH=1"
if "!KEADAAN!"=="LAIN" if "!BAKSIZE!"=="%VANILLA_SIZE%" if "!BUILD_SAMA!"=="1" set "BOLEH=1"
if "!BOLEH!"=="0" (
    echo [INFO] File game sekarang bukan hasil patch ini. Kemungkinan game-nya sudah update dari Steam,
    echo        jadi backup lama tidak cocok lagi. Backup TIDAK dikembalikan dan tidak ada yang diubah.
    echo.
    echo Kalau mau memastikan game-nya versi asli, pakai cara Steam:
    echo   Klik kanan Until Then di Steam - Properties - Installed Files -
    echo   "Verify integrity of game files".
    goto :selesai_error
)

rem Lewat file sementara, supaya penyalinan yang terputus tidak merusak file game.
echo Mengembalikan file asli, sabar ya...
if exist "!PCK!.sementara" del /F /Q "!PCK!.sementara" >nul 2>nul
copy /B /Y "!BAK!" "!PCK!.sementara" >nul
if errorlevel 1 (
    del /F /Q "!PCK!.sementara" >nul 2>nul
    echo [ERROR] Gagal menyalin. File game tidak diubah.
    echo Pastikan sisa ruang disk minimal 4 GB, lalu coba "Run as administrator".
    goto :selesai_error
)
move /Y "!PCK!.sementara" "!PCK!" >nul
if errorlevel 1 (
    del /F /Q "!PCK!.sementara" >nul 2>nul
    echo [ERROR] Gagal mengganti file game. File game tidak diubah. Coba "Run as administrator".
    goto :selesai_error
)

echo.
echo  SELESAI^^! Game kembali ke versi asli.
echo  File backup tetap disimpan, jadi kamu bisa pasang patch lagi kapan saja.
echo  Kalau mau hapus backup untuk menghemat 3.5 GB, hapus file ini:
echo  !BAK!
echo.
pause
exit /b 0

:selesai_error
echo.
pause
exit /b 1


rem ======================================================================
rem  Keadaan folder game. Hasil: CURSIZE, BAKSIZE (kosong kalau tidak ada backup), LASTVERSION,
rem  KEADAAN = TERPASANG / ASLI / LAIN, BUILD_SAMA=1 kalau Steam mencatat build yang didukung patch ini.
rem  (Sama persis dengan yang di PasangPatch.bat.)
rem ======================================================================
:baca_keadaan
set "CURSIZE="
set "BAKSIZE="
set "LASTPATCHED="
set "LASTVERSION="
set "BUILD_SAMA=0"
for %%A in ("!PCK!") do set "CURSIZE=%%~zA"
if exist "!BAK!" for %%A in ("!BAK!") do set "BAKSIZE=%%~zA"
if exist "!INFO!" for /f "usebackq tokens=1,2 delims==" %%a in ("!INFO!") do (
    if "%%a"=="patched_size" set "LASTPATCHED=%%b"
    if "%%a"=="version" set "LASTVERSION=%%b"
)
set "KEADAAN=LAIN"
if "!CURSIZE!"=="%VANILLA_SIZE%" set "KEADAAN=ASLI"
if "!CURSIZE!"=="!LASTPATCHED!" set "KEADAAN=TERPASANG"
if "!CURSIZE!"=="%PATCHED_SIZE%" set "KEADAAN=TERPASANG"
set "ACF=!GAMEDIR!\..\..\appmanifest_1574820.acf"
if exist "!ACF!" for /f "usebackq tokens=1,*" %%a in ("!ACF!") do (
    if /I "%%~a"=="buildid" if "%%~b"=="%GAME_BUILD%" set "BUILD_SAMA=1"
)
exit /b 0


rem ======================================================================
rem  Pencarian folder game. Hasil: GAMEDIR + KETEMU=1 kalau ada UntilThen.pck.
rem  Alamat dioper lewat variabel (CEK, SDIR, VDF), bukan lewat argumen CALL, supaya
rem  tanda persen dan tanda sisipan di alamat tidak berubah.
rem  (Sama persis dengan yang di PasangPatch.bat.)
rem ======================================================================
:cari_game
rem 1. Alamat yang diberikan (seret folder ke file ini) atau GAMEDIR yang diisi manual di atas.
set "CEK=!ARG1!"
call :coba
if defined KETEMU exit /b 0
set "CEK=!GAMEDIR!"
call :coba
if defined KETEMU exit /b 0
set "GAMEDIR="

rem 2. File ini ditaruh di dalam folder game.
set "CEK=!KIT!."
call :coba
if defined KETEMU exit /b 0

rem 3. Steam menurut registry Windows, lalu semua library Steam yang terdaftar.
call :cari_registry "HKCU\Software\Valve\Steam" SteamPath
if defined KETEMU exit /b 0
call :cari_registry "HKLM\SOFTWARE\WOW6432Node\Valve\Steam" InstallPath
if defined KETEMU exit /b 0
call :cari_registry "HKLM\SOFTWARE\Valve\Steam" InstallPath
if defined KETEMU exit /b 0

rem 4. Tempat yang umum di semua drive.
for %%D in (C D E F G H I J K L M N O P Q R S T U V W X Y Z) do (
    if not defined KETEMU if exist "%%D:\" (
        for %%N in ("Program Files (x86)\Steam" "Program Files\Steam" "Steam" "SteamLibrary" "Games\Steam" "Games\SteamLibrary" "Game\Steam" "Game\SteamLibrary") do (
            set "SDIR=%%D:\%%~N"
            call :cari_di_steam
        )
    )
)
exit /b 0

:cari_registry
set "SDIR="
for /f "tokens=2,*" %%a in ('reg query "%~1" /v %2 2^>nul ^| findstr /I /C:"%2"') do set "SDIR=%%b"
if not defined SDIR exit /b 0
set "SDIR=!SDIR:/=\!"
call :cari_di_steam
exit /b 0

:cari_di_steam
if defined KETEMU exit /b 0
if not defined SDIR exit /b 0
if not exist "!SDIR!\steamapps\" exit /b 0
set "CEK=!SDIR!\steamapps\common\Until Then"
call :coba
if defined KETEMU exit /b 0
set "VDF=!SDIR!\steamapps\libraryfolders.vdf"
call :cari_di_vdf
if defined KETEMU exit /b 0
set "VDF=!SDIR!\config\libraryfolders.vdf"
call :cari_di_vdf
exit /b 0

:cari_di_vdf
rem Baris library di file ini berbentuk:  "path"   "D:\\SteamLibrary"
if not exist "!VDF!" exit /b 0
for /f "usebackq tokens=1,*" %%a in ("!VDF!") do (
    if not defined KETEMU (
        set "LIB=%%~b"
        if defined LIB if "!LIB:~1,1!"==":" (
            set "LIB=!LIB:\\=\!"
            set "CEK=!LIB!\steamapps\common\Until Then"
            call :coba
        )
    )
)
exit /b 0

:coba
rem Masukan: CEK = alamat folder game, atau alamat sebuah file di dalamnya (mis. UntilThen.exe).
if defined KETEMU exit /b 0
if not defined CEK exit /b 0
if exist "!CEK!" if not exist "!CEK!\*" for %%F in ("!CEK!") do set "CEK=%%~dpF"
if "!CEK:~-2!"=="\." set "CEK=!CEK:~0,-2!"
if "!CEK:~-1!"=="\" set "CEK=!CEK:~0,-1!"
if exist "!CEK!\UntilThen.pck" (
    set "GAMEDIR=!CEK!"
    set "KETEMU=1"
)
exit /b 0
