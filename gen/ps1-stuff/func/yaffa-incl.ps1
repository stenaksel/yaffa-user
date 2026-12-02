# Configure these constants in your PowerShell $PROFILE before dot-sourcing this file:
#
#   $env:YAFFA_USER_FOLDER = "$HOME/.yaffa-user"   # your user folder
#   $env:YAFFA_INCL = 'git, kt, mvn, my'   # optional; omit to load all groups
#   . "$env:YAFFA_USER_FOLDER/gen/ps1-stuff/func/incl.ps1"

<#
.SYNOPSIS
  Print an alert message: ' <angry emoji><COL_ALERT> <message><COL_>' + newline.
.DESCRIPTION
  Same as alert in yaffa-incl.sh. Takes a printf-style format: %s/%d/%b are
  replaced in order by the following args, \t and \n are expanded.
.PARAMETER Format
  The message, with %s/%d/%b placeholders for the following args.
.PARAMETER Arguments
  The values for the placeholders, in order; a missing one is replaced by ''.
.EXAMPLE
  alert 'Could not find %s in %s!' $file $folder
#>
function alert {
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

<#
  .SYNOPSIS
    Shorten a path for display by replacing a leading $HOME with '~'.
  #>
function Format-HomePath
{
    param([string]$Path)
    if (-not $Path)
    {
        return $Path
    }
    $homeDir = $HOME.TrimEnd('\', '/')
    if ( $Path.StartsWith($homeDir, [StringComparison]::OrdinalIgnoreCase))
    {
        $rest = $Path.Substring($homeDir.Length)
        # Only match whole folder names: C:\Users\Sten must not match C:\Users\Stenx
        if ($rest -eq '' -or $rest[0] -in '\', '/')
        {
            return '~' + $rest
        }
    }
    $Path
}


<#
.SYNOPSIS
  Run PowerShell source text, forwarding any extra arguments (re-quoted) as text.
.DESCRIPTION
  $Cmd is source (e.g. "Get-ChildItem -Force"), not a command name --
  Invoke-Expression re-parses it, with any forwarded $args re-quoted and
  appended as text, mirroring bash's `eval "$cmd" "$@"` (PowerShell has no
  direct equivalent: `& [scriptblock]::Create($Cmd) @args` does NOT splice
  $args into the block's own inner commands the way eval does).
  Usage: _YaffaInvoke <cmd> [args...]
.PARAMETER Cmd
  PowerShell source to run; extra arguments are appended to it, each single-quoted
#>
function _YaffaInvoke
{
    param([string]$Cmd)
    $quotedArgs = $args | ForEach-Object { "'" + ($_ -replace "'", "''") + "'" }
    $full = if ($quotedArgs)
    {
        "$Cmd $( $quotedArgs -join ' ' )"
    }
    else
    {
        $Cmd
    }
    # CommandNotFoundException is PowerShell's dedicated "not found" error --
    # distinct from a command that ran and merely failed on its own. This is
    # a safety net for aliases with no explicit `requires:` guard for cmd
    # (e.g. a typo, or a function that isn't actually
    # dot-sourced) -- not a replacement for `requires:`, which still catches
    # this before ever attempting the call.
    try
    {
        Invoke-Expression $full
    }
    catch [System.Management.Automation.CommandNotFoundException]
    {
        _YaffaMessage error (_YaffaText command_not_available @{ command = $Cmd })
    }
}

<#
.SYNOPSIS
  The arguments as a command line shows them: a space before each, single-quoted unless it's a plain word.
.DESCRIPTION
  Mirrors bash's _YaffaArgsText(). Usage: _YaffaArgsText $args
.PARAMETER Arguments
  The arguments, e.g. --check 'two words'
#>
function _YaffaArgsText
{
    param([object[]]$Arguments)
    $text = ''
    foreach ($argument in $Arguments)
    {
        if ("$argument" -cmatch '^[A-Za-z0-9_./:=@%+,-]+$')
        {
            $text += " $argument"
        }
        else
        {
            $text += " '" + ("$argument" -replace "'", "''") + "'"
        }
    }
    return $text
}

<#
.SYNOPSIS
  Print an optional description (yellow), followed by a "<name> => <cmd>" diagnostic (cmd in cyan), then run cmd, forwarding any extra args.
.DESCRIPTION
  Mirrors bash's _YaffaCall() (CYAN_/RESET_/YELLOW_ there). A multi-line
  $Desc (from a YAML '|' block scalar) is printed one line per line, above
  the diagnostic line. When $Cmd starts with another YAFFA alias (e.g.
  regen-yaffa => yaffa-p), this call is one step of a chain: its line is
  remembered, and the last alias of the chain prints its own description
  followed by every step line, one per line. The description shown is the
  first alias's, the one the user typed (or the last alias's, when the first
  has none). A synonym shares its alias's _alias_func_<name> wrapper, so $Name is
  replaced by the alias name the wrapper was invoked by.
  Usage: _YaffaCall <name> <cmd> [desc] [args...]
.PARAMETER Name
  Alias name, shown in the diagnostic line
.PARAMETER Cmd
  PowerShell command to run (see _YaffaInvoke)
.PARAMETER Desc
  Optional description, printed in yellow above the diagnostic line (each line of a multi-line desc gets its own line)
#>
function _YaffaCall
{
    param([string]$Name, [string]$Cmd, [string]$Desc = "")
    $caller = (Get-PSCallStack)[1]
    $typed = $caller.InvocationInfo.InvocationName
    if ($typed -and (Get-Alias -Name $typed -ErrorAction SilentlyContinue).Definition -eq $caller.FunctionName)
    {
        $Name = $typed
    }
    # The arguments the command is run with are shown after it on its line,
    # uncolored so they stand out from the alias's own coloured command.
    $argsText = _YaffaArgsText $args
    $first = ($Cmd.Trim() -split '\s+', 2)[0]
    $alias = Get-Alias -Name $first -ErrorAction SilentlyContinue
    if ($alias -and $alias.Definition -like '_alias_func_*')
    {
        # The first alias of a chain is the one the user typed: show its
        # description rather than the last alias's (unless it has none).
        if (-not $global:_YaffaSteps.Count) { $global:_YaffaDesc = $Desc }
        $global:_YaffaSteps += ,@($Name, $Cmd, $argsText)
    }
    else
    {
        if ($global:_YaffaSteps.Count -and $global:_YaffaDesc) { $Desc = $global:_YaffaDesc }
        $showDescription = {
            if ($Desc)
            {
                foreach ($line in ($Desc.TrimEnd("`r", "`n") -split "`r?`n"))
                {
                    _YaffaWrite $global:_YaffaFormat.description @{ description = $line } -Colors @{ description = 'Yellow' }
                }
            }
        }
        $showSteps = {
            foreach ($step in @($global:_YaffaSteps) + ,@($Name, $Cmd, $argsText))
            {
                _YaffaWrite $global:_YaffaFormat.step @{ name = $step[0]; command = $step[1] } -Colors @{ command = 'Cyan' } -Suffixes @{ command = $step[2] }
            }
        }
        # Description and steps in the order generator.properties lists them.
        if ($global:_YaffaFormat.stepsFirst)
        {
            . $showSteps
            . $showDescription
        }
        else
        {
            . $showDescription
            . $showSteps
        }
        $global:_YaffaSteps = @()
    }
    try
    {
        _YaffaInvoke $Cmd @args
    }
    finally
    {
        # A chain that stopped early (e.g. an inner requirement failed before
        # its _YaffaCall) must not leak its remembered steps into the next call.
        $global:_YaffaSteps = @()
    }
}

<#
.SYNOPSIS
  Check a single precondition: $true if met, $false if not, $null if the requirement type is malformed.
.DESCRIPTION
  A malformed type is never satisfiable, never optional.
  Usage: _YaffaReqTest <type> <target>
.PARAMETER Type
  Requirement type: file | dir | cmd | env | expr
.PARAMETER Target
  What to check: a file or dir path, a command name, an environment variable name, or an expression
#>
function _YaffaReqTest
{
    param([string]$Type, [string]$Target)
    switch ($Type)
    {
        'file' {
            return Test-Path -LiteralPath $Target -PathType Leaf
        }
        'dir'  {
            return Test-Path -LiteralPath $Target -PathType Container
        }
        'cmd'  {
            return [bool](Get-Command $Target -ErrorAction SilentlyContinue)
        }
        'env'  {
            return [bool](Get-Item -Path "Env:$Target" -ErrorAction SilentlyContinue)
        }
        'expr' {
            return [bool](Invoke-Expression $Target)
        }
        default {
            _YaffaMessage error (_YaffaText unknown_requirement_type @{ type = $Type })
            Write-Host (_YaffaText requirement_types) -ForegroundColor Red
            return $null
        }
    }
}

<#
.SYNOPSIS
  $true if one of the arguments is --help: an alias called for its help skips its requirement checks.
.DESCRIPTION
  Mirrors bash's _YaffaHelpAsked(). Usage: _YaffaHelpAsked @args
#>
function _YaffaHelpAsked
{
    # -ccontains: exactly '--help', as in bash (not '--HELP')
    return [bool]($args -ccontains '--help')
}

<#
.SYNOPSIS
  Evaluate a precondition and apply an optional fix, reporting the outcome.
.DESCRIPTION
  Usage: _YaffaReq <type> <target> <message> [fixRun] [fixMsg] [fixOnFail]
.PARAMETER Type
  Requirement type: file | dir | cmd | env | expr (see _YaffaReqTest)
.PARAMETER Target
  What to check (see _YaffaReqTest)
.PARAMETER Message
  Error text shown when the requirement is unmet
.PARAMETER FixRun
  Optional command run to fix an unmet requirement before giving up
.PARAMETER FixMsg
  Optional text shown while running FixRun (default: "Fixing: <target>")
.PARAMETER FixOnFail
  What to do if the fix doesn't help: abort (default) or warn and continue
#>
function _YaffaReq
{
    param(
        [string]$Type, [string]$Target, [string]$Message,
        [string]$FixRun = "", [string]$FixMsg = "", [string]$FixOnFail = "abort"
    )
    $result = _YaffaReqTest $Type $Target
    if ($null -eq $result)
    {
        return $false
    }   # malformed requirement: never satisfiable, never optional
    if ($result)
    {
        return $true
    }

    if ($FixRun)
    {
        _YaffaMessage fix $( if ($FixMsg)
        {
            $FixMsg
        }
        else
        {
            _YaffaText fixing @{ target = $Target }
        } )
        Invoke-Expression $FixRun
        if ((_YaffaReqTest $Type $Target) -eq $true)
        {
            return $true
        }
        if ($FixOnFail -eq 'warn')
        {
            _YaffaMessage warn $Message
            return $true
        }
        _YaffaMessage error $Message
        return $false
    }

    _YaffaMessage error $Message
    return $false
}

<#
.SYNOPSIS
  List defined aliases whose name/command match a pattern, optionally only the ones YAFFA generated.
.DESCRIPTION
  Usage: alias-match [options] ['--'] [pattern]

  Each defined alias is one line, alias <name>='<command>', and those matching
  pattern (a case-sensitive regex) are listed. A YAFFA alias shows the command
  its _alias_func_<name> wrapper runs, any other alias its definition. The
  pattern is whichever argument isn't an option.

  Options (the same as bash's alias-match):
    -, -inv, --invert    Only the aliases NOT matching pattern
    -n                   Show the line numbers of the matches
    -y, --yaffa          Only the aliases YAFFA generated; pattern is then optional
    -g, --group <group>  Only the aliases of YAFFA group <group> (alias_<group>.yaml); implies -y; may be repeated
    '--'                 End of options, so pattern may start with '-' (quoted: PowerShell itself takes a bare --)

  alias-match -? or Get-Help alias-match shows this help, as does alias-match
  without arguments.
.EXAMPLE
  alias-match git
  The aliases matching 'git'.
.EXAMPLE
  alias-match - git
  The aliases NOT matching 'git'.
.EXAMPLE
  alias-match -g git
  The aliases of YAFFA group git.
#>
function alias-match
{
    $funcName = 'alias-match'
    # Called without arguments, it shows its help, as -? does.
    if ($args.Count -eq 0)
    {
        return Get-Help $funcName
    }
    $argv = @($args)

    # This function's own file is <ps1-stuff>\func\incl.ps1, next to the alias_<group> files.
    $ps1Stuff = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.ScriptBlock.File)
    $groupFiles = @()
    $pattern = ''
    $invert = $false
    $lineNumbers = $false
    $yaffaOnly = $false

    $i = 0
    while ($i -lt $argv.Count)
    {
        $arg = [string]$argv[$i]
        if ($arg -ceq '--')
        {
            # A pattern after '--' takes precedence over one seen during option parsing
            if ($i + 1 -lt $argv.Count)
            {
                $pattern = [string]$argv[$i + 1]
            }
            break
        }
        switch -CaseSensitive ($arg)
        {
            { $_ -in '-', '--invert', '-inv' } { $invert = $true; break }
            '-n' { $lineNumbers = $true; break }
            { $_ -in '-y', '--yaffa' } { $yaffaOnly = $true; break }
            { $_ -in '-g', '--group' } {
                if ($i + 1 -ge $argv.Count)
                {
                    Write-Host "  [error] ${funcName}: $arg needs a group name -> exiting" -ForegroundColor Red
                    return
                }
                $group = [string]$argv[$i + 1]
                # A group is a module (YAFFA.alias_<group>.psm1, YAFFA-K) or a plain
                # script (alias_<group>.ps1, YAFFA-P) -- SPEC.md 3.6.
                $groupFile = @("YAFFA.alias_$group.psm1", "alias_$group.ps1") |
                        ForEach-Object { Join-Path $ps1Stuff $_ } |
                        Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } |
                        Select-Object -First 1
                if (-not $groupFile)
                {
                    Write-Host "  [error] ${funcName}: no YAFFA group '$group' (no YAFFA.alias_$group.psm1 or alias_$group.ps1) -> exiting" -ForegroundColor Red
                    return
                }
                $groupFiles += $groupFile
                $yaffaOnly = $true
                $i++
                break
            }
            default { $pattern = $arg }
        }
        $i++
    }

    if (-not $pattern -and -not $yaffaOnly)
    {
        Write-Host "  [error] ${funcName}: no pattern supplied -> exiting" -ForegroundColor Red
        return
    }
    try
    {
        $regex = [regex]::new($pattern)
    }
    catch
    {
        Write-Host "  [error] ${funcName}: '$pattern' is not a valid regex -> exiting" -ForegroundColor Red
        return
    }

    $aliases = Get-Alias | Sort-Object Name
    if ($yaffaOnly)
    {
        # Every YAFFA alias calls its _alias_func_<name> wrapper (SPEC.md 3.3).
        $aliases = $aliases | Where-Object { $_.Definition -like '_alias_func_*' }
    }
    if ($groupFiles)
    {
        # Get-Alias can't tell which file an alias came from, so take the
        # group's alias names from its generated Set-Alias lines.
        $inGroup = @{ }
        foreach ($line in (Get-Content -LiteralPath $groupFiles))
        {
            if ($line -match "^\s*Set-Alias -Name '([^']+)'")
            {
                $inGroup[$Matches[1]] = $true
            }
        }
        $aliases = $aliases | Where-Object { $inGroup.ContainsKey($_.Name) }
    }

    $number = 0
    foreach ($alias in $aliases)
    {
        $command = $alias.Definition
        if ($command -like '_alias_func_*')
        {
            # The wrapper calls _YaffaCall '<name>' '<cmd>' ...; show <cmd>.
            $wrapper = Get-Command $command -CommandType Function -ErrorAction Ignore
            if ($wrapper -and "$( $wrapper.ScriptBlock )" -match "_YaffaCall\s+'(?:[^']|'')*'\s+'((?:[^']|'')*)'")
            {
                $command = $Matches[1] -replace "''", "'"
            }
        }
        $line = "alias $( $alias.Name )='" + ($command -replace "'", "''") + "'"
        $number++
        if ($regex.IsMatch($line) -ne $invert)
        {
            if ($lineNumbers) { "${number}:$line" } else { $line }
        }
    }
}

<#
  .SYNOPSIS
    The value of one key=value line of a generator.properties file ('#' starts a comment line; a "quoted" value is taken exactly as written between the quotes), or a default.
  .PARAMETER File
    The properties file (a missing file gives the default).
  .PARAMETER Key
    The key to look up, e.g. output.step.
  .PARAMETER Default
    The value when the file has no such key.
  #>
function _YaffaProperty
{
    param([string]$File, [string]$Key, [string]$Default)
    $value = $Default
    if ($File -and (Test-Path -LiteralPath $File -PathType Leaf))
    {
        foreach ($line in Get-Content -LiteralPath $File)
        {
            if ($line -match '^\s*(#|$)' -or $line -notmatch '=')
            {
                continue
            }
            $k, $v = $line -split '=', 2
            if ($k.Trim() -eq $Key)
            {
                $value = _YaffaPropertyValue $v
            }
        }
    }
    $value
}

<#
  .SYNOPSIS
    A generator.properties value from what follows the '=': trimmed, or exactly what's between "quotes".
  .PARAMETER Raw
    The text after the '='.
  #>
function _YaffaPropertyValue
{
    param([string]$Raw)
    $value = $Raw.Trim()
    if ($value.Length -ge 2 -and $value.StartsWith('"') -and $value.EndsWith('"'))
    {
        $value = $value.Substring(1, $value.Length - 2)
    }
    $value
}

<#
  .SYNOPSIS
    One of the functions' messages (message.<key> in generator.properties) with its <placeholders> filled in (in one pass; an unknown placeholder stays as written); a key the file doesn't have gives message.<key>.
  .PARAMETER Key
    The message's key without "message.", e.g. no_gradle_wrapper.
  .PARAMETER Values
    Placeholder names and values, e.g. @{ dir = '.' }.
  #>
function _YaffaText
{
    param([string]$Key, [hashtable]$Values = @{ })
    if (-not $global:_YaffaMessages.ContainsKey($Key))
    {
        return "message.$Key"
    }
    [regex]::Replace($global:_YaffaMessages[$Key], '<([A-Za-z]+)>', {
        param($m)
        if ($Values.ContainsKey($m.Groups[1].Value)) { [string]$Values[$m.Groups[1].Value] } else { $m.Value }
    })
}

<#
  .SYNOPSIS
    Write a template as one line, each <placeholder> replaced by its value (in one pass; an unknown placeholder stays as written).
  .PARAMETER Template
    The template, e.g. '  <name> => <command>'.
  .PARAMETER Values
    Placeholder names and values, e.g. @{ name = 'hi'; command = 'echo hi' }.
  .PARAMETER Colors
    Colors of individual placeholders' values, e.g. @{ command = 'Cyan' }.
  .PARAMETER Color
    The color of everything else (default: the console's).
  .PARAMETER Suffixes
    Text shown right after a placeholder's value in the color of everything else, e.g. @{ command = ' --check' }.
  #>
function _YaffaWrite
{
    param([string]$Template, [hashtable]$Values, [hashtable]$Colors = @{ }, [string]$Color, [hashtable]$Suffixes = @{ })
    foreach ($part in [regex]::Split($Template, '(<[A-Za-z]+>)'))
    {
        $text = $part
        $partColor = $Color
        if ($part -match '^<([A-Za-z]+)>$' -and $Values.ContainsKey($Matches[1]))
        {
            $text = [string]$Values[$Matches[1]]
            if ($Colors.ContainsKey($Matches[1]))
            {
                $partColor = $Colors[$Matches[1]]
            }
            $suffix = [string]$Suffixes[$Matches[1]]
        }
        else
        {
            $suffix = ''
        }
        if ($text -ne '')
        {
            if ($partColor)
            {
                Write-Host $text -NoNewline -ForegroundColor $partColor
            }
            else
            {
                Write-Host $text -NoNewline
            }
        }
        # A placeholder's suffix (e.g. a command's arguments) follows its
        # value in the line's own color, not the placeholder's.
        if ($suffix -ne '')
        {
            if ($Color)
            {
                Write-Host $suffix -NoNewline -ForegroundColor $Color
            }
            else
            {
                Write-Host $suffix -NoNewline
            }
        }
    }
    Write-Host ''
}

<#
  .SYNOPSIS
    Write one requirement or runtime message, laid out by output.message.
  .PARAMETER Level
    fix, warn or error.
  .PARAMETER Message
    What to report.
  #>
function _YaffaMessage
{
    param([string]$Level, [string]$Message)
    $color = if ($Level -eq 'error') { 'Red' } else { 'Yellow' }
    _YaffaWrite $global:_YaffaFormat.message @{ level = $Level; message = $Message } -Color $color
}

# Output layout (SPEC.md 4), from generator.properties two folders up: in
# gen\ next to the <shell>-stuff\ folders, or in config\ when dot-sourced from
# config\func\ps1\ itself. One template per kind of line printed while an
# alias runs (_YaffaCall, _YaffaReq); a missing key keeps the default layout.
$_propFile = Join-Path (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) 'generator.properties'
$global:_YaffaFormat = @{
    description = _YaffaProperty $_propFile 'output.description' '  <description>'
    step = _YaffaProperty $_propFile 'output.step' '  <name> => <command>'
    message = _YaffaProperty $_propFile 'output.message' '  [<level>] <message>'
    # The order of output.description and output.step in the file is the order
    # they're shown (a key the file doesn't have comes last).
    stepsFirst = $false
}
if (Test-Path -LiteralPath $_propFile -PathType Leaf)
{
    foreach ($_propLine in Get-Content -LiteralPath $_propFile)
    {
        if ($_propLine -notmatch '=')
        {
            continue
        }
        $_propKey = ($_propLine -split '=', 2)[0] -replace '\s', ''
        if ($_propKey -eq 'output.description')
        {
            break
        }
        if ($_propKey -eq 'output.step')
        {
            $global:_YaffaFormat.stepsFirst = $true
            break
        }
    }
    Remove-Variable _propLine, _propKey -ErrorAction Ignore
}
# The functions' messages (SPEC.md 4): every message.<key> of
# generator.properties, read once here and returned by _YaffaText.
$global:_YaffaMessages = @{ }
if (Test-Path -LiteralPath $_propFile -PathType Leaf)
{
    foreach ($_propLine in Get-Content -LiteralPath $_propFile -Encoding UTF8)
    {
        if ($_propLine -match '^\s*message\.([A-Za-z0-9_]+)\s*=(.*)$')
        {
            $global:_YaffaMessages[$Matches[1]] = _YaffaPropertyValue $Matches[2]
        }
    }
    Remove-Variable _propLine -ErrorAction Ignore
}
# The user folder when YAFFA_USER_FOLDER isn't specified (SPEC.md 3.1) -- the
# generators' default too; yaffa_main expands a leading '~'.
$_propUserDefault = _YaffaProperty $_propFile 'yaffa_user_folder.default' '~/.yaffa-user'
Remove-Variable _propFile

<#
  .SYNOPSIS
    Print a loading message -- only in an interactive session, so a
    non-interactive one (-NonInteractive, -Command, -File, CI) gets no output
    from dot-sourcing YAFFA. Warnings are still shown everywhere. -Command or
    -File with -NoExit is interactive: it's how terminals (IDEs, VS Code)
    start PowerShell. Only the switches up to -Command/-File count -- what
    follows is the command or the script and its arguments.
  #>
function _YaffaInfo
{
    param([string]$Text = '')
    $nonInteractive = $false
    $noExit = $false
    $runsScript = $false
    foreach ($arg in [Environment]::GetCommandLineArgs() | Select-Object -Skip 1)
    {
        if ($arg -match '^--?noni') { $nonInteractive = $true }
        elseif ($arg -match '^--?noe') { $noExit = $true }
        elseif ($arg -match '^--?(c|command|f|file|e|ec|encodedcommand)$') { $runsScript = $true; break }
    }
    $quiet = $nonInteractive -or ($runsScript -and -not $noExit)
    if ([Environment]::UserInteractive -and -not $quiet)
    {
        Write-Host $Text
    }
}

function yaffa_main
{
    alert 'function yaffa_main' #TODO remove
    # Set location of your own yaffa customization folder
    if (-not $env:YAFFA_USER_FOLDER) {
        _YaffaInfo "YAFFA_USER_FOLDER environment variable was not configured ..."
        _YaffaInfo "                  (will use default value: "$_propUserDefault")!"
        # A leading '~' is the home folder (SPEC.md 3.1).
        $env:YAFFA_USER_FOLDER = if ($_propUserDefault -match '^~([/\\]|$)')
        {
            $HOME + $_propUserDefault.Substring(1)
        }
        else
        {
            $_propUserDefault
        }
    }
    _YaffaInfo "YAFFA_USER_FOLDER ==> $( Format-HomePath $env:YAFFA_USER_FOLDER )"

    $_funcDir = $PSScriptRoot
    # The generated folder (ps1-stuff\) this func\ is in
    $_stuffDir = Split-Path -Parent $_funcDir
    # The user folder whose config/func/ps1/ functions are dot-sourced last (below):
    # YAFFA_USER_FOLDER, else yaffa_user_folder.default (read above) -- the same
    # default as the generators. A leading '~' is the home folder.
    $_userDir = if ($env:YAFFA_USER_FOLDER)
    {
        $env:YAFFA_USER_FOLDER
    }
    elseif ($_propUserDefault -match '^~([/\\]|$)')
    {
        $HOME + $_propUserDefault.Substring(1)
    }
    else
    {
        $_propUserDefault
    }
    _YaffaInfo "YAFFA _userDir: $_userDir"

    # "name => cmd" steps of an alias chain not printed yet (see _YaffaCall)
    $global:_YaffaSteps = @()
    # The files loaded, counted for the summary at the end
    $_groupsLoaded = 0
    $_functionsLoaded = 0
    $_userLoaded = 0

    _YaffaInfo "YAFFA are used for adding useful functions and aliases to this shell.(1.des.)"
    _YaffaInfo "YAFFA are included and initialized by `"$PSCommandPath`":"
    _YaffaInfo ""
    # Every alias group when YAFFA_INCL is unset, empty or '*'
    $_inclAll = (-not $env:YAFFA_INCL) -or ($env:YAFFA_INCL.Trim() -eq '*')
    if ($_inclAll)
    {
        _YaffaInfo "=> Will load all available functions and aliases! (No YAFFA_INCL variable found!)"
    }
    else
    {
        _YaffaInfo "Found YAFFA_INCL = `"$( $env:YAFFA_INCL )`""
        _YaffaInfo "=> Content specifies which functions and aliases to load! (1.des.)"
    }
#   _YaffaInfo "   stuffDir    = `"$_stuffDir`""
    _YaffaInfo "   stuffDir    = $_stuffDir"
#   _YaffaInfo "   funcDirz    = `"$_funcDir`""
    _YaffaInfo "   funcDirz    = $_funcDir"
#   _YaffaInfo "   userDir     = `"$_userDir`""
    _YaffaInfo "   userDir     = $_userDir"
#   _YaffaInfo "   `$PROFILE    = `"$PROFILE`""
    _YaffaInfo "   `$PROFILE    = $PROFILE"
    _YaffaInfo "   `$YAFFA_INCL = `"$env:YAFFA_INCL`""
    _YaffaInfo ""

    if (-not $_inclAll)
    {
        _YaffaInfo "YAFFA in 'incl.ps1'! YAFFA_INCL =>$( $env:YAFFA_INCL ) (Loading wanted aliases!)"
        # The yaffa group (yaffa, yaffa-p, yaffa-k) is always loaded, so a user
        # can regenerate whichever groups YAFFA_INCL names; silently when there's none.
        $_module = Join-Path $_stuffDir 'YAFFA.alias_yaffa.psd1'
        $_script = Join-Path $_stuffDir 'alias_yaffa.ps1'
        if (Test-Path -LiteralPath $_module)
        {
            Import-Module $_module -Global -Force -DisableNameChecking
            $_groupsLoaded++
        }
        elseif (Test-Path -LiteralPath $_script)
        {
            . $_script
            $_groupsLoaded++
        }
        foreach ($_group in ($env:YAFFA_INCL -split ','))
        {
            $_group = $_group.Trim()
            if (-not $_group -or $_group -eq 'yaffa')
            {
                continue
            }
            # A group is a module (YAFFA.alias_<group>.psd1, YAFFA-K) or a plain script
            # (alias_<group>.ps1, YAFFA-P) -- SPEC.md 3.6. -DisableNameChecking:
            # wrapper names like _alias_func_yaffa-k aren't Verb-Noun, so
            # Import-Module would warn about each module on every shell start.
            $_module = Join-Path $_stuffDir "YAFFA.alias_$_group.psd1"
            $_script = Join-Path $_stuffDir "alias_$_group.ps1"
            _YaffaInfo "YAFFA in 'incl.ps1'! 0=> $_module / $_script"
            if (Test-Path -LiteralPath $_module)
            {
                Import-Module $_module -Global -Force -DisableNameChecking
                $_groupsLoaded++
            }
            elseif (Test-Path -LiteralPath $_script)
            {
                . $_script
                $_groupsLoaded++
            }
            else
            {
                _YaffaMessage warn (_YaffaText no_alias_group @{ group = $_group })
            }
        }
    }
    else
    {
        _YaffaInfo "YAFFA in 'incl.ps1'! YAFFA_INCL NOT FOUND (or '*')! Loading all available aliases!"
        foreach ($_module in (Get-ChildItem -Path $_stuffDir -Filter 'YAFFA.alias_*.psd1' -File -ErrorAction SilentlyContinue))
        {
            _YaffaInfo "YAFFA in 'incl.ps1' -Filter 'YAFFA.alias_*.psd1'! 1=> $( $_module.FullName )"
            Import-Module $_module.FullName -Global -Force -DisableNameChecking
            $_groupsLoaded++
        }
        foreach ($_script in (Get-ChildItem -Path $_stuffDir -Filter 'alias_*.ps1' -File -ErrorAction SilentlyContinue))
        {
            _YaffaInfo "YAFFA in 'incl.ps1' -Filter 'alias_*.ps1' ! 2=> $( $_script.FullName )"
            . $_script.FullName
            $_groupsLoaded++
        }
    }

    foreach ($_script in (Get-ChildItem -Path $_funcDir -Filter '*.ps1' -File -ErrorAction SilentlyContinue))
    {
        if ($_script.FullName -ne $PSCommandPath)
        {
            _YaffaInfo "YAFFA in 'incl.ps1'! 3=>  $( Format-HomePath $_script.FullName )"
            _YaffaInfo "YAFFA in 'incl.ps1'! 3==> $( $_script.FullName )"

            . $_script.FullName
            $_functionsLoaded++
        }
    }
    # The user's own functions, straight from their user folder's config/func/ps1/
    # (not generated), are dot-sourced last, so a function they redefine wins over
    # the project's. No such folder loads nothing.
    # (Ignore, unlike SilentlyContinue, also keeps the expected misses out of $Error.)
    foreach ($_script in (Get-ChildItem -Path (Join-Path $_userDir 'config/func/ps1') -Filter '*.ps1' -File -ErrorAction Ignore | Sort-Object Name))
    {
        # Never this file itself: with the YAFFA repo as user folder, its
        # config/func/ps1/ holds incl.ps1, and dot-sourcing it would recurse forever.
        if ($_script.FullName -eq $PSCommandPath)
        {
            continue
        }
        _YaffaInfo "YAFFA in 'incl.ps1'! 4=> . $( $_script.FullName )"
        . $_script.FullName
        $_userLoaded++
    }

    _YaffaInfo (_YaffaText loaded @{ groups = $_groupsLoaded; functions = $_functionsLoaded; user = $_userLoaded })

    Remove-Variable _funcDir, _stuffDir, _userDir, _propUserDefault, _inclAll, _group, _script, _module, _groupsLoaded, _functionsLoaded, _userLoaded -ErrorAction Ignore
}

. yaffa_main
