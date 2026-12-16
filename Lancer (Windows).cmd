@echo off
rem Notes du manche : ouvre l app sans rien installer.
start "" powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0outils\serveur.ps1"
