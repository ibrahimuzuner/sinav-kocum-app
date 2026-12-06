@echo off
chcp 65001 >nul
title Sinav Kocun - Web uygulamasi derleniyor
set "SRC=%~dp0"
set "DST=C:\sinavkocun"
set "LOG=%SRC%web_derleme_log.txt"
set "OUT=%SRC%FTP_YUKLE"

echo ==========================================
echo   Web uygulamasi derleniyor (/uygulama)
echo   Bu pencereyi kapatma, birkac dakika surebilir
echo ==========================================
echo.

echo [1/3] Proje C:\sinavkocun klasorune kopyalaniyor...
robocopy "%SRC%." "%DST%" /MIR /XD build .dart_tool .git apklar FTP_YUKLE /XF derleme_log.txt web_derleme_log.txt git_log.txt /NFL /NDL /NJH /NJS /NP >nul
cd /d "%DST%"

echo [2/3] Paketler indiriliyor...
echo ===== flutter pub get ===== > "%LOG%"
call flutter pub get >> "%LOG%" 2>&1

echo [3/3] Web uygulamasi derleniyor...
if exist "%DST%\build\web" rmdir /S /Q "%DST%\build\web"
echo ===== flutter build web ===== >> "%LOG%"
call flutter build web --release --base-href "/uygulama/" >> "%LOG%" 2>&1

echo.
if exist "%DST%\build\web\main.dart.js" (
  if exist "%OUT%" rmdir /S /Q "%OUT%"
  mkdir "%OUT%\uygulama"
  robocopy "%DST%\build\web" "%OUT%\uygulama" /E /NFL /NDL /NJH /NJS /NP >nul
  robocopy "%SRC%web sitesi" "%OUT%" /E /XF CNAME /NFL /NDL /NJH /NJS /NP >nul
  echo ===== SONUC: BASARILI ===== >> "%LOG%"
  echo  BASARILI! Yuklenecek dosyalar hazir:
  echo  FTP_YUKLE klasoru
) else (
  echo ===== SONUC: HATA ===== >> "%LOG%"
  echo  HATA OLDU. Claude'a "bitti" yazman yeterli.
)
echo.
pause
