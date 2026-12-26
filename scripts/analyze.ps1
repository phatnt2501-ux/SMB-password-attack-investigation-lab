#Requires -RunAsAdministrator
# Run on VM1: summarize suspicious events from the Security log
param([int]$Hours = 2, [int]$Threshold = 5, [int]$WindowMinutes = 5)

function Get-SecEvent($Id) {
    Get-WinEvent -FilterHashtable @{LogName='Security'; Id=$Id; StartTime=(Get-Date).AddHours(-$Hours)} -ErrorAction SilentlyContinue |
    ForEach-Object {
        $h = [ordered]@{ Time = $_.TimeCreated; Id = $_.Id }
        ([xml]$_.ToXml()).Event.EventData.Data | ForEach-Object { $h[$_.Name] = $_.'#text' }
        [pscustomobject]$h
    }
}

$failed = @(Get-SecEvent 4625)

"`n=== Failed logons (4625) ==="
$failed | Format-Table Time, TargetUserName, IpAddress, LogonType, SubStatus -AutoSize | Out-String

"=== ALERT: $Threshold+ failures from one IP within $WindowMinutes minutes ==="
foreach ($group in ($failed | Group-Object IpAddress)) {
    $events = @($group.Group | Sort-Object Time)
    for ($i = 0; $i -le $events.Count - $Threshold; $i++) {
        $span = $events[$i + $Threshold - 1].Time - $events[$i].Time
        if ($span.TotalMinutes -le $WindowMinutes) {
            $users = ($events.TargetUserName | Sort-Object -Unique) -join ', '
            "IP $($group.Name): $($events.Count) failures, users: $users, first: $($events[0].Time)"
            break
        }
    }
}

"`n=== Network logons (4624, type 3/10) ==="
Get-SecEvent 4624 | Where-Object LogonType -in 3,10 | Format-Table Time, TargetUserName, IpAddress, LogonType -AutoSize | Out-String

"=== Encoded PowerShell (4688) ==="
Get-SecEvent 4688 | Where-Object CommandLine -match '-enc' | Format-List Time, SubjectUserName, ParentProcessName, CommandLine | Out-String

"=== Account changes (4720, 4732, 4740) ==="
Get-SecEvent 4720,4732,4740 | Format-List Time, Id, SubjectUserName, TargetUserName, MemberSid | Out-String
