@echo off
rem MY (Turn Based) Dungeon Run - opens the game in its own Edge window, like a game program:
rem   --app            no tabs, no address bar, its own taskbar button
rem   --user-data-dir  its own Edge profile, so the flags below always apply (Edge ignores new flags
rem                    when a normal Edge window is already open) and your normal Edge is not changed
rem   GPU flags        graphics acceleration for this window only, nothing permanent
set "URL=https://twiceswords.github.io/medieval-cities/dungeon/"
set "PROFILE=%LOCALAPPDATA%\MY_Dungeon_Run\EdgeProfile"
set "EDGE=%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
if not exist "%EDGE%" set "EDGE=%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"
if not exist "%EDGE%" ( echo Microsoft Edge was not found. & pause & exit /b 1 )
start "" "%EDGE%" --app="%URL%" --user-data-dir="%PROFILE%" --start-maximized --ignore-gpu-blocklist --enable-gpu-rasterization --enable-zero-copy --no-first-run --no-default-browser-check
