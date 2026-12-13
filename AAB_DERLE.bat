@echo off
chcp 65001 >nul
title Sinav Kocun - Play Store paketi (AAB) derleniyor
set "SRC=%~dp0"
set "DST=C:\sinavkocun"
set "OUTDIR=C:\temp\exam_tracker_build\app\outputs"
set "LOG=%SRC%aab_derleme_log.txt"
set "AD=SinavKocun_Release_v43"

echo ==========================================
echo   Play Store paketi derleniyor (AAB + APK)
echo   Pencereyi kapatma, 10-15 dakika surebilir
echo ==========================================
echo.
echo [1/5] Proje C:\sinavkocun klasorune kopyalaniyor...
robocopy "%SRC%." "%DST%" /MIR /XD build .dart_tool .git apklar FTP_YUKLE "Claude outputs" /XF *_log.txt /NFL /NDL /NJH /NJS /NP >nul
cd /d "%DST%"
if exist "%OUTDIR%\bundle\release\app-release.aab" del "%OUTDIR%\bundle\release\app-release.aab"
if exist "%OUTDIR%\flutter-apk\app-release.apk" del "%OUTDIR%\flutter-apk\app-release.apk"

echo [2/5] Paketler indiriliyor...
echo ===== flutter pub get ===== > "%LOG%"
call flutter pub get >> "%LOG%" 2>&1

echo [3/5] Kod kontrol ediliyor...
echo ===== flutter analyze ===== >> "%LOG%"
call flutter analyze --no-fatal-infos --no-fatal-warnings >> "%LOG%" 2>&1
if errorlevel 1 goto hata

echo [4/5] Play Store paketi (AAB) derleniyor...
echo ===== flutter build appbundle ===== >> "%LOG%"
call flutter build appbundle --release >> "%LOG%" 2>&1

echo [5/5] Test icin APK derleniyor...
echo ===== flutter build apk ===== >> "%LOG%"
call flutter build apk --release >> "%LOG%" 2>&1

if not exist "%OUTDIR%\bundle\release\app-release.aab" goto hata
if not exist "%SRC%apklar" mkdir "%SRC%apklar"
copy /Y "%OUTDIR%\bundle\release\app-release.aab" "%SRC%apklar\%AD%.aab" >nul
if exist "%OUTDIR%\flutter-apk\app-release.apk" copy /Y "%OUTDIR%\flutter-apk\app-release.apk" "%SRC%apklar\%AD%.apk" >nul
echo ===== SONUC: BASARILI ===== >> "%LOG%"
echo.
echo  BASARILI! Dosyalar hazir:
echo   apklar\%AD%.aab  (Play Store'a yuklenecek)
echo   apklar\%AD%.apk  (telefonda test icin)
goto son
:hata
echo ===== SONUC: HATA ===== >> "%LOG%"
echo.
echo  HATA OLDU. Claude'a "bitti" yazman yeterli.
:son
echo.
pause
