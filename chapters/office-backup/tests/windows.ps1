# Proves: restic from the first copy to the way back, also for a file that is open, and the folder
#   for the drive letter, and a network folder. A folder stands for the USB disk.
# Not covered: installing with winget, online storage, a share on a Windows server, a real NAS and
#   signing in to it with "net use".

$version = '0.20.0'
Invoke-WebRequest "https://github.com/restic/restic/releases/download/v$version/restic_${version}_windows_amd64.zip" -OutFile "$env:TEMP\restic.zip"
Expand-Archive -Force "$env:TEMP\restic.zip" "$env:TEMP\restic"
Set-Alias restic (Get-ChildItem "$env:TEMP\restic\*.exe").FullName

New-Item -ItemType Directory C:\Projects\North, C:\disk | Out-Null
1..5 | ForEach-Object { "Plan $_" | Set-Content "C:\Projects\North\plan$_.txt" }
$weekly = (Commands 'net use \\nas\office /user') -split "`n"
. ([scriptblock]::Create(($weekly | Where-Object { $_ -like '$env:RESTIC_REPOSITORY*' }).Replace('E:\', 'C:\disk\')))
$env:RESTIC_PASSWORD = 'test'
Has 'a new repository' 'created restic repository' { restic init }
$open = [IO.File]::Open('C:\Projects\North\plan1.txt', 'Open', 'ReadWrite', 'None')
Has 'an open file is a problem' 'plan1.txt' { restic backup C:\Projects }
Has 'not with --use-fs-snapshot' 'creating VSS snapshot|Files:\s+[0-9]+ new' { restic backup --use-fs-snapshot C:\Projects }
$open.Close()
Has 'all five files are in it' 'plan1.txt[\s\S]*plan5.txt' { restic ls latest }
'encrypted' | Set-Content C:\Projects\North\plan2.txt
Remove-Item C:\Projects\North\plan5.txt
Has 'the damage shows in the numbers' 'Files:\s+0 new,\s+1 changed' { restic backup --use-fs-snapshot C:\Projects }
$snapshots = restic snapshots --json | ConvertFrom-Json
Has 'restic diff' '-\s+/C/Projects/North/plan5.txt' { restic diff $snapshots[-2].short_id $snapshots[-1].short_id }
Has 'restic restore' 'Restored' { restic restore $snapshots[-2].short_id --target C:\restored }
Is 'the drive is a folder' 'Plan 5' { Get-Content C:\restored\C\Projects\North\plan5.txt }
Has 'the check' 'no errors were found' { restic check --read-data-subset=5% }
Works 'removing old versions' ([scriptblock]::Create(($weekly | Where-Object { $_ -like 'restic forget*' })))

# A share on this computer stands for the NAS that is the file server
New-SmbShare -Name office -Path C:\Projects -ReadAccess "$env:USERDOMAIN\$env:USERNAME" | Out-Null
$backup = $weekly | Where-Object { $_ -like 'restic backup*' }
Has 'restic reads a network folder' 'snapshot [0-9a-f]+ saved' ([scriptblock]::Create($backup.Replace('\\nas', '\\localhost')))
Has 'and the files are in it' 'plan1.txt' { restic ls latest }
