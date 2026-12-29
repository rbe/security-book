# Checks and access to the code blocks of the chapter, for Windows. The counterpart of check.sh.

$script:checks = 0
$script:failed = 0

function Write-Result([string]$Text, [bool]$Passed, [string]$Details) {
    $script:checks++
    if ($Passed) { Write-Host "ok    $Text"; return }
    $script:failed++
    Write-Host "FAIL  $Text"
    ($Details -split "`n" | Select-Object -Last 15) | ForEach-Object { Write-Host "      $_" }
}

# Output { COMMAND }: what it prints. Of an error only the message, because PowerShell also quotes the line
function Output([scriptblock]$Command) {
    try { & $Command *>&1 | ForEach-Object { if ($_ -is [Management.Automation.ErrorRecord]) { "$($_.Exception.Message)" } else { $_ } } | Out-String -Width 300 }
    catch { $_.Exception.Message }
}

# Is TEXT EXPECTED { COMMAND }: the output is exactly this
function Is([string]$Text, [string]$Expected, [scriptblock]$Command) {
    $output = "$(Output $Command)".Trim()
    Write-Result $Text ($output -ceq $Expected) "expected: $Expected`nfound:    $output"
}

# Has TEXT PATTERN { COMMAND }: the output contains this (regular expression)
function Has([string]$Text, [string]$Pattern, [scriptblock]$Command) {
    $output = "$(Output $Command)"
    Write-Result $Text ($output -match $Pattern) "expected: $Pattern`nfound:    $output"
}

# Works TEXT { COMMAND }: the command reports no error
function Works([string]$Text, [scriptblock]$Command) {
    $errors = @()
    $global:LASTEXITCODE = 0
    try { $output = & $Command -ErrorVariable errors 2>&1 | Out-String } catch { $errors += $_ }
    $passed = $errors.Count -eq 0 -and $global:LASTEXITCODE -eq 0 -and $output -notmatch 'FullyQualifiedErrorId'
    Write-Result $Text $passed "$output $errors"
}

# Commands TEXT: what is typed in the one code block of the chapter that contains this text
function Commands([string]$Text) {
    $source = Get-Content -Raw -Encoding utf8 $Chapter
    $blocks = @([regex]::Matches($source, '(?ms)^```[^\r\n]*\r?\n(.*?)^```') | ForEach-Object { $_.Groups[1].Value } |
        Where-Object { $_.Contains($Text) })
    if ($blocks.Count -ne 1) { Write-Result "one code block contains: $Text" $false "found: $($blocks.Count)"; return '' }
    $more = $false
    $typed = foreach ($line in $blocks[0] -split '\r?\n') {
        if ($line -match '^PS> ') { $line = $line.Substring(4) } elseif (-not $more) { continue }
        $more = $line -match '[|`,+]\s*$'
        $line
    }
    $typed -join "`n"
}

# Rows TEXT: the cells of all table rows that start with this text, without backticks
function Rows([string]$Text) {
    Get-Content -Encoding utf8 $Chapter | Where-Object { $_.StartsWith($Text) } |
        ForEach-Object { , ($_.Trim('| ') -split '\s*\|\s*' | ForEach-Object { $_.Replace('`', '') }) }
}
