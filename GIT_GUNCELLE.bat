@echo off
chcp 65001 >nul
title Sinav Kocun - GitHub guncelleniyor
cd /d "%~dp0"
set "LOG=%~dp0git_log.txt"

echo GitHub'a gonderiliyor, lutfen bekle...
echo ===== git status (once) ===== > "%LOG%"
git status --short >> "%LOG%" 2>&1

echo ===== git add ===== >> "%LOG%"
git add -- lib/main.dart lib/services/firebase_service.dart lib/services/social_auth_service.dart lib/providers/user_provider.dart lib/screens/auth/auth_screen.dart lib/screens/settings/settings_screen.dart ios/Runner/Info.plist ios/Runner/Runner.entitlements ios/Runner/GoogleService-Info.plist ios/Runner.xcodeproj/project.pbxproj AAB_DERLE.bat ANALIZ.bat WEB_DERLE.bat GIT_GUNCELLE.bat pubspec.yaml >> "%LOG%" 2>&1

echo ===== git commit ===== >> "%LOG%"
if not exist git_commit_mesaji.txt (
  echo commit mesaji dosyasi yok >> "%LOG%"
  goto hata
)
git commit -F git_commit_mesaji.txt >> "%LOG%" 2>&1
if errorlevel 1 goto hata

echo ===== git push ===== >> "%LOG%"
git push origin main >> "%LOG%" 2>&1
if errorlevel 1 goto hata
echo ===== SONUC: BASARILI ===== >> "%LOG%"
del git_commit_mesaji.txt >nul 2>&1
echo.
echo  BASARILI! Degisiklikler GitHub'a gonderildi.
goto son
:hata
echo ===== SONUC: HATA ===== >> "%LOG%"
echo.
echo  HATA OLDU. Claude'a "bitti" yazman yeterli.
:son
echo ===== git status (sonra) ===== >> "%LOG%"
git status --short >> "%LOG%" 2>&1
git log -1 --oneline >> "%LOG%" 2>&1
echo.
pause
