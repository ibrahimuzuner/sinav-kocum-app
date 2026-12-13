@echo off
chcp 65001 >nul
title Sinav Kocun - Kod analizi
set "SRC=%~dp0"
set "DST=C:\sinavkocun"
set "LOG=%SRC%analiz_log.txt"
echo Kod analiz ediliyor, 1-2 dakika surebilir...
robocopy "%SRC%." "%DST%" /MIR /XD build .dart_tool .git apklar FTP_YUKLE "Claude outputs" /XF *_log.txt /NFL /NDL /NJH /NJS /NP >nul
cd /d "%DST%"
call flutter pub get > "%LOG%" 2>&1
echo ===== flutter analyze ===== >> "%LOG%"
call flutter analyze --no-fatal-infos --no-fatal-warnings >> "%LOG%" 2>&1
echo ===== BITTI ===== >> "%LOG%"
echo.
echo  Bitti. Claude'a "bitti" yazman yeterli.
echo.
pause
