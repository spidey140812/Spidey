@echo off
setlocal
cd /d "%~dp0"
title Building Spidey.exe
echo This runs ONCE on your own PC. Judges do not need Python.
where py >nul 2>nul || (echo Install Python 3.11 from python.org first, then run this again. & pause & exit /b 1)
set PYV=
for %%V in (3.11 3.12) do if not defined PYV py -%%V -c "pass" >nul 2>nul && set PYV=%%V
if not defined PYV (echo Please install Python 3.11 from python.org, then run this again. & pause & exit /b 1)

py -%PYV% -m venv buildenv || goto fail
set P=buildenv\Scripts\python.exe
%P% -m pip install --upgrade pip
%P% -m pip install pyinstaller pywebview SpeechRecognition pyaudio pystray pillow edge-tts pyttsx3 pyautogui python-pptx python-docx sympy imageio-ffmpeg || goto fail

set GEST=
%P% -m pip install "numpy<2" "opencv-contrib-python<4.12" mediapipe==0.10.21 && %P% -c "import cv2, mediapipe as m; m.solutions.hands" && set GEST=--collect-all mediapipe --collect-all cv2
if not defined GEST echo NOTE: camera gestures could not be installed and will not be in the app.

%P% -m PyInstaller --noconfirm --clean --onefile --windowed --name Spidey ^
 --collect-all webview --collect-all edge_tts --collect-all pptx --collect-all docx ^
 --collect-all imageio_ffmpeg --collect-all speech_recognition ^
 --hidden-import pyttsx3.drivers.sapi5 --hidden-import pystray._win32 --hidden-import pyaudio %GEST% spidey.py || goto fail

echo.
copy /y dist\Spidey.exe Spidey.exe || goto fail
rmdir /s /q build buildenv dist
del Spidey.spec
echo DONE. Spidey.exe is now in this folder, next to index.html.
pause
exit /b 0
:fail
echo.
echo The build stopped. Take a screenshot of the lines above and send it to me.
pause
exit /b 1
