@echo off
REM Head over Heels - Godot 4 Build Script for Windows (x86_64)
REM Builds the GDExtension and prepares the Godot project

setlocal enabledelayedexpansion

set "SCRIPT_DIR=%~dp0"
for %%i in ("%SCRIPT_DIR:~0,-1%") do set "PROJECT_ROOT=%%~dpi"
set "GODOT4_DIR=%PROJECT_ROOT%godot4"
set "EXTENSIONS_DIR=%GODOT4_DIR%\extensions"
set "PROJECT_DIR=%GODOT4_DIR%\project"

set "BUILD_TYPE=%1"
if "%BUILD_TYPE%"=="" set "BUILD_TYPE=Release"

if "%GODOT_BINARY%"=="" set "GODOT_BIN=godot.exe"

echo ==================================================
echo Head over Heels - Godot 4 Windows Build
echo ==================================================
echo Build Type: %BUILD_TYPE%
echo Project Root: %PROJECT_ROOT%
echo.

REM Check for cmake
where cmake >nul 2>nul
if errorlevel 1 (
    echo ERROR: cmake not found
    echo Install from: https://cmake.org/download/
    exit /b 1
)

REM Check for Visual Studio or compiler
where cl.exe >nul 2>nul
if errorlevel 1 (
    echo ERROR: MSVC compiler not found
    echo Install Visual Studio with C++ build tools
    exit /b 1
)

REM Check for Godot
where godot.exe >nul 2>nul
if errorlevel 1 (
    echo.
    echo WARNING: Godot not found in PATH
    echo Download from: https://godotengine.org/download
    echo.
    echo Continuing with C++ build (you'll need Godot to run the game)...
    echo.
)

REM Create build directory
if not exist "%EXTENSIONS_DIR%\build" mkdir "%EXTENSIONS_DIR%\build"

REM Get godot-cpp if not present
if not exist "%EXTENSIONS_DIR%\godot-cpp" (
    echo Downloading godot-cpp...
    cd /d "%EXTENSIONS_DIR%"
    git clone https://github.com/godotengine/godot-cpp.git --depth 1 --branch 4.1
    cd /d "%GODOT4_DIR%"
)

set "BUILD_DIR=%EXTENSIONS_DIR%\build"

echo.
echo Building GDExtension...
echo Build directory: %BUILD_DIR%
echo godot-cpp location: %EXTENSIONS_DIR%\godot-cpp
echo.

cd /d "%BUILD_DIR%"

REM Generate build files
cmake -DCMAKE_BUILD_TYPE=%BUILD_TYPE% ^
       -G "Visual Studio 17 2022" ^
       -A x64 ^
       ..

if errorlevel 1 goto error

REM Build
echo Compiling...
cmake --build . --config %BUILD_TYPE%

if errorlevel 1 goto error

echo.
echo GDExtension build complete!

REM Library is already in project\bin\ (set by CMakeLists.txt)
echo GDExtension library ready in project\bin\
echo.

where %GODOT_BIN% >nul 2>nul
if errorlevel 1 (
    echo.
    echo ==================================================
    echo Build complete!
    echo ==================================================
    echo To test the project:
    echo 1. Open the project in Godot 4.1+
    echo    godot --editor "%PROJECT_DIR%"
    echo.
    echo 2. Or run the game:
    echo    godot "%PROJECT_DIR%"
) else (
    echo.
    echo ==================================================
    echo Launching Godot Editor...
    echo ==================================================
    cd /d "%PROJECT_DIR%"
    start "" %GODOT_BIN% --editor .
)

exit /b 0

:error
echo.
echo ERROR: Build failed!
exit /b 1
