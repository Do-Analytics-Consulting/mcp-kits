@echo off
chcp 65001 > nul
echo Iniciando configuração do Databricks MCP...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0configurar_databricks.ps1"
pause
