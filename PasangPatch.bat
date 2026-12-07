@echo off
setlocal EnableExtensions DisableDelayedExpansion
title Until Then - Pasang Lokalisasi Indonesia

rem ===== Biasanya TIDAK perlu diubah: folder game dicari otomatis. =====
rem Kalau pencarian otomatis gagal, tulis alamat folder game di antara tanda kutip. Contoh:
rem   set "GAMEDIR=D:\SteamLibrary\steamapps\common\Until Then"
set "GAMEDIR="
rem ====================================================================

rem --- diisi otomatis oleh make_release.py, jangan diedit manual ---
set "PATCH_VERSION=0.5.1"
set "PATCHED_SIZE=3492618752"
set "VANILLA_SIZE=3488040345"
rem ----------------------------------------------------------------
set "GAME_BUILD=23785927"

rem Cara pakai lain:
rem   PasangPatch.bat /cari            hanya menunjukkan folder game yang ketemu, tidak mengubah apa-apa
rem   PasangPatch.bat "D:\...\Until Then"   pakai folder itu (bisa juga: seret folder game ke file ini)
rem   PasangPatch.bat /cari "D:\...\Until Then"   seperti /cari, untuk folder itu
rem Argumen dan alamat paket dibaca SEBELUM "delayed expansion" dinyalakan, supaya tanda seru di alamat tidak hilang.
set "ARG1=%~1"
set "ARG2=%~2"
set "KIT=%~dp0"
setlocal EnableDelayedExpansion

set "TOOL=!KIT!tools\GodotPCKExplorer.Console.exe"
set "DLL=!KIT!tools\mbedTLS\win_x64\mbedTLS_AES.dll"
set "OVERLAY=!KIT!overlay"
set "HANYA_CARI="
if /I "!ARG2!"=="/cari" set "HANYA_CARI=1"
if /I "!ARG1!"=="/cari" set "HANYA_CARI=1"
if /I "!ARG1!"=="/cari" set "ARG1=!ARG2!"

echo.
echo  === Until Then - Lokalisasi Bahasa Indonesia v%PATCH_VERSION% (by Bohan) ===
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
echo Pastikan Until Then sudah terinstal lewat Steam, lalu jalankan file ini lagi.
goto :selesai_error

:folder_ketemu
set "PCK=!GAMEDIR!\UntilThen.pck"
set "BAK=!GAMEDIR!\UntilThen-ASLI-backup.pck"
set "BAKLAMA=!GAMEDIR!\UntilThen-ASLI-backup-lama.pck"
set "BARU=!GAMEDIR!\UntilThen-baru.pck"
set "INFO=!GAMEDIR!\patch-info-bohan.txt"
echo Folder game: !GAMEDIR!
echo.
call :baca_keadaan

if defined HANYA_CARI (
    if "!KEADAAN!"=="TERPASANG" echo Keadaan: terjemahan Indonesia sudah terpasang. Versi tercatat: !LASTVERSION!
    if "!KEADAAN!"=="ASLI" echo Keadaan: file game asli, belum dipatch.
    if "!KEADAAN!"=="LAIN" echo Keadaan: ukuran file game tidak dikenal. Mungkin game baru update dari Steam.
    echo Tidak ada yang diubah.
    echo.
    pause
    exit /b 0
)

if not exist "!TOOL!" (
    echo [ERROR] Folder "tools" tidak ketemu.
    echo Ekstrak SEMUA isi ZIP dulu ke satu folder, jangan dijalankan dari dalam ZIP.
    goto :selesai_error
)
if not exist "!DLL!" (
    echo [ERROR] File tools\mbedTLS\win_x64\mbedTLS_AES.dll tidak ketemu.
    echo Ekstraknya kurang lengkap. Ekstrak ulang SEMUA isi ZIP.
    goto :selesai_error
)
if not exist "!OVERLAY!\Constants.gd" (
    echo [ERROR] Folder "overlay" tidak ketemu atau tidak lengkap.
    echo Ekstrak ulang SEMUA isi ZIP ke satu folder.
    goto :selesai_error
)

tasklist /FI "IMAGENAME eq UntilThen.exe" 2>nul | findstr /I /C:"UntilThen.exe" >nul
if not errorlevel 1 (
    echo [ERROR] Game-nya masih jalan. Tutup dulu Until Then sampai benar-benar keluar,
    echo         lalu jalankan file ini lagi.
    goto :selesai_error
)

rem Sisa dari percobaan sebelumnya yang terputus.
if exist "!BARU!" del /F /Q "!BARU!" >nul 2>nul
if exist "!BAK!.sementara" del /F /Q "!BAK!.sementara" >nul 2>nul
if exist "!PCK!.sementara" del /F /Q "!PCK!.sementara" >nul 2>nul

rem --- Langkah 1: tentukan file dasar. Backup yang ukurannya sama dengan file asli TIDAK PERNAH ditimpa. ---
rem   PAKAI      = sudah dipatch: backup yang ada dipakai sebagai dasar
rem   SUDAH_ADA  = file game asli dan backup asli sudah ada: tidak perlu menyalin, dasarnya file game sekarang
rem   PAKAI_ASLI = file game tidak dikenal, tapi backup asli ada dan game belum update: backup jadi dasar
rem   SAMA       = file game tidak dikenal dan backup seukuran itu sudah ada: tidak menyalin, dasarnya file game
rem   SALIN      = file game sekarang disalin jadi backup
set "LANGKAH1=SALIN"
if "!KEADAAN!"=="TERPASANG" set "LANGKAH1=PAKAI"
if "!KEADAAN!"=="ASLI" if "!BAKSIZE!"=="%VANILLA_SIZE%" set "LANGKAH1=SUDAH_ADA"
if "!KEADAAN!"=="LAIN" if "!BAKSIZE!"=="%VANILLA_SIZE%" if "!BUILD_SAMA!"=="1" set "LANGKAH1=PAKAI_ASLI"
if "!LANGKAH1!"=="SALIN" if "!KEADAAN!"=="LAIN" if "!BAKSIZE!"=="!CURSIZE!" set "LANGKAH1=SAMA"

rem File game tidak dikenal, backup yang ada bukan seukuran file asli, dan tempat menyisihkannya sudah terisi:
rem berhenti, supaya tidak ada backup yang tertimpa.
set "TOLAK=0"
if "!LANGKAH1!"=="SALIN" if "!KEADAAN!"=="LAIN" if defined BAKSIZE if not "!BAKSIZE!"=="%VANILLA_SIZE%" if exist "!BAKLAMA!" set "TOLAK=1"
if "!TOLAK!"=="1" (
    echo [ERROR] File game sekarang tidak dikenal, dan di folder game sudah ada dua file backup
    echo dari pemasangan sebelumnya. Supaya tidak ada backup yang tertimpa, pemasang berhenti di sini.
    echo Tidak ada yang diubah.
    echo.
    echo Rapikan dulu lewat Steam: klik kanan Until Then - Properties -
    echo Installed Files - "Verify integrity of game files", lalu jalankan file ini lagi.
    goto :selesai_error
)

if "!LANGKAH1!"=="PAKAI" if not defined BAKSIZE (
    echo [ERROR] File game sudah dipatch, tapi file backup aslinya hilang.
    echo Benerin dulu lewat Steam: klik kanan Until Then - Properties -
    echo Installed Files - "Verify integrity of game files", lalu jalankan file ini lagi.
    goto :selesai_error
)
if "!LANGKAH1!"=="PAKAI" echo [1/3] Game sudah pernah dipatch. Memakai backup asli yang sudah ada.
if "!LANGKAH1!"=="SUDAH_ADA" echo [1/3] Backup file asli sudah ada. Tidak perlu menyalin lagi.
if "!LANGKAH1!"=="PAKAI_ASLI" (
    echo [1/3] File game sekarang tidak dikenal: mungkin rusak atau dipatch versi lain.
    echo       Backup file asli ada dan game belum update, jadi backup itu yang dipakai sebagai dasar.
)
if "!KEADAAN!"=="LAIN" if not "!LANGKAH1!"=="PAKAI_ASLI" call :peringatan
if "!LANGKAH1!"=="SAMA" echo [1/3] Backup untuk file game ini sudah ada. Tidak perlu menyalin lagi.
set "GAGAL="
if "!LANGKAH1!"=="SALIN" call :buat_backup
if defined GAGAL goto :selesai_error

set "DASAR=!BAK!"
if "!LANGKAH1!"=="SUDAH_ADA" set "DASAR=!PCK!"
if "!LANGKAH1!"=="SAMA" set "DASAR=!PCK!"
set "DASAR_ASLI=0"
for %%A in ("!DASAR!") do if "%%~zA"=="%VANILLA_SIZE%" set "DASAR_ASLI=1"

echo [2/3] Memasang terjemahan Indonesia. Biasanya 2-5 menit...
"!TOOL!" -pc "!DASAR!" "!OVERLAY!" "!BARU!" 2.4.1.4 >nul
if errorlevel 1 goto :pasang_gagal
if not exist "!BARU!" goto :pasang_gagal

rem Kalau dasarnya file asli yang dikenal, hasilnya harus persis seukuran yang sudah diuji.
set "NEWSIZE="
for %%A in ("!BARU!") do set "NEWSIZE=%%~zA"
if "!DASAR_ASLI!"=="1" if not "!NEWSIZE!"=="%PATCHED_SIZE%" (
    del /F /Q "!BARU!" >nul 2>nul
    echo [ERROR] Hasil pemasangan tidak sesuai yang diharapkan, jadi file game TIDAK diganti.
    echo Kemungkinan ZIP-nya rusak atau ekstraknya kurang lengkap. Unduh dan ekstrak ulang.
    goto :selesai_error
)

echo [3/3] Mengganti file game...
move /Y "!BARU!" "!PCK!" >nul
if errorlevel 1 (
    del /F /Q "!BARU!" >nul 2>nul
    echo [ERROR] Gagal mengganti file game. File game tidak diubah. Coba "Run as administrator".
    goto :selesai_error
)

set "INFO_OK=1"
(> "!INFO!" echo version=%PATCH_VERSION%) || set "INFO_OK=0"
(>> "!INFO!" echo patched_size=!NEWSIZE!) || set "INFO_OK=0"
(>> "!INFO!" echo sumber=https://github.com/bohanyt/until-then-id-bohan) || set "INFO_OK=0"
if "!INFO_OK!"=="0" echo Catatan: file patch-info-bohan.txt tidak bisa ditulis. Patch tetap terpasang.

echo.
echo  ============================================================
echo   SELESAI^^! Terjemahan Indonesia v%PATCH_VERSION% sudah terpasang.
echo.
echo   Buka game - Settings - Language - pilih "Bahasa Indonesia".
echo   Selamat menikmati^^! - youtube.com/@bohanyt
echo  ============================================================
echo.
pause
exit /b 0

:pasang_gagal
if exist "!BARU!" del /F /Q "!BARU!" >nul 2>nul
echo [ERROR] Proses pemasangan gagal. File game tidak diubah.
echo Pastikan sisa ruang disk minimal 4 GB, lalu coba "Run as administrator".
echo Kalau masih gagal, verifikasi game lewat Steam
echo (klik kanan Until Then - Properties - Installed Files - Verify), lalu ulangi.
goto :selesai_error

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


rem ======================================================================
rem  Menyalin file game sekarang jadi backup. Lewat file sementara, supaya salinan yang terputus
rem  tidak pernah bernama seperti backup yang sah. Kalau gagal: GAGAL=1.
rem ======================================================================
:peringatan
echo [PERHATIAN] Ukuran file game tidak sama dengan yang patch ini harapkan.
echo             Kemungkinan besar game-nya baru saja update dari Steam.
echo             Patch v%PATCH_VERSION% dibuat untuk build %GAME_BUILD%.
echo.
echo             Kalau dilanjut, terjemahan mungkin tidak pas atau game error.
echo             Amannya: tunggu patch versi baru.
echo.
echo Tekan tombol apa saja untuk tetap lanjut, atau tutup jendela ini untuk batal.
pause >nul
exit /b 0

:buat_backup
if not "!KEADAAN!"=="LAIN" goto :salin_backup
if not defined BAKSIZE goto :salin_backup
rem Backup lama disisihkan, bukan ditimpa. Sampai di sini hanya kalau backup itu seukuran file asli
rem atau belum ada backup-lama (keadaan lain sudah ditolak di atas).
echo Backup yang sudah ada disimpan sebagai UntilThen-ASLI-backup-lama.pck
move /Y "!BAK!" "!BAKLAMA!" >nul
if errorlevel 1 (
    echo [ERROR] Gagal menyisihkan backup lama. Tidak ada yang diubah. Coba "Run as administrator".
    set "GAGAL=1"
    exit /b 0
)

:salin_backup
echo [1/3] Membackup file asli game. Menyalin sekitar 3.5 GB, sabar ya...
copy /B /Y "!PCK!" "!BAK!.sementara" >nul
if errorlevel 1 (
    del /F /Q "!BAK!.sementara" >nul 2>nul
    echo [ERROR] Gagal membuat backup. File game tidak diubah.
    echo Coba: klik kanan PasangPatch.bat - "Run as administrator".
    echo Pastikan juga sisa ruang disk minimal 8 GB.
    set "GAGAL=1"
    exit /b 0
)
move /Y "!BAK!.sementara" "!BAK!" >nul
if errorlevel 1 (
    del /F /Q "!BAK!.sementara" >nul 2>nul
    echo [ERROR] Gagal menyimpan backup. File game tidak diubah. Coba "Run as administrator".
    set "GAGAL=1"
)
exit /b 0


rem ======================================================================
rem  Keadaan folder game. Hasil: CURSIZE, BAKSIZE (kosong kalau tidak ada backup), LASTVERSION,
rem  KEADAAN = TERPASANG / ASLI / LAIN, BUILD_SAMA=1 kalau Steam mencatat build yang didukung patch ini.
rem  (Sama persis dengan yang di KembalikanAsli.bat.)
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
rem  (Sama persis dengan yang di KembalikanAsli.bat.)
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
