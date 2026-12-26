#Requires -RunAsAdministrator
# Run on VM1: enable audit policy, create lab users, allow SMB

# Logon, Account Lockout, Process Creation, User Account Management, Security Group Management
$guids = '9215', '9217', '922B', '9235', '9237'
foreach ($g in $guids) {
    auditpol /set /subcategory:"{0CCE$g-69AE-11D9-BED3-505054503030}" /success:enable /failure:enable
}

# Include command line in event 4688
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System\Audit" /v ProcessCreationIncludeCmdLine_Enabled /t REG_DWORD /d 1 /f

# Fake lab accounts
net user labuser "Lab@Pass123" /add
net user labuser2 "Lab@Pass456" /add

netsh advfirewall firewall set rule group="File and Printer Sharing" new enable=Yes
