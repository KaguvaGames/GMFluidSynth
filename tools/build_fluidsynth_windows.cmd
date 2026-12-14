@echo off
rem Builds libfluidsynth-3.dll (x64) from the unmodified FluidSynth source and copies it with its import library into
rem source\GMFluidSynth_gml\extensions\GMFluidSynth\source\third_party\fluidsynth\lib\windows-x64.
rem
rem   build_fluidsynth_windows.cmd <fluidsynth source folder> [work folder]
rem
rem Needs Visual Studio 2022 (Build Tools are enough), CMake and Ninja on PATH. The FluidSynth source is the v2.6.3
rem release (https://github.com/FluidSynth/fluidsynth/archive/refs/tags/v2.6.3.tar.gz). No audio/MIDI drivers, no
rem glib (osal=cpp11), no libsndfile: GMFluidSynth does its own audio output and decodes SF3 itself.
setlocal
if "%~1"=="" (echo usage: %~nx0 ^<fluidsynth source^> [work folder] & exit /b 2)
set SRC=%~f1
set WORK=%~2
if "%WORK%"=="" set WORK=%~dp0..\.build\fluidsynth-windows-x64
set OUT=%~dp0..\source\GMFluidSynth_gml\extensions\GMFluidSynth\source\third_party\fluidsynth
call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat" >nul 2>nul || call "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat" >nul
if exist "%WORK%" rmdir /s /q "%WORK%"
cmake -S "%SRC%" -B "%WORK%" -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_MSVC_RUNTIME_LIBRARY=MultiThreadedDLL ^
  -DBUILD_SHARED_LIBS=ON -Dosal=cpp11 -Denable-unicode=ON ^
  -Denable-libsndfile=OFF -Denable-aufile=OFF -Denable-dbus=OFF -Denable-jack=OFF -Denable-ladspa=OFF ^
  -Denable-midishare=OFF -Denable-network=OFF -Denable-ipv6=OFF -Denable-oss=OFF -Denable-dsound=OFF ^
  -Denable-wasapi=OFF -Denable-waveout=OFF -Denable-winmidi=OFF -Denable-sdl3=OFF -Denable-pulseaudio=OFF ^
  -Denable-pipewire=OFF -Denable-readline=OFF -Denable-openmp=OFF -Denable-alsa=OFF -Denable-systemd=OFF ^
  -Denable-coreaudio=OFF -Denable-coremidi=OFF -Denable-framework=OFF -Denable-portaudio=OFF ^
  -Denable-opensles=OFF -Denable-oboe=OFF -Denable-libinstpatch=OFF || exit /b 1
cmake --build "%WORK%" --target libfluidsynth || exit /b 1
if not exist "%OUT%\lib\windows-x64" mkdir "%OUT%\lib\windows-x64"
copy /y "%WORK%\src\libfluidsynth-3.dll" "%OUT%\lib\windows-x64\" >nul || exit /b 1
copy /y "%WORK%\src\libfluidsynth-3.lib" "%OUT%\lib\windows-x64\" >nul || exit /b 1
rem The generated headers (version.h, fluidsynth.h) are the same on every platform
copy /y "%WORK%\include\fluidsynth\version.h" "%OUT%\include\fluidsynth\" >nul
copy /y "%WORK%\include\fluidsynth.h" "%OUT%\include\" >nul
echo FluidSynth for windows-x64 is in %OUT%\lib\windows-x64
