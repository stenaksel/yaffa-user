# Pester tests for the helpers in dbg-helper.ps1 (PowerShell 7).
# Run: Invoke-Pester .\profiles\dbg\dbg-helper.Tests.ps1 -Output Detailed

BeforeAll {
    . "$PSScriptRoot\dbg-helper.ps1"

    $emoji = [char]::ConvertFromUtf32(0x1F621)
    # Write-Host goes to stream 6; use MessageData (Out-String strips ANSI codes in PowerShell 7)
    function Get-AlertText { "$((_alert @args 6>&1).MessageData)" }
    function Get-Expected([string]$msg) { " $emoji$COL_ALERT $msg$COL_" }
}

Describe '_alert' {
    It 'writes a plain message with emoji, alert color and reset' {
        Get-AlertText 'Bash HERE 2' | Should -Be (Get-Expected 'Bash HERE 2')
    }
    It 'fills %s/%d/%b in order' {
        Get-AlertText 'Found %s in %s (%d times) %b' 'a.sh' 'C:\x' 3 'ok' |
            Should -Be (Get-Expected 'Found a.sh in C:\x (3 times) ok')
    }
    It 'leaves a placeholder empty when its argument is missing' {
        Get-AlertText 'Missing: [%s]' | Should -Be (Get-Expected 'Missing: []')
    }
    It 'ignores extra arguments' {
        Get-AlertText 'Only %s' 'one' 'two' | Should -Be (Get-Expected 'Only one')
    }
    It 'expands \t and \n' {
        Get-AlertText 'a\tb\nc' | Should -Be (Get-Expected "a`tb`nc")
    }
    It 'does not treat regex or $ characters in arguments specially' {
        Get-AlertText 'Path: %s' 'C:\$x\(1)' | Should -Be (Get-Expected 'Path: C:\$x\(1)')
    }
    It 'works with no arguments at all' {
        Get-AlertText | Should -Be (Get-Expected '')
    }
    It 'COL_ constants are read-only' {
        { $global:COL_ALERT = 'x' } | Should -Throw
    }
}

Describe 'dbg_function' {
    BeforeAll {
        # A script with known line numbers: outer is called on line 3, inner on line 2 (inside outer)
        $script = Join-Path $TestDrive 'calls.ps1'
        Set-Content $script @(
            'function inner { dbg_function }'
            'function outer { dbg_function; inner }'
            'outer'
        )
        $lines = @(. $script 6>&1 | ForEach-Object { "$($_.MessageData)" })
    }
    It 'shows the caller, the file:line it was called from, and the stack' {
        # The stack goes on through Pester's own frames, so only its start is checked
        $lines[0] | Should -Match ('^' + [regex]::Escape(' outer (call @ calls.ps1:3) [Stack:  -> outer -> calls.ps1 -> '))
    }
    It 'shows the whole call chain for a nested call' {
        $lines[1] | Should -Match ('^' + [regex]::Escape(' inner (call @ calls.ps1:2) [Stack:  -> inner -> outer -> calls.ps1 -> '))
    }
    It 'shows prompt when called from the command line' {
        # Simulate the command line: a fresh runspace with only dbg_function in it
        $ps = [powershell]::Create()
        try {
            $null = $ps.AddScript((Get-Command dbg_function).ScriptBlock.Ast.Extent.Text +
                "`nfunction f { dbg_function }; f 6>&1 | ForEach-Object { `"`$(`$_.MessageData)`" }")
            $ps.Invoke() | Should -Be ' f (call @ prompt) [Stack:  -> f -> <ScriptBlock>]'
        } finally { $ps.Dispose() }
    }
}
