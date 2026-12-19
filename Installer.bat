@echo off
chcp 65001 >nul
title God Hand PC Kit - Installation
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\installer.ps1" %*
if errorlevel 1 pause
