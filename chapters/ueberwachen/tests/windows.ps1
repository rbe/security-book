# Proves: a failed login appears under number 4625, a successful one under 4624.
# Not covered: everything else in the chapter, see lab.sh.

auditpol /set /subcategory:'{0CCE9215-69AE-11D9-BED3-505054503030}' /success:enable /failure:enable | Out-Null
net use \\127.0.0.1\IPC$ /user:niemand falsch *>&1 | Out-Null
Start-Sleep 3
Has 'the failed login' '4625' ([scriptblock]::Create((Commands 'Id=4625') + ' | Format-List Id, Message'))
Has 'names the account' 'niemand' ([scriptblock]::Create((Commands 'Id=4625') + ' | Format-List Message'))
Has 'successful ones' '4624' ([scriptblock]::Create((Commands 'Id=4625').Replace('4625', '4624') + ' | Select-Object -First 1'))
