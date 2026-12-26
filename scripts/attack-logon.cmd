@echo off
rem Run on VM2. Usage: attack-logon.cmd IP_VM1
if "%~1"=="" (
  echo Usage: %~nx0 IP_VM1
  exit /b 1
)
for /L %%i in (1,1,6) do net use \\%1\IPC$ /user:%1\labuser WrongPass%%i
net use \\%1\IPC$ /user:%1\labuser2 WrongPass
net use \\%1\IPC$ /user:%1\nosuchuser WrongPass
net use \\%1\IPC$ /user:%1\labuser Lab@Pass123
net use \\%1\IPC$ /delete
