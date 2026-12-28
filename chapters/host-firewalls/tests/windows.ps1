# Proves: the commands for the Windows firewall and what they set.
# Not covered: the effect of the rules, measured from a second computer.

function Typed([string]$Text) { [scriptblock]::Create((Commands $Text)) }
Has 'the preset' 'NotConfigured|Block' (Typed 'Select-Object Name, Enabled, DefaultInboundAction, LogBlocked')
Works 'the task' (Typed 'New-NetFirewallRule -DisplayName "SSH from Jonas"')
Is 'incoming connections are blocked in all profiles' 'Block Block Block' { (Get-NetFirewallProfile).DefaultInboundAction -join ' ' }
$rule = Get-NetFirewallRule -DisplayName 'SSH from Jonas'
Is 'the rule is for one address' '192.168.10.20' { ($rule | Get-NetFirewallAddressFilter).RemoteAddress }
Is 'and one port' '22' { ($rule | Get-NetFirewallPortFilter).LocalPort }

New-NetFirewallRule -DisplayName 'SSH old' -Direction Inbound -Protocol TCP -LocalPort 22 -Action Allow | Out-Null
$search, $disable = (Commands 'NAME OF THE OLD RULE') -split "`n(?=Disable)"
Has 'the search finds the older, wider rule' 'SSH old' ([scriptblock]::Create($search))
Works 'switching it off' ([scriptblock]::Create($disable.Replace('NAME OF THE OLD RULE', 'SSH old')))
Is 'it is off' 'False' { (Get-NetFirewallRule -DisplayName 'SSH old').Enabled }
Works 'the log' (Typed 'Set-NetFirewallProfile -All -LogBlocked True')
Is 'it is on in all profiles' 'True True True' { (Get-NetFirewallProfile).LogBlocked -join ' ' }
Is 'in the printed place' '%systemroot%\system32\LogFiles\Firewall\pfirewall.log' { (Get-NetFirewallProfile -Name Public).LogFileName }
Has 'the older command' 'Ok\.' (Typed 'netsh advfirewall firewall add rule')
Has 'saving the rules' 'Ok\.' { netsh advfirewall export "$env:TEMP\regeln.wfw" }
Remove-NetFirewallRule -DisplayName 'SSH from Jonas', 'SSH old'
