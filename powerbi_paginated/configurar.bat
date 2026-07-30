@echo off
chcp 65001 > nul
echo Iniciando configuracao do Power BI Paginated MCP (pbirb-mcp)...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0configurar_pbirb_mcp.ps1"
pause