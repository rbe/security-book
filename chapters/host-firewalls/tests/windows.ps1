# Proves: the commands for the Windows firewall and what they set.
# Not covered: the effect of the rules, measured from a second computer.

function Typed([string]$Text) { [scriptblock]::Create((Commands $Text)) }
Has 'the preset' 'NotConfigured|Block' (Typed 'Select-Object Name, Enabled, DefaultInboundAction, LogBlocked')
Works 'the task' (Typed 'New-NetFirewallRule -DisplayName "SSH from Jonas"')
Is 'incoming connections are blocked in all profiles' 'Block Block Block' { (Get-NetFirewallProfile).DefaultInboundAction -join ' ' }
Is 'the rules for ping' '8 128' { ((Get-NetFirewallRule -DisplayName 'Ping', 'Ping, IPv6' | Get-NetFirewallPortFilter).IcmpType | Sort-Object { [int]$_ }) -join ' ' }
$rule = Get-NetFirewallRule -DisplayName 'SSH from Jonas'
Is 'the rule is for one address' '192.168.10.20' { ($rule | Get-NetFirewallAddressFilter).RemoteAddress }
Is 'and one port' '22' { ($rule | Get-NetFirewallPortFilter).LocalPort }

New-NetFirewallRule -DisplayName 'SSH old' -Direction Inbound -Protocol TCP -LocalPort 22 -Action Allow | Out-Null
$search, $disable = (Commands 'NAME OF THE OLD RULE') -split "`n(?=Disable)"
Has 'the search finds the older, wider rule' 'SSH old' ([scriptblock]::Create($search))
Works 'switching it off' ([scriptblock]::Create($disable.Replace('NAME OF THE OLD RULE', 'SSH old')))
Is 'it is off' 'False' { (Get-NetFirewallRule -DisplayName 'SSH old').Enabled }
New-NetFirewallRule -DisplayName 'Share, wide' -Direction Inbound -Protocol TCP -LocalPort 445 -Action Allow | Out-Null
New-NetFirewallRule -DisplayName 'Web, wide' -Direction Inbound -Protocol TCP -LocalPort 80 -Action Allow | Out-Null
Has 'the workplace: the exceptions are found' 'Share, wide' (Typed '$doors | Set-NetFirewallRule')
Is 'no exception for these ports is open to others' '' {
    $ports = '139', '445', '3389', '5985', '5986'
    (Get-NetFirewallRule -Direction Inbound -Action Allow |
        Where-Object { ($_ | Get-NetFirewallPortFilter).LocalPort | Where-Object { $_ -in $ports } } |
        Where-Object { ($_ | Get-NetFirewallAddressFilter).RemoteAddress -ne '192.168.10.20' }).DisplayName -join ', ' }
Is 'the wide share is for one address now' '192.168.10.20' { (Get-NetFirewallRule -DisplayName 'Share, wide' | Get-NetFirewallAddressFilter).RemoteAddress }
Is 'other exceptions stay' 'Any' { (Get-NetFirewallRule -DisplayName 'Web, wide' | Get-NetFirewallAddressFilter).RemoteAddress }
Remove-NetFirewallRule -DisplayName 'Share, wide', 'Web, wide'
Works 'the log' (Typed 'Set-NetFirewallProfile -All -LogBlocked True')
Is 'it is on in all profiles' 'True True True' { (Get-NetFirewallProfile).LogBlocked -join ' ' }
Is 'in the printed place' '%systemroot%\system32\LogFiles\Firewall\pfirewall.log' { (Get-NetFirewallProfile -Name Public).LogFileName }
Has 'the older command' 'Ok\.' (Typed 'netsh advfirewall firewall add rule')
Has 'saving the rules' 'Ok\.' { netsh advfirewall export "$env:TEMP\rules.wfw" }
Remove-NetFirewallRule -DisplayName 'SSH from Jonas', 'SSH old', 'Ping', 'Ping, IPv6'
