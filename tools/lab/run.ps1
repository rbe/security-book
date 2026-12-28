# Runs the test of one chapter on a Windows computer that is thrown away afterwards: it changes
# accounts, firewall, virus protection and disks. Needs an administrator.
# usage: run.ps1 -Label host-firewalls -Throwaway
param([Parameter(Mandatory)][string]$Label, [switch]$Throwaway)

if (-not $Throwaway) { throw 'This test changes the computer. Use one that you throw away, and add -Throwaway.' }
$ErrorActionPreference = 'Continue'
$Book = Split-Path (Split-Path $PSScriptRoot)
$Chapter = "$Book/chapters/$Label/content/$Label.md"
if (-not (Test-Path $Chapter)) { $Chapter = "$Book/chapters/$Label/content/$Label.de.md" }
. "$PSScriptRoot/check.ps1"

Write-Host "=== ${Label}: windows ($((Get-CimInstance Win32_OperatingSystem).Caption), build $([Environment]::OSVersion.Version.Build))"
. "$Book/chapters/$Label/tests/windows.ps1"
if ($checks -eq 0) { Write-Result 'windows.ps1 checked something' $false '' }
Write-Host "=== ${Label}: $failed failed"
exit [int]($failed -gt 0)
