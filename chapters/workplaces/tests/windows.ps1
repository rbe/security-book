# Proves: the measurements, a second account for administration, the test file for the virus
#   protection with and without an exclusion, the rule for Office in the settings, BitLocker with a
#   recovery key on a virtual disk, the version of the system, the setting for the screen lock.
# Not covered: whether the screen really locks (that needs a restart and ten minutes), the Office rule with a real macro, Windows Home, administrator protection.
# A Windows Server does not have BitLocker until it is installed: those checks are left out there.

function Typed([string]$Text) { [scriptblock]::Create((Commands $Text)) }
$measure = (Commands 'Get-MpComputerStatus | Format-List') -split "`n(?=Get-|net )"
foreach ($command in $measure | Where-Object { $_ -notlike 'Get-BitLocker*' }) {
    Has ($command -split "`n")[0] '\S' ([scriptblock]::Create($command))
}
Has 'the preset of the minimum length' 'Minimum password length:\s+0' { net accounts }
net accounts /minpwlen:12 /maxpwage:unlimited | Out-Null
Has 'now 12' 'Minimum password length:\s+12' { net accounts }
Has 'and no forced change' 'Maximum password age \(days\):\s+Unlimited' { net accounts }

$system = Commands 'Win32_OperatingSystem'
Has 'the system and its version' '(?s)Windows.*\d\dH\d' ([scriptblock]::Create($system))
. ([scriptblock]::Create($system)) | Out-Null
$lock = (Commands 'Name InactivityTimeoutSecs -Value 600') -split "`n" | Where-Object { $_ -notlike 'Restart-Computer*' }
Works 'the screen lock is set' ([scriptblock]::Create($lock -join "`n"))
Is 'and can be read' '600' { (Get-ItemProperty $policy).InactivityTimeoutSecs }

$pw = ConvertTo-SecureString "Probe-$([guid]::NewGuid())" -AsPlainText -Force
New-LocalUser mira -Password $pw | Out-Null
Add-LocalGroupMember -SID S-1-5-32-544 -Member mira
$accounts = (Commands 'New-LocalUser localadmin') -split "`n" | Select-Object -Skip 1
Works 'the accounts' ([scriptblock]::Create($accounts -join "`n"))
$members = (Get-LocalGroupMember -SID S-1-5-32-544).Name -join ' '
Has 'localadmin is an administrator' 'localadmin' { $members }
Is 'mira is not' 'False' { $members -match 'mira' }

$status = Get-MpComputerStatus
Write-Host "      Defender: $($status.AMRunningMode), real-time protection $($status.RealTimeProtectionEnabled)"
if ($status.RealTimeProtectionEnabled) {
    $create, $read, $threat = (Commands 'Get-MpThreat | Format-List ThreatName') -split "`n(?=Get-)"
    $excluded = (Get-MpPreference).ExclusionPath
    Write-Host "      excluded: $excluded"
    Add-MpPreference -ExclusionPath 'C:\'
    Start-Sleep 5
    . ([scriptblock]::Create($create)) | Out-Null
    Has 'with an exclusion the file can be read' 'EICAR' ([scriptblock]::Create($read))
    Has 'the list names it' 'C:\\' (Typed '(Get-MpPreference).ExclusionPath')
    foreach ($path in @('C:\') + $excluded | Where-Object { $_ }) { Remove-MpPreference -ExclusionPath $path }
    Start-Sleep 5
    Remove-Item -Recurse -Force C:\check
    . ([scriptblock]::Create($create)) 2>&1 | Out-Null
    Start-Sleep 5
    Has 'without it the file cannot be read' 'virus|Cannot find path' ([scriptblock]::Create($read))
    Start-Sleep 20
    Has 'the threat' 'EICAR_Test_File' ([scriptblock]::Create($threat))
    Has 'the event 1116' '1116' {
        Get-WinEvent -FilterHashtable @{ LogName = 'Microsoft-Windows-Windows Defender/Operational'; Id = 1116 } -MaxEvents 1 | Format-List Id }
    Has 'the rule for Office' 'd4f940ab-401b-4efc-aadc-ad5f3c50688a' (Typed 'AttackSurfaceReductionRules_Ids $rule')
}

if (Get-Command Enable-BitLocker -ErrorAction SilentlyContinue) {
    # A virtual disk stands for the USB stick
    "create vdisk file=$env:TEMP\stick.vhdx maximum=300`nselect vdisk file=$env:TEMP\stick.vhdx`nattach vdisk`ncreate partition primary`nformat fs=ntfs quick`nassign letter=T" |
        Set-Content "$env:TEMP\stick.txt"
    diskpart /s "$env:TEMP\stick.txt" | Out-Null
    $on, $lock, $unlock = (Commands 'Enable-BitLocker T:') -split "`n(?=Lock-|Unlock-)"
    . ([scriptblock]::Create($on)) *>&1 | Out-Null
    for ($i = 0; $i -lt 60 -and (Get-BitLockerVolume T:).VolumeStatus -ne 'FullyEncrypted'; $i++) { Start-Sleep 2 }
    $key = ((Get-BitLockerVolume T:).KeyProtector | Where-Object RecoveryPassword).RecoveryPassword
    Has 'manage-bde shows the recovery key' $key { manage-bde -protectors -get T: }
    Has 'locked: the file is not there' '(?m)^False\s*$' ([scriptblock]::Create($lock))
    Has 'opened with the recovery key alone' '(?m)^hello\s*$' ([scriptblock]::Create($unlock.Replace('257807-098197-...', $key)))
}
if (Get-Command winget -ErrorAction SilentlyContinue) {
    Has 'winget upgrade' '\S' { winget upgrade --accept-source-agreements --disable-interactivity }
}
