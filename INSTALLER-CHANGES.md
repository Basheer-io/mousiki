# Changes for the installer / CI (maintainer notes)

1. Ship `Mousiki.bat` + `Fix-Mousiki.ps1` from this folder instead of the old launcher.
2. Start-menu / desktop shortcuts must target **Mousiki.bat** (not mousiki.exe), so
   PATH, MOUSIKI_YTDLP_PATH, chcp 65001 and the Windows Terminal relaunch apply.
   NSIS: `CreateShortcut "$SMPROGRAMS\Mousiki.lnk" "$INSTDIR\Mousiki.bat" "" "$INSTDIR\mousiki.exe"`
3. Bundle ffmpeg.exe + ffprobe.exe into `$INSTDIR\bin` (CI: download an essentials build,
   `File "bin\ffmpeg.exe"`), or run Fix-Mousiki.ps1 at the end of install:
   `ExecWait 'powershell -NoProfile -ExecutionPolicy Bypass -File "$INSTDIR\Fix-Mousiki.ps1"'`
4. Refresh yt-dlp.exe on every release build (it breaks within weeks).
5. Keep building with vcpkg triplet x64-windows-static (matches /MT in CMakeLists.txt).
