@echo off
chcp 65001 >nul
title LANTERN ANIME STUDIO - Local Video Engine Setup
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0setup_lantern_engine.ps1"
pause
