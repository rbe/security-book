# Proves: restic from the first copy to the way back, also for a file that is open, and the folder
#   for the drive letter. A folder stands for the USB disk.
# Not covered: installing with winget, online storage, a share on a Windows server.

$version = '0.20.0'
$kind = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'arm64' } else { 'amd64' }
Invoke-WebRequest "https://github.com/restic/restic/releases/download/v$version/restic_${version}_windows_$kind.zip" -OutFile "$env:TEMP\restic.zip"
Expand-Archive -Force "$env:TEMP\restic.zip" "$env:TEMP\restic"
Set-Alias restic (Get-ChildItem "$env:TEMP\restic\*.exe").FullName

New-Item -ItemType Directory C:\Projekte\Nord, C:\platte | Out-Null
1..5 | ForEach-Object { "Plan $_" | Set-Content "C:\Projekte\Nord\plan$_.txt" }
. ([scriptblock]::Create((Commands '$env:RESTIC_REPOSITORY').Replace('E:\', 'C:\platte\')))
$env:RESTIC_PASSWORD = 'test'
Has 'a new repository' 'created restic repository' { restic init }
$open = [IO.File]::Open('C:\Projekte\Nord\plan1.txt', 'Open', 'ReadWrite', 'None')
Has 'an open file is a problem' 'plan1.txt' { restic backup C:\Projekte }
Has 'not with --use-fs-snapshot' 'creating VSS snapshot|Files:\s+[0-9]+ new' { restic backup --use-fs-snapshot C:\Projekte }
$open.Close()
Has 'all five files are in it' 'plan1.txt[\s\S]*plan5.txt' { restic ls latest }
'verschluesselt' | Set-Content C:\Projekte\Nord\plan2.txt
Remove-Item C:\Projekte\Nord\plan5.txt
Has 'the damage shows in the numbers' 'Files:\s+0 new,\s+1 changed' { restic backup --use-fs-snapshot C:\Projekte }
$snapshots = restic snapshots --json | ConvertFrom-Json
Has 'restic diff' '-\s+/C/Projekte/Nord/plan5.txt' { restic diff $snapshots[-2].short_id $snapshots[-1].short_id }
Has 'restic restore' 'Restored' { restic restore $snapshots[-2].short_id --target C:\zurueck }
Is 'the drive is a folder' 'Plan 5' { Get-Content C:\zurueck\C\Projekte\Nord\plan5.txt }
Has 'the check' 'no errors were found' { restic check --read-data-subset=5% }
Works 'removing old versions' { restic forget --keep-within 90d --prune }
