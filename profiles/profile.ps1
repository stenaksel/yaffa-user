# FYI: This profile file is not only for YAFFA stuff, just stored here for local user together with needed YAFFA settings
# Shared PowerShell profile, dot-sourced by the identical stub profiles of both
#   PowerShell 7:            Documents\PowerShell\Microsoft.PowerShell_profile.ps1
#   Windows PowerShell 5.1:  Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1
# Keep it 5.1-compatible (and ASCII-only, 5.1 reads BOM-less files as ANSI).
# Dot-source all the way, so functions and aliases stay in the shell.
Write-Host "==== Sten Aksel Shared PowerShell profile start (.yaffa-user 1.des.) ===="

# Debug helpers: COL_* colors, _alert and dbg_function (must be loaded before the YAFFA configuration)
. (Join-Path $PSScriptRoot 'dbg/dbg-helper.ps1')

_alert "----------------------"

# ==== Sten Aksel YAFFA configuration: ====
Write-Host " Configuration:"
_alert "----------------------"

#$env:YAFFA_INCL = 'default, tdd, yaffa, yaffa-dev'
#$env:YAFFA_INCL = 'none'
#$env:YAFFA_INCL = 'default'
$env:YAFFA_HOME_FOLDER = Join-Path $HOME 'code/YAFFA'       # yaffa "home" source code root folder
$env:YAFFA_USER_FOLDER = Join-Path $HOME '.yaffa-user'      # my own YAFFA config, and its generated gen/
# Load the gen/ generated into the user folder (the repo's gen/ plus my own config), not the repo's gen/
$yaffaImportFile = Join-Path $env:YAFFA_USER_FOLDER 'gen\ps1-stuff\func\yaffa-incl.ps1'
#$yaffaImportFile = Join-Path $env:YAFFA_HOME_FOLDER '/docs/fragments/yaffa-incl.ps1'
#$yaffaImportFile = Join-Path $env:YAFFA_HOME_FOLDER '\docs\fragments\add-yaffa-frag-ps1.ps1' # the README's setup snippet (loads the repo's gen/)
#$yaffaImportFile = Join-Path $HOME '.yaffa-user\gen\ps1-stuff\func\yaffa-incl.ps1'
#$yaffaImportFile = Join-Path $HOME '.yaffa-user\gen\ps1-stuff\func\yaffa-incl.ps1'

Write-Host "   PowerShell version: $($PSVersionTable.PSVersion) "
Write-Host "   PowerShell profile: $profile"
Write-Host "   SAH shared profile: $PSCommandPath"
Write-Host "    YAFFA_HOME_FOLDER: $env:YAFFA_HOME_FOLDER"
Write-Host "    YAFFA_USER_FOLDER: $env:YAFFA_USER_FOLDER"
Write-Host "    ChocolateyInstall: $env:ChocolateyInstall"
Write-Host "----------------------"
Write-Host "  Add YAFFA by import: $yaffaImportFile"
Write-Host "----------------------"
. "$yaffaImportFile"
Write-Host "----------------------"
Remove-Variable yaffaImportFile

Write-Host ""
Write-Host "----------------------"
Write-Host "Now adding " -NoNewline
#Write-Host ""
Invoke-Expression (& { (zoxide init powershell | Out-String) })
zoxide --help
Write-Host "----------------------"

# Import the Chocolatey Profile that contains the necessary code to enable
# tab-completions to function for `choco`.
# Be aware that if you are missing these lines from your profile, tab completion
# for `choco` will not function.
# See https://ch0.co/tab-completion for details.
$ChocolateyProfile = "$env:ChocolateyInstall\helpers\chocolateyProfile.psm1"
if (Test-Path($ChocolateyProfile)) {
    Import-Module "$ChocolateyProfile"
}

Write-Host "Configure prompt with git settings ... "

# Configure prompt with a git branch, e.g. "PS C:\...\YAFFA (wip)>" -- path in yellow, branch in cyan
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

Write-Host "==== Sten Aksel Shared PowerShell profile end ===="
Write-Host ""
