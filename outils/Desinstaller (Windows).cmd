@echo off
rem Notes du manche : retire les raccourcis du Bureau et du menu Demarrer.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0outils\installer.ps1" -Retirer
