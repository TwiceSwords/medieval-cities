# Makes "MY Dungeon Run" shortcuts (desktop + Start menu) that open the game in its own Edge app window with graphics acceleration.
$url = 'https://twiceswords.github.io/medieval-cities/dungeon/'
$profileDir = Join-Path $env:LOCALAPPDATA 'MY_Dungeon_Run\EdgeProfile'
$edge = @("${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe", "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $edge) { Write-Host 'Microsoft Edge was not found.'; exit 1 }
$edgeArgs = "--app=$url --user-data-dir=`"$profileDir`" --start-maximized --ignore-gpu-blocklist --enable-gpu-rasterization --enable-zero-copy --no-first-run --no-default-browser-check"
$ws = New-Object -ComObject WScript.Shell
foreach ($dir in @([Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('Programs'))) {
  $lnk = $ws.CreateShortcut((Join-Path $dir 'MY Dungeon Run.lnk'))
  $lnk.TargetPath = $edge
  $lnk.Arguments = $edgeArgs
  $lnk.WorkingDirectory = Split-Path $edge
  $lnk.IconLocation = "$edge,0"
  $lnk.Description = 'MY (Turn Based) Dungeon Run'
  $lnk.Save()
  Write-Host "Made: $(Join-Path $dir 'MY Dungeon Run.lnk')"
}
