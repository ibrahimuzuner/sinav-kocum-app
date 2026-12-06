@echo off
chcp 65001 >nul
title Sinav Kocun - APK Derleniyor
set "SRC=%~dp0"
set "DST=C:\sinavkocun"
set "LOG=%SRC%derleme_log.txt"

echo ==========================================
echo   Sinav Kocun APK derleniyor
echo   Bu pencereyi kapatma, 5-10 dakika surebilir
echo ==========================================
echo.

echo [1/4] Proje C:\sinavkocun klasorune kopyalaniyor...
robocopy "%SRC%." "%DST%" /MIR /XD build .dart_tool .git apklar /XF derleme_log.txt /NFL /NDL /NJH /NJS /NP >nul
cd /d "%DST%"

echo [2/4] Temizleniyor...
if exist "C:\temp\exam_tracker_build\app\outputs\flutter-apk\app-release.apk" del "C:\temp\exam_tracker_build\app\outputs\flutter-apk\app-release.apk"
echo ===== flutter clean ===== > "%LOG%"
call flutter clean >> "%LOG%" 2>&1

echo [3/4] Paketler indiriliyor...
echo ===== flutter pub get ===== >> "%LOG%"
call flutter pub get >> "%LOG%" 2>&1

echo [4/4] APK derleniyor (en uzun adim bu)...
echo ===== flutter build apk --release ===== >> "%LOG%"
call flutter build apk --release >> "%LOG%" 2>&1

echo.
if exist "C:\temp\exam_tracker_build\app\outputs\flutter-apk\app-release.apk" (
  if not exist "%SRC%apklar" mkdir "%SRC%apklar"
  copy /Y "C:\temp\exam_tracker_build\app\outputs\flutter-apk\app-release.apk" "%SRC%apklar\SinavKocun_Release_yeni.apk" >nul
  echo ===== SONUC: BASARILI ===== >> "%LOG%"
  echo  BASARILI! APK hazir:
  echo  apklar\SinavKocun_Release_yeni.apk
) else (
  echo ===== SONUC: HATA ===== >> "%LOG%"
  echo  HATA OLDU. Claude'a "bitti" yazman yeterli, kaydi okuyup duzeltecek.
)
echo.
pause
