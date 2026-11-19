# Shared PowerShell profile, dot-sourced by the identical stub profiles of both
#   PowerShell 7:            Documents\PowerShell\Microsoft.PowerShell_profile.ps1
#   Windows PowerShell 5.1:  Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1
# Keep it 5.1-compatible (and ASCII-only, 5.1 reads BOM-less files as ANSI).
# Dot-source all the way, so functions and aliases stay in the shell.

# Configure prompt with a git branch, e.g. "PS C:\...\YAHFFA (wip)>" -- path in yellow, branch in cyan
function prompt {
    $path = $PWD.Path.Replace($HOME, '~')
    $branch = git rev-parse --abbrev-ref HEAD 2>$null

    Write-Host "PS " -NoNewline
    Write-Host $path -NoNewline -ForegroundColor Yellow
    if ($branch) {
        Write-Host " ($branch)" -NoNewline -ForegroundColor Cyan
    }
    "$('>' * ($NestedPromptLevel + 1)) "
}

## ==== YAFFA config start ====
#Write-Host "YAFFA config start!"
## YAFFA: This "dot-sourced setup" should work for both Windows PowerShell and PowerShell 7
## Dot-sourced all the way, so its functions and aliases stay in the shell.
##$env:YAFFA_USER_FOLDER = "$HOME/code/YAFFA/"
#$env:YAFFA_USER_FOLDER = "$HOME/.yaffa"
#. "$env:YAFFA_USER_FOLDER/gen/ps1-stuff/func/incl.ps1"
#Write-Host "YAFFA config end!"
## ==== YAFFA config end ====

# ==== Sten Aksel YAFFA PowerShell importer ====
#$env:YAFFA_INCL = 'default, yaffa, yaffa-dev'
$env:YAFFA_HOME_FOLDER = Join-Path $HOME 'code/YAFFA'       # yaffa "home" source code root folder
#$yaffaImportFile = Join-Path $env:YAFFA_HOME_FOLDER '/yaffa_importer.ps1'
$yaffaImportFile = Join-Path $env:YAFFA_HOME_FOLDER '/docs/fragment/init-ps1.ps1'

Write-Host "PowerShell version: $($PSVersionTable.PSVersion) "
Write-Host "PowerShell profile: $profile"
Write-Host " adding YAFFA with: $yaffaImportFile"
. "$yaffaImportFile"
Remove-Variable yaffaImportFile
Write-Host "==== Sten Aksel YAFFA config end ===="
