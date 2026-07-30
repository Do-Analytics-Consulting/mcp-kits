@echo off
chcp 65001 > nul
echo Iniciando configuração do Power BI Modeling MCP...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0configurar_powerbi_modeling.ps1"
pause
