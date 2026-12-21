@echo off

taskkill /f /im servers.exe >nul 2>&1
taskkill /f /im curl.exe >nul 2>&1

cls
setlocal

:: Define ANSI escape character
for /F %%a in ('echo prompt $E ^| cmd') do set "ESC=%%a"

:: Define color shortcuts
set "CYAN=%ESC%[96m"
set "GRAY=%ESC%[90m"
set "GREEN=%ESC%[92m"
set "RED=%ESC%[91m"
set "RESET=%ESC%[0m"
set "BUILD_DIR=build"

set "VCPKG_ROOT=C:/vcpkg-2026.06.24"

where git >nul 2>&1
if %errorlevel% neq 0 (
    echo %RED%[ERROR] Git not found. Install: winget install Git.Git%RESET%
    exit /b 1
)

where cmake >nul 2>&1
if %errorlevel% neq 0 (
    echo %RED%[ERROR] CMake not found. Install: winget install Kitware.CMake%RESET%
    exit /b 1
)

if not exist "%VCPKG_ROOT%/vcpkg.exe" (
    echo %RED%[ERROR] vcpkg not found at %VCPKG_ROOT%.%RESET%
    echo Install it with:
    echo   git clone https://github.com/microsoft/vcpkg.git %VCPKG_ROOT%
    echo   %VCPKG_ROOT%/bootstrap-vcpkg.bat
    exit /b 1
)

echo %CYAN%[1/4] Cleaning build directory...%RESET%
if exist %BUILD_DIR% (
    echo %GRAY%Running: rmdir /s /q %BUILD_DIR%%RESET%
    rmdir /s /q %BUILD_DIR%
)

echo %CYAN%[2/4] Configuring CMake...%RESET%
echo %GRAY%Running: cmake --fresh -B %BUILD_DIR% ...%RESET%
cmake --fresh -B %BUILD_DIR% -DCMAKE_TOOLCHAIN_FILE=%VCPKG_ROOT%/scripts/buildsystems/vcpkg.cmake -DCMAKE_IGNORE_PREFIX_PATH=C:/msys64/ucrt64 -DBUILD_SHARED_LIBS=OFF -DCURL_USE_SCHANNEL=ON -DUSE_WIN32_IDN=ON

if %errorlevel% neq 0 (
    echo %RED%[ERROR] CMake configuration failed!%RESET%
    exit /b %errorlevel%
)

echo %CYAN%[3/4] Building project (Release)...%RESET%
echo %GRAY%Running: cmake --build %BUILD_DIR% --config Release%RESET%
cmake --build %BUILD_DIR% --config Release

if %errorlevel% neq 0 (
    echo %RED%[ERROR] Build failed!%RESET%
    exit /b %errorlevel%
)

echo %CYAN%[4/4] Executing local curl.exe...%RESET%
echo %GRAY%Running: .\%BUILD_DIR%\src\Release\curl.exe -V%RESET%
.\%BUILD_DIR%\src\Release\curl.exe -V

if %errorlevel% neq 0 (
    echo %RED%[ERROR] curl.exe execution failed!%RESET%
    exit /b %errorlevel%
)

echo %GREEN%[DONE] Build completed successfully.%RESET%
