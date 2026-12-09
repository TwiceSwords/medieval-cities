@echo off
rem MY (Turn Based) Dungeon Run - makes a "MY Dungeon Run" shortcut on the desktop and in the Start menu.
rem The shortcut opens the game in its own Edge app window (no tabs, no address bar) with graphics acceleration
rem for that window only, using its own Edge profile in %LOCALAPPDATA%\MY_Dungeon_Run. Nothing else is changed.
powershell -NoProfile -ExecutionPolicy Bypass -Command "$u='https://twiceswords.github.io/medieval-cities/dungeon/'; $p=Join-Path $env:LOCALAPPDATA 'MY_Dungeon_Run\EdgeProfile'; $e=@((Join-Path ${env:ProgramFiles(x86)} 'Microsoft\Edge\Application\msedge.exe'),(Join-Path $env:ProgramFiles 'Microsoft\Edge\Application\msedge.exe')) | Where-Object { Test-Path $_ } | Select-Object -First 1; if (-not $e) { Write-Host 'Microsoft Edge was not found.'; exit 1 }; $q=[char]34; $a='--app='+$u+' --user-data-dir='+$q+$p+$q+' --start-maximized --ignore-gpu-blocklist --enable-gpu-rasterization --enable-zero-copy --no-first-run --no-default-browser-check'; $w=New-Object -ComObject WScript.Shell; foreach ($d in @([Environment]::GetFolderPath('Desktop'),[Environment]::GetFolderPath('Programs'))) { $f=Join-Path $d 'MY Dungeon Run.lnk'; $l=$w.CreateShortcut($f); $l.TargetPath=$e; $l.Arguments=$a; $l.WorkingDirectory=(Split-Path $e); $l.IconLocation=$e+',0'; $l.Description='MY (Turn Based) Dungeon Run'; $l.Save(); Write-Host ('Made: '+$f) }"
echo.
echo Done. Double-click "MY Dungeon Run" on your desktop to play.
pause
