@echo off
cd /d "%~dp0"
powershell -ExecutionPolicy Bypass -File "%~dp0configurar_powerbi_report_mcp.ps1"
pause
