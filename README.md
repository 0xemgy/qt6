# Qt 6 and Qwt for MinGW-w64 GCC 15.2.0 (Windows, 64-bit)

Qt and Qwt built with MinGW-w64 GCC 15.2.0, as one folder without installation. Made for use as a
[Packsy](https://github.com/0xemgy/packsy) package, but any Git client with Git LFS can fetch it. The Qt 5 counterpart is
[0xemgy/qt5](https://github.com/0xemgy/qt5).

| Component | Version | Content |
|---|---|---|
| Qt | 6.12.1 | qtbase (with windeployqt), qtsvg, qtserialport, qtserialbus, qtwebsockets, qtwebchannel, and from qttools Designer, lupdate, lrelease |
| OpenSSL | 3.5.10 | `libssl-3-x64.dll` and `libcrypto-3-x64.dll` in `bin`, for SSL/TLS in Qt Network |
| Qwt | 6.3.0 | plot, polar, widgets, SVG, OpenGL (headers in `include/qwt`) |

Qt and Qwt are C++ DLLs: they only work with a compiler of the same ABI, here x86_64, posix threads, SEH, **msvcrt**. Use
the compiler they were built with, MinGW-w64 GCC 15.2.0 (see [Download](#1-download)). GCC 8.1.0, the compiler of the Qt 5
package, is too old for Qt 6.

Qt and Qwt are shared release libraries. Debug builds of a program can use them too. Not included: Qt WebEngine and Qt
WebView (Chromium can only be built with MSVC on Windows), QML, Qt SQL, D-Bus, Qt Assistant, the Qwt Designer plugin, the translations
of Qt itself, and the program Qt Linguist: since Qt 6 it needs Qt Quick. `lupdate` and `lrelease` are included; `.ts`
files can be edited with the Linguist of the Qt 5 package.

## Use

```toml
"tools/mingw64" = { url = "file:///C:/path/to/mingw64",        ref = "v15.2.0-rev1", symlink = true }
"tools/qt6"     = { url = "https://github.com/0xemgy/qt6.git", ref = "v6.12.1",      symlink = true }
```

```sh
cmake -G Ninja -DCMAKE_TOOLCHAIN_FILE=tools/mingw64/toolchain.cmake -DCMAKE_PREFIX_PATH=tools/qt6 ...
```

`find_package(Qt6 COMPONENTS Widgets ...)` then finds this Qt; it needs CMake 3.25 or newer. Qwt has no CMake files: its
headers are in `include/qwt`, `libqwt.a` is in `lib` and `qwt.dll` in `bin`. Define `QWT_DLL` when using it. Programs need
the DLLs from `bin` at run time, which also contains the matching GCC runtime DLLs.

Coming from Qt 5: `QOpenGLWidget` is now in `Qt6::OpenGLWidgets`, `QSvgWidget` in `Qt6::SvgWidgets`.

Qt loads OpenSSL only when a program uses SSL, and only if `libssl-3-x64.dll` and `libcrypto-3-x64.dll` are next to the
program or in `PATH`. A program that uses SSL must ship both, and the plugin `tls/qopensslbackend.dll`. If one of them is
missing, Qt 6 silently uses the TLS of Windows (Schannel) instead. `QSslSocket::activeBackend()` tells which one is used.

`windeployqt` leaves out OpenSSL unless it is told where it is:

```sh
tools/qt6/bin/windeployqt.exe --no-translations --openssl-root tools/qt6 <program>.exe
```

## How this package was created

Everything was built on Windows 11 from the original archives. Needed in addition: the MinGW-w64 at `<mingw>`, CMake 3.25
or newer and Ninja in `PATH`, [MSYS2](https://www.msys2.org) (for Perl and make, to build OpenSSL), 7-Zip or tar, and Git
with Git LFS. `<work>` is a temporary folder with a short path, for example `C:\q6`: with long ones the build exceeds the
Windows limit of 260 characters.

### 1. Download

| File | SHA-256 |
|---|---|
| [x86_64-15.2.0-release-posix-seh-msvcrt-rt_v13-rev1.7z](https://github.com/niXman/mingw-builds-binaries/releases/download/15.2.0-rt_v13-rev1/x86_64-15.2.0-release-posix-seh-msvcrt-rt_v13-rev1.7z) | `cd21f5b1fd07ca87aa02c6c48537eb8791a441393ca03f1b88ebce53987512c1` |
| [qtbase-everywhere-src-6.12.1.tar.xz](https://download.qt.io/official_releases/qt/6.12/6.12.1/submodules/qtbase-everywhere-src-6.12.1.tar.xz) | `cd837bb9fd631e20439a04eaa0c2f252f19ad92fdf5adf10229d0fbc2fab2d53` |
| [qtsvg-everywhere-src-6.12.1.tar.xz](https://download.qt.io/official_releases/qt/6.12/6.12.1/submodules/qtsvg-everywhere-src-6.12.1.tar.xz) | `6a7157a9a0556a129ae6582c7fbe57a0d6c0b83083cfcbd38d5d4a93b30c46e1` |
| [qtserialport-everywhere-src-6.12.1.tar.xz](https://download.qt.io/official_releases/qt/6.12/6.12.1/submodules/qtserialport-everywhere-src-6.12.1.tar.xz) | `ee05511d4993438b6b2babd8df8f8fae8c5e7aab563090dd81f1f0be9bbb3374` |
| [qtserialbus-everywhere-src-6.12.1.tar.xz](https://download.qt.io/official_releases/qt/6.12/6.12.1/submodules/qtserialbus-everywhere-src-6.12.1.tar.xz) | `a8932fe92971e6db8d4694067b485d59f507554f56468d4e000ba285b4b0d010` |
| [qtwebsockets-everywhere-src-6.12.1.tar.xz](https://download.qt.io/official_releases/qt/6.12/6.12.1/submodules/qtwebsockets-everywhere-src-6.12.1.tar.xz) | `a8d91e4649b22e9f606eb1f363a10f77ac82d1c22945d5ff3c88a8f7410a0d8e` |
| [qtwebchannel-everywhere-src-6.12.1.tar.xz](https://download.qt.io/official_releases/qt/6.12/6.12.1/submodules/qtwebchannel-everywhere-src-6.12.1.tar.xz) | `1bbaf9a23f807f3d1dd749b85bd9c145e8ee9ca9361e00b2321897904209d09e` |
| [qttools-everywhere-src-6.12.1.tar.xz](https://download.qt.io/official_releases/qt/6.12/6.12.1/submodules/qttools-everywhere-src-6.12.1.tar.xz) | `0d3d1a7eba32d1477f36211fb527c2c75f60cb10f3ddc41fdb804fd94147b640` |
| [openssl-3.5.10.tar.gz](https://github.com/openssl/openssl/releases/download/openssl-3.5.10/openssl-3.5.10.tar.gz) | `809c73022dfbda5dc7c6c6908cb838d59cbbace61c02f4e6b5cbf0b3c456ca03` |
| [qwt-6.3.0.tar.bz2](https://sourceforge.net/projects/qwt/files/qwt/6.3.0/qwt-6.3.0.tar.bz2/download) | `dcb085896c28aaec5518cbc08c0ee2b4e60ada7ac929d82639f6189851a6129a` |

The MD5 sums of the Qt archives also matched the ones published by
[Qt](https://download.qt.io/official_releases/qt/6.12/6.12.1/submodules/md5sums.txt).

### 2. OpenSSL

Unpack the OpenSSL archive to `<work>\src`. In an MSYS2 shell (`TMP` must be set, otherwise GCC tries to write to
`C:\Windows`; windres needs `cmd.exe` from `System32`):

```sh
export PATH=<mingw>/bin:/usr/bin:/c/Windows/System32:/c/Windows TMP=<work>/tmp TEMP=<work>/tmp
cd <work>/src/openssl-3.5.10
perl Configure mingw64 shared no-tests no-docs no-apps --prefix=<work>/ossl --libdir=lib
make -j$(nproc) && make install_sw
```

### 3. Qt

Unpack the Qt archives to `<work>\src`:

```bat
<pkg>\scripts\build_qt.cmd qt <mingw> <work>\ossl <work>\src <work>\build_qt
```

This configures, builds and installs Qt into this folder, and copies the GCC runtime DLLs and the OpenSSL DLLs to `bin`.
The options are in the script; the important ones:

| Option | Reason |
|---|---|
| `-opensource -confirm-license` | Use under the LGPL |
| `-release -shared` | Debug DLLs of Qt need much space; the LGPL is simplest to meet with DLLs |
| `-opengl desktop` | Same as in the Qt 5 package |
| `-openssl-runtime -DOPENSSL_ROOT_DIR=<ossl>` | Qt Network loads OpenSSL 3 at run time; only the headers are used |
| `-qt-zlib -qt-libpng ...` | Use the libraries bundled with Qt, not ones that happen to be on the PC |
| `-no-dbus -no-icu -no-glib -no-zstd -no-feature-sql` | No further dependencies |

The script sets a `PATH` with only this MinGW, CMake, Ninja and Windows, so that no other installed tool gets into the
build. With little RAM set `JOBS` to fewer than the number of CPU threads. If a module fails,
`build_qt.cmd module <mingw> <name> ...` builds it alone (delete its build folder first).

### 4. Qwt

Unpack the Qwt archive to `<work>\src`:

```bat
<pkg>\scripts\build_qt.cmd qwt <mingw> <work>\src\qwt-6.3.0 <work>\build_qwt
```

### 5. Licenses, commit

Copy the `LICENSES` folders of all Qt modules to `licenses/qt`, the `COPYING` file of Qwt to `licenses/qwt`, the
`LICENSE.txt` of OpenSSL to `licenses/openssl`, and the folders `gcc` and `winpthreads` from `<mingw>/licenses` to
`licenses/mingw64`. Then commit and tag with the Qt version, followed by `-1`, `-2` etc. for later changes.
`.gitattributes` puts binaries into Git LFS.

## Licenses

| Component | License | Text |
|---|---|---|
| Qt | LGPL 3 (the tools in `bin`: GPL 3 with exception) | `licenses/qt` |
| Qwt | Qwt License 1.0 (LGPL 2.1 with exceptions) | `licenses/qwt` |
| OpenSSL | Apache License 2.0 | `licenses/openssl` |
| GCC runtime DLLs in `bin` | GPL 3 with GCC Runtime Library Exception; winpthreads: MIT and BSD | `licenses/mingw64` |

Nothing was modified; the sources are the archives linked above. Who passes this package or a program with its DLLs on to
others must include the license texts, name Qt and Qwt, and offer the sources of Qt. Keep a copy of the source archives
for that.
