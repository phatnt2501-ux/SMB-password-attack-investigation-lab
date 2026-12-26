#Requires -RunAsAdministrator
# Run on VM1: privilege escalation and encoded command (harmless: whoami)
net localgroup Administrators labuser /add
powershell -EncodedCommand dwBoAG8AYQBtAGkA
