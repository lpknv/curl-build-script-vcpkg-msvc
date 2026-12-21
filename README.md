# Building curl on Windows (MSVC + vcpkg + CMake)

Local build script `build-win.bat`. Not intended for upstream.

## Prerequisites

1. **Git** to clone the repository.
2. **Visual Studio 2022** with the "Desktop development with C++" workload. It provides the MSVC compiler and MSBuild.
3. **CMake**, available in `PATH` (check with `cmake --version`).
4. **vcpkg**, here installed at `C:\vcpkg-2026.06.24`. The script uses the toolchain file `C:/vcpkg-2026.06.24/scripts/buildsystems/vcpkg.cmake`.

## Note on MSYS2

The script sets `-DCMAKE_IGNORE_PREFIX_PATH=C:/msys64/ucrt64`. This keeps CMake from picking up libraries from MSYS2 (for example zstd), which can break the build.

## Building

1. Clone the repository:
   ```bat
   git clone https://github.com/curl/curl.git
   cd curl
   ```
2. Put `build-win.bat` in the repository root.
3. Run it from an "x64 Native Tools Command Prompt for VS 2022" (or any shell with the MSVC environment set up):
   ```bat
   build-win.bat
   ```

The script stops running `curl.exe` processes, deletes `build\`, configures with CMake, builds in Release mode, and finally runs `build\src\Release\curl.exe -V`.

## CMake options used

| Option | Meaning |
|---|---|
| `-DCMAKE_TOOLCHAIN_FILE=...` | Uses vcpkg for dependencies |
| `-DBUILD_SHARED_LIBS=OFF` | Static library, avoids DLL version conflicts |
| `-DCURL_USE_SCHANNEL=ON` | TLS through Windows Schannel |
| `-DUSE_WIN32_IDN=ON` | Internationalized domain names through Windows |

## Troubleshooting

- `where libcurl.dll` shows which `libcurl.dll` files are found in `PATH`.
- If configuration fails, check the vcpkg path in the script first.
