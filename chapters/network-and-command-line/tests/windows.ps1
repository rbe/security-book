# Proves: the commands for Windows about addresses, routes, ports and programs, and the own door on
#   port 8000.
# The exception for PowerShell is made by hand here, as the question of the firewall would make it.
# Not covered: ping, a second device, the question of the firewall itself.

foreach ($row in Rows '| Windows |' | Where-Object { $_[1] -like 'Get-*' }) {
    Has $row[1] '\S' ([scriptblock]::Create($row[1]))
}
foreach ($row in Rows '| ' | Where-Object { $_.Count -eq 5 -and $_[2] -match '^[A-Z][a-z]+-' }) {
    Has "$($row[0]): $($row[2])" '\S' ([scriptblock]::Create($row[2].Replace('NAME', 'www.example.org').Replace('ADDRESS', '127.0.0.1')))
}
Has 'the list with programs' 'svchost' ([scriptblock]::Create((Commands 'Select-Object LocalAddress, LocalPort')))

. ([scriptblock]::Create(((Commands '$door.Start()') -split "`n" | Select-Object -First 2) -join "`n"))
Is 'nobody at the door' 'False' { $door.Pending() }
Has 'the port is open' 'True' { (Test-NetConnection 127.0.0.1 -Port 8000).TcpTestSucceeded }
$visitor = [Net.Sockets.TcpClient]::new('127.0.0.1', 8000)
Is 'somebody at the door' 'True' { $door.Pending() }
$visitor.Dispose()
$door.Stop()
Has 'the port is closed' 'False' { (Test-NetConnection 127.0.0.1 -Port 8000 -WarningAction SilentlyContinue).TcpTestSucceeded }

$self = (Get-Process -Id $PID).Path
New-NetFirewallRule -DisplayName 'Door of the exercise' -Direction Inbound -Program $self -Action Allow | Out-Null
$remove = [scriptblock]::Create((Commands '$exceptions | Remove-NetFirewallRule'))
Has 'the exception for PowerShell is listed' 'Door of the exercise' $remove
Is 'and it is gone' '0' { @(Get-NetFirewallRule -DisplayName 'Door of the exercise' -ErrorAction SilentlyContinue).Count }
