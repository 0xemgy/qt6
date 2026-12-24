@echo off
rem Builds Qt, OpenSSL support and Qwt into this package, with a MinGW-w64 GCC 15.2.0.
rem
rem   build_qt.cmd qt     <mingw dir> <openssl dir> <source dir> <build dir>   qtbase and all modules
rem   build_qt.cmd module <mingw dir> <name>        <source dir> <build dir>   one module, e.g. to resume
rem   build_qt.cmd qwt    <mingw dir> <qwt source dir> <build dir>
rem
rem <openssl dir> is the prefix of an OpenSSL built with the same MinGW (see README.md).
rem <source dir> contains the unpacked module archives, e.g. qtbase-everywhere-src-6.12.1.
rem CMake and Ninja must be in PATH. Set JOBS to use fewer than all CPU threads: GCC needs up to 1 GB RAM per job.
setlocal
set "QTVER=6.12.1"
for %%I in ("%~dp0..") do set "PKG=%%~fI"
set "MINGW=%~f2"
if not defined JOBS set "JOBS=%NUMBER_OF_PROCESSORS%"
set "CMAKE_DIR="
set "NINJA_DIR="
for %%I in (cmake.exe) do set "CMAKE_DIR=%%~dp$PATH:I"
for %%I in (ninja.exe) do set "NINJA_DIR=%%~dp$PATH:I"
if not defined CMAKE_DIR echo cmake.exe is not in PATH& exit /b 2
if not defined NINJA_DIR echo ninja.exe is not in PATH& exit /b 2
rem Only this MinGW, CMake, Ninja and Windows, so that no other installed tool or library gets into the build
set "PATH=%MINGW%\bin;%CMAKE_DIR%;%NINJA_DIR%;%SystemRoot%\System32;%SystemRoot%;%SystemRoot%\System32\WindowsPowerShell\v1.0"
set CMAKE_PREFIX_PATH=
set CMAKE_GENERATOR=
set QMAKESPEC=
set QTDIR=
if not exist "%MINGW%\bin\g++.exe" goto usage
if /i "%~1"=="qt"     if not "%~5"=="" goto qt
if /i "%~1"=="module" if not "%~5"=="" goto module
if /i "%~1"=="qwt"    if not "%~4"=="" goto qwt
:usage
echo Usage: %~nx0 qt     ^<mingw dir^> ^<openssl dir^> ^<source dir^> ^<build dir^>
echo        %~nx0 module ^<mingw dir^> ^<name^> ^<source dir^> ^<build dir^>
echo        %~nx0 qwt    ^<mingw dir^> ^<qwt source dir^> ^<build dir^>
exit /b 2

:qt
set "SSL=%~f3"
set "SRC=%~f4"
set "BLD=%~f5"
mkdir "%BLD%\qtbase" || exit /b 1
cd /d "%BLD%\qtbase"
rem -openssl-runtime: Qt loads libssl-3-x64.dll and libcrypto-3-x64.dll only when a program uses SSL
call "%SRC%\qtbase-everywhere-src-%QTVER%\configure.bat" -opensource -confirm-license -platform win32-g++ ^
  -release -shared -prefix "%PKG%" -opengl desktop -no-dbus -no-icu -no-glib -no-zstd -openssl-runtime ^
  -qt-zlib -qt-libpng -qt-libjpeg -qt-pcre -qt-freetype -qt-harfbuzz -qt-doubleconversion ^
  -no-feature-sql -nomake examples -nomake tests -- "-DOPENSSL_ROOT_DIR=%SSL:\=/%" || exit /b 1
cmake --build . --parallel %JOBS% || exit /b 1
cmake --install . || exit /b 1
rem qtserialbus needs qtserialport, qttools (Designer) uses qtsvg
for %%M in (qtsvg qtserialport qtserialbus qtwebsockets qtwebchannel qttools) do (
  call "%~f0" module "%MINGW%" %%M "%SRC%" "%BLD%" || exit /b 1
)
rem Programs find the matching MinGW runtime and OpenSSL next to the Qt DLLs
for %%F in (libgcc_s_seh-1.dll libstdc++-6.dll libwinpthread-1.dll) do copy /y "%MINGW%\bin\%%F" "%PKG%\bin" || exit /b 1
for %%F in (libssl-3-x64.dll libcrypto-3-x64.dll) do copy /y "%SSL%\bin\%%F" "%PKG%\bin" || exit /b 1
exit /b 0

:module
set "SRC=%~f4"
set "BLD=%~f5"
set "ARGS="
if /i "%~3"=="qttools" set ARGS=-no-feature-assistant -no-feature-clang -no-feature-qdoc ^
  -no-feature-distancefieldgenerator -no-feature-kmap2qmap -no-feature-pixeltool -no-feature-qdbus -no-feature-qev ^
  -no-feature-qtattributionsscanner -no-feature-qtdiag
mkdir "%BLD%\%~3" || exit /b 1
cd /d "%BLD%\%~3"
call "%PKG%\bin\qt-configure-module.bat" "%SRC%\%~3-everywhere-src-%QTVER%" %ARGS% || exit /b 1
cmake --build . --parallel %JOBS% || exit /b 1
cmake --install . || exit /b 1
exit /b 0

:qwt
rem Shared library with plot, widgets, SVG and OpenGL; installed into the Qt directory
set "SRC=%~f3"
set "BLD=%~f4"
mkdir "%BLD%" || exit /b 1
cd /d "%BLD%"
"%PKG%\bin\qmake.exe" "%SRC%\src\src.pro" -after "CONFIG-=debug_and_release build_all debug" "CONFIG+=release" ^
  "target.path=%PKG:\=/%/lib" "headers.path=%PKG:\=/%/include/qwt" || exit /b 1
mingw32-make -j%JOBS% || exit /b 1
mingw32-make install || exit /b 1
if exist "%PKG%\lib\qwt.dll" move /y "%PKG%\lib\qwt.dll" "%PKG%\bin" || exit /b 1
exit /b 0
