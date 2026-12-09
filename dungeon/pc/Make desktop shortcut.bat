@echo off
rem Makes a "MY Dungeon Run" shortcut on your desktop (and in the Start menu) that opens the game window directly.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0make-shortcut.ps1"
pause
