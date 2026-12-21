# Build script for [curl](https://github.com/curl/curl) on Windows (MSVC + vcpkg + CMake).

Local build script `build.bat`. Not intended for upstream.

## Prerequisites

1. **Git** to clone the repository.
2. **Visual Studio 2022** with the "Desktop development with C++" workload. It provides the MSVC compiler and MSBuild.
3. **CMake**, available in `PATH` (check with `cmake --version`).
4. **vcpkg**, installed at the path set in `VCPKG_ROOT` at the top of the script (default: `C:/vcpkg-2026.06.24`). To install it:
   ```bat
   git clone https://github.com/microsoft/vcpkg.git C:\vcpkg-2026.06.24
   C:\vcpkg-2026.06.24\bootstrap-vcpkg.bat
   ```

The script checks for Git, CMake and vcpkg at the start and stops with an installation hint if one is missing.

## Note on MSYS2

The script sets `-DCMAKE_IGNORE_PREFIX_PATH=C:/msys64/ucrt64`. This keeps CMake from picking up libraries from MSYS2 (for example zstd), which can break the build.

## Building

1. Clone the repository:
   ```bat
   git clone https://github.com/curl/curl.git
   cd curl
   ```
2. Put `build.bat` in the repository root.
3. Run it:
   ```bat
   build.bat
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

- `where.exe libcurl.dll` shows which `libcurl.dll` files are found in `PATH` (use `where.exe` in PowerShell).
- If configuration fails, check the `VCPKG_ROOT` path at the top of the script first.

For general CMake build instructions, see
[docs/INSTALL-CMAKE.md](https://github.com/curl/curl/blob/master/docs/INSTALL-CMAKE.md).
