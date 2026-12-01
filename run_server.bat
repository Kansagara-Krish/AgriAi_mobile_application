@echo off
title AgriAI Local Backend Server
echo Starting AgriAI Backend on Local Machine...
cd /d "%~dp0backend"
"..\..\cnn_env\Scripts\python.exe" run_local_server.py
pause
