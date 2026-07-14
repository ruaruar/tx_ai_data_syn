@echo off
REM 启动器：用 Bypass 调起 bootstrap.ps1，规避本机 PowerShell 执行策略限制。
powershell -ExecutionPolicy Bypass -File "%~dp0bootstrap.ps1" %*
