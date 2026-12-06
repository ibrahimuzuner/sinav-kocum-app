@echo off
chcp 65001 >nul
title Sinav Kocun - GitHub guncelleniyor
cd /d "%~dp0"
set "LOG=%~dp0git_log.txt"

echo GitHub'a gonderiliyor, lutfen bekle...
echo ===== git status (once) ===== > "%LOG%"
git status --short >> "%LOG%" 2>&1

echo ===== git add ===== >> "%LOG%"
git add -- lib/services/social_auth_service.dart lib/services/firebase_service.dart lib/screens/auth/auth_screen.dart lib/screens/auth/widgets/social_auth_dialog.dart pubspec.yaml android/app/google-services.json APK_DERLE.bat GIT_GUNCELLE.bat >> "%LOG%" 2>&1

echo ===== git commit ===== >> "%LOG%"
git commit -F git_commit_mesaji.txt >> "%LOG%" 2>&1

echo ===== git push ===== >> "%LOG%"
git push origin main >> "%LOG%" 2>&1
if errorlevel 1 (
  echo ===== SONUC: HATA ===== >> "%LOG%"
  echo.
  echo  HATA OLDU. Claude'a "bitti" yazman yeterli.
) else (
  echo ===== SONUC: BASARILI ===== >> "%LOG%"
  del git_commit_mesaji.txt >nul 2>&1
  echo.
  echo  BASARILI! Degisiklikler GitHub'a gonderildi.
)
echo ===== git status (sonra) ===== >> "%LOG%"
git status --short >> "%LOG%" 2>&1
git log -1 --oneline >> "%LOG%" 2>&1
echo.
pause
