# Debug helpers shared by the PowerShell profile (profile.ps1 dot-sources this file) -- PowerShell versions
# of the helpers in bashrc.sh: the COL_* color constants, _alert and dbg_function.
# Keep it 5.1-compatible and ASCII-only, like profile.ps1. Safe to dot-source more than once.
# Tests: dbg-helper.Tests.ps1 (Invoke-Pester .\profiles\dbg\dbg-helper.Tests.ps1 -Output Detailed)

# Color constants, same as COL_* in bashrc.sh. Usage: Write-Host "$COL_YELLOW warning$COL_"
# [char]27 = ESC (5.1 has no `e escape). Skip the whole block when already assigned (profile dot-sourced twice).
# Test-Path, not Get-Variable -ErrorAction SilentlyContinue: that still records 'Cannot find a variable' in $Error.
if (-not (Test-Path Variable:Global:COL_)) {
    $esc = [char]27
    @{
        COL_       = "$esc[0m"             # No Color (reset)
        COL_WHITE  = "$esc[38;5;255m"
        COL_GRAY   = "$esc[1;38;5;244m"    # bold + gray (adjust 245-247 for lighter)
        COL_YELLOW = "$esc[38;5;220m"
        COL_CYAN   = "$esc[1;38;5;44m"     # bold + cyan
        COL_BLUE   = "$esc[38;5;39m"
        COL_RED    = "$esc[38;5;196m"
        COL_ALERT  = "$esc[1;38;5;196m"
        COL_GREEN  = "$esc[38;5;34m"       # medium green
    }.GetEnumerator() | ForEach-Object {
        Set-Variable -Name $_.Key -Value $_.Value -Scope Global -Option ReadOnly
    }
    Remove-Variable esc
}

# Same as _alert in bashrc.sh: ' <angry emoji><COL_ALERT> <message><COL_>' + newline.
# Takes a printf-style format: %s/%d/%b are replaced in order by the following args, \t and \n are expanded.
# Usage: _alert 'Could not find %s in %s!' $file $folder
function _alert {
    param([string]$Format = '', [Parameter(ValueFromRemainingArguments)][object[]]$Arguments)
    $next = @{ i = 0 } # hashtable, so the callback below can advance the counter
    $msg = [regex]::Replace($Format, '%[sdb]', [System.Text.RegularExpressions.MatchEvaluator] {
            param($m)
            if ($next.i -lt $Arguments.Count) { "$($Arguments[$next.i++])" } else { '' }
        })
    $msg = $msg.Replace('\t', "`t").Replace('\n', "`n")
    $emoji = [char]::ConvertFromUtf32(0x1F621) # angry face (kept as code point: this file must stay ASCII-only)
    Write-Host " $emoji$COL_ALERT $msg$COL_"
}

# Same as dbg_function in bashrc.sh: call it first thing in a function to show who that function is,
# where it was called from, and the whole call chain:
#   ' outer (call @ my-script.ps1:12) [Stack:  -> outer -> my-script.ps1]'
# 'prompt' means it was called from the command line. A script's top level is shown by its file name.
function dbg_function {
    # Get-PSCallStack: [0] = dbg_function, [1] = caller, [2] = grand-caller, ...
    $frames = @(Get-PSCallStack | Select-Object -Skip 1)
    if (-not $frames) { return }
    $names = foreach ($frame in $frames) {
        if ($frame.FunctionName -eq '<ScriptBlock>' -and $frame.ScriptName) { Split-Path -Leaf $frame.ScriptName }
        else { $frame.FunctionName }
    }
    # The grand-caller's current line is where the caller was called (like BASH_SOURCE[2]:BASH_LINENO[1])
    $from = if ($frames.Count -gt 1 -and $frames[1].ScriptName) {
        '{0}:{1}' -f (Split-Path -Leaf $frames[1].ScriptName), $frames[1].ScriptLineNumber
    } else { 'prompt' }
    $stack = ($names | ForEach-Object { " -> $_" }) -join ''
    Write-Host (' {0} (call @ {1}) [Stack: {2}]' -f @($names)[0], $from, $stack)
}
