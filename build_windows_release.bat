@echo off
setlocal
cd /d "%~dp0"

REM ===== ÿ�η���ֻ�޸����������汾���� =====
set VERSION=2.0.4
set BUILD_NUMBER=43

set MANIFEST_URL=https://github.com/lionlclwd/tt-music-update/releases/latest/download/manifest.json
set ARTIFACT_URL=https://github.com/lionlclwd/tt-music-update/releases/download/v%VERSION%/TT-MUSIC-Setup-%VERSION%.exe
set APP_ID=com.ttmusic.app

where flutter >nul 2>nul
if errorlevel 1 (
  echo [����] û���ҵ� Flutter�����Ȱ� Flutter ���� PATH��
  pause
  exit /b 1
)

echo [1/4] ���?Windows ��������...
call flutter doctor -v
if errorlevel 1 goto :failed

echo [2/4] ��ȡ����...
call flutter pub get
if errorlevel 1 goto :failed

echo [3/4] ���� Windows Release...
call flutter build windows --release --no-pub ^
  --build-name=%VERSION% ^
  --build-number=%BUILD_NUMBER% ^
  --dart-define=TT_UPDATE_MANIFEST_URL=%MANIFEST_URL% ^
  --dart-define=TT_UPDATE_CHANNEL=stable ^
  --dart-define=TT_UPDATE_APP_ID=%APP_ID% ^
  --dart-define=TT_UPDATE_DISTRIBUTION=auto
if errorlevel 1 goto :failed

if not exist "build\windows\x64\runner\Release\tt_music.exe" (
  echo [����] δ�ҵ� build\windows\x64\runner\Release\tt_music.exe
  echo ���?Release �ļ���ȷ����ʵ exe ���ƣ���ͬ���޸� installer\tt_music.iss �е� MyAppExeName��
  pause
  exit /b 1
)
if not exist "build\windows\x64\runner\Release\tt_music_updater.exe" (
  echo [����] δ�ҵ���Ӧ�÷����� tt_music_updater.exe����ֹ���ɲ����Ը��µİ�װ����
  goto :failed
)

REM Include the app-local x64 C++ runtime so a clean Windows installation can launch the app.
set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%VSWHERE%" goto :failed
"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -find "VC\Redist\MSVC\*\x64\Microsoft.VC*.CRT\*.dll" > "build\windows\vc_runtime_files.txt"
if errorlevel 1 goto :failed
for %%F in ("build\windows\vc_runtime_files.txt") do if %%~zF==0 goto :failed
for /f "usebackq delims=" %%F in ("build\windows\vc_runtime_files.txt") do (
  copy /y "%%F" "build\windows\x64\runner\Release\" >nul
  if errorlevel 1 goto :failed
)
if not exist "build\windows\x64\runner\Release\vcruntime140.dll" goto :failed
if not exist "build\windows\x64\runner\Release\vcruntime140_1.dll" goto :failed
if not exist "build\windows\x64\runner\Release\msvcp140.dll" goto :failed

set ISCC=C:\Program Files (x86)\Inno Setup 6\ISCC.exe
if not exist "%ISCC%" set ISCC=C:\Program Files\Inno Setup 6\ISCC.exe
if not exist "%ISCC%" (
  echo [����] û���ҵ� Inno Setup 6��
  echo ���Ȱ�װ Inno Setup 6�����������б��ű���
  pause
  exit /b 1
)

echo [4/4] ���� Windows Setup.exe...
"%ISCC%" "installer\tt_music.iss"
if errorlevel 1 goto :failed
if not exist "build\installer\TT-MUSIC-Setup-%VERSION%.exe" (
  echo [����] δ�ҵ� Inno Setup ��װ����
  goto :failed
)

echo [5/5] ���ɲ�У�������?..
call dart run tool/tt_update_manifest.dart ^
  --version %VERSION% ^
  --build %BUILD_NUMBER% ^
  --channel stable ^
  --app-id %APP_ID% ^
  --artifact windows-x64=build\installer\TT-MUSIC-Setup-%VERSION%.exe ^
  --url windows-x64=%ARTIFACT_URL% ^
  --title "TT MUSIC %VERSION%" ^
  --release-note "Windows release update" ^
  --output build\installer\manifest.json
if errorlevel 1 goto :failed
if not exist "build\installer\manifest.json" (
  echo [����] �����嵥����ʧ�ܡ�
  goto :failed
)

echo.
echo ==============================================
echo ����ɣ�build\installer\TT-MUSIC-Setup-%VERSION%.exe
echo ==============================================
pause
exit /b 0

:failed
echo.
echo [ʧ��] ��鿴����ĵ�һ����ɫ����
pause
exit /b 1
