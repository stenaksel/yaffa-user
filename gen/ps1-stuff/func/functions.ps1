# YAFFA PowerShell functions

<#
.SYNOPSIS
  Create a directory and immediately cd into it.
.PARAMETER dir
  Directory path to create and enter.
#>
function mkcd($dir)
{
    New-Item -ItemType Directory -Force $dir | Out-Null
    Set-Location $dir
}

<#
.SYNOPSIS
  Print the OS user's full name (e.g. "Sten Aksel Heien"), or the login name when none is set.
#>
function _user_full_name
{
    $login = [Environment]::UserName
    $name = if ($IsMacOS)
    {
        id -F 2> $null
    }
    elseif ($IsLinux)
    {
        (((getent passwd $login 2> $null) -split ':')[4] -split ',')[0]
    }
    else
    {
        # Windows: a local account's full name, else the display name of
        # whoever signed in last -- used only if that's this user.
        $fullName = if (Get-Command Get-LocalUser -ErrorAction SilentlyContinue)
        {
            (Get-LocalUser -Name $login -ErrorAction SilentlyContinue).FullName
        }
        if (-not $fullName)
        {
            $logon = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Authentication\LogonUI' -ErrorAction SilentlyContinue
            if ($logon -and $logon.LastLoggedOnSAMUser -like "*\$login")
            {
                $fullName = $logon.LastLoggedOnDisplayName
            }
        }
        $fullName
    }
    if ($name)
    {
        $name
    }
    else
    {
        $login
    }
}

<#
.SYNOPSIS
  Print a greeting message.
.PARAMETER name
  Name to greet (defaults to the OS user's full name).
#>
function salute([string]$name = (_user_full_name))    # example function for alias "greet"
{
    Write-Output "Hello, welcome$( if ($name)
    {
        ", $name"
    } )!"
}

<#
.SYNOPSIS
  Detect the Kotlin version configured by the Gradle or Maven project in a directory.
.PARAMETER dir
  Directory to search (defaults to the current directory).
#>
function kotlin_project_version([string]$dir = ".")
{
    $gradleKts = Join-Path $dir "build.gradle.kts"
    $gradleGroovy = Join-Path $dir "build.gradle"
    $pom = Join-Path $dir "pom.xml"

    $gradleFile = if (Test-Path -LiteralPath $gradleKts)
    {
        $gradleKts
    }
    elseif (Test-Path -LiteralPath $gradleGroovy)
    {
        $gradleGroovy
    }
    else
    {
        $null
    }
    if ($gradleFile)
    {
        $content = Get-Content -LiteralPath $gradleFile -Raw
        # Kotlin DSL: kotlin("jvm") version "X"  /  Groovy DSL: id 'org.jetbrains.kotlin.jvm' version 'X'
        $match = [regex]::Match($content, "(?:kotlin\(|id[( ])[""'][^""']*[""']\)?\s+version\s+[""']([^""']+)[""']")
        $version = if ($match.Success)
        {
            $match.Groups[1].Value
        }
        else
        {
            $null
        }

        if (-not $version)
        {
            # No literal version in the plugins block -- the version may instead
            # come from a version catalog (gradle/libs.versions.toml).
            $catalog = Join-Path $dir "gradle/libs.versions.toml"
            if (Test-Path -LiteralPath $catalog)
            {
                $catalogMatch = [regex]::Match((Get-Content -LiteralPath $catalog -Raw), '(?m)^\s*kotlin\s*=\s*"([^"]+)"')
                if ($catalogMatch.Success)
                {
                    $version = $catalogMatch.Groups[1].Value
                }
            }
        }

        if ($version)
        {
            Write-Output "Kotlin $version (Gradle: $gradleFile)"
            return
        }
        Write-Warning (_YaffaText no_kotlin_version @{ build = 'Gradle'; dir = $dir })
        return
    }

    if (Test-Path -LiteralPath $pom)
    {
        $content = Get-Content -LiteralPath $pom -Raw
        # Prefer a <kotlin.version> property -- the conventional way kotlin-maven-plugin's
        # own <version> is usually set -- before falling back to a literal plugin version.
        $version = $null
        $propMatch = [regex]::Match($content, '<kotlin\.version>([^<]+)</kotlin\.version>')
        if ($propMatch.Success)
        {
            $version = $propMatch.Groups[1].Value
        }
        if (-not $version)
        {
            $pluginMatch = [regex]::Match($content, '<artifactId>kotlin-maven-plugin</artifactId>\s*<version>([^<]+)</version>')
            if ($pluginMatch.Success)
            {
                $version = $pluginMatch.Groups[1].Value
            }
        }

        if ($version)
        {
            Write-Output "Kotlin $version (Maven: $pom)"
            return
        }

        # Not found locally -- it may be inherited from a parent POM not present
        # in this directory. Fall back to the effective POM (same command as the
        # 'mep' alias), which has parent inheritance already merged/interpolated.
        if (Get-Command mvn -ErrorAction SilentlyContinue)
        {
            $effectivePom = & mvn -f $pom help:effective-pom 2> $null | Out-String
            $propMatch = [regex]::Match($effectivePom, '<kotlin\.version>([^<]+)</kotlin\.version>')
            $version = if ($propMatch.Success)
            {
                $propMatch.Groups[1].Value
            }
            else
            {
                $null
            }
            if (-not $version)
            {
                $pluginMatch = [regex]::Match($effectivePom, '<artifactId>kotlin-maven-plugin</artifactId>\s*<version>([^<]+)</version>')
                if ($pluginMatch.Success)
                {
                    $version = $pluginMatch.Groups[1].Value
                }
            }
            if ($version)
            {
                Write-Output "Kotlin $version (Maven effective-pom, inherited: $pom)"
                return
            }
        }

        Write-Warning (_YaffaText no_kotlin_version @{ build = 'Maven'; dir = $dir })
        return
    }

    Write-Warning (_YaffaText no_kotlin_project @{ dir = $dir })
}

# Source - https://superuser.com/a/1509327
# Posted by Adam Wemlinger, modified by community. See post 'Timeline' for change history
# Retrieved 2026-09-09, License - CC BY-SA 4.0
#TODO Do we want to include?
<#
.SYNOPSIS
  Search the full PSReadLine command history for entries containing the given text.
#>
function histfind
{
    $find = $args;
    Write-Host "Finding in full history using {`$_ -like `"*$find*`"}";
    #Get-Content (Get-PSReadlineOption).HistorySavePath | ? {$_ -like "*$find*"} | Get-Unique | more
    Get-Content (Get-PSReadlineOption).HistorySavePath | Where-Object { $_ -like "*$find*" } | Get-Unique | more
}

<#
.SYNOPSIS
  Regenerate gen/bash-stuff/ and gen/ps1-stuff/ with YAFFA-P (the Python generator), or run its list, aliases or version command; from any folder.
.PARAMETER variable
  The name of the environment variable holding the YAFFA source folder (e.g. YAFFA_HOME_FOLDER).
.PARAMETER options
  generate's options (e.g. bash, --help); a first list, aliases or version runs that command instead of generate.
#>
function yaffa_p
{
    $variable = "$($args[0])"
    $options = @($args | Select-Object -Skip 1)
    $folder = "$([Environment]::GetEnvironmentVariable($variable))"
    $generator = if ($folder) { Join-Path $folder 'YAFFA-P\src\generator.py' } else { '' }
    if (-not $generator -or -not (Test-Path -LiteralPath $generator -PathType Leaf))
    {
        Write-Warning (_YaffaText no_yaffa_folder @{ dir = $folder; file = 'YAFFA-P/src/generator.py'; variable = $variable })
        return
    }
    # YAFFA-P's own commands go through as they are; anything else is generated.
    if (-not ($options.Count -and $options[0] -in 'generate', 'list', 'aliases', 'version'))
    {
        $options = @('generate') + $options
    }
    python $generator @options
}

<#
.SYNOPSIS
  Regenerate gen/bash-stuff/ and gen/ps1-stuff/ with YAFFA-K (the Kotlin generator), or run its include-docs or import-omz command; from any folder.
.DESCRIPTION
  Gradle only hands the app what's inside --args="...", so extra options
  must go in there -- appended after the command they'd reach Gradle itself.
.PARAMETER variable
  The name of the environment variable holding the YAFFA source folder (e.g. YAFFA_HOME_FOLDER).
.PARAMETER options
  Extra YAFFA-K options, passed on inside Gradle's --args (e.g. --help); a first include-docs or import-omz runs that command instead of generate.
#>
function yaffa_k
{
    $variable = "$($args[0])"
    $options = @($args | Select-Object -Skip 1)
    $folder = "$([Environment]::GetEnvironmentVariable($variable))"
    $wrapper = if ($folder) { Join-Path $folder 'YAFFA-K\gradlew.bat' } else { '' }
    if (-not $wrapper -or -not (Test-Path -LiteralPath $wrapper -PathType Leaf))
    {
        Write-Warning (_YaffaText no_yaffa_folder @{ dir = $folder; file = 'YAFFA-K/gradlew.bat'; variable = $variable })
        return
    }
    # YAFFA-K's own commands go through as they are; anything else is generated.
    $command = if ($options.Count -and $options[0] -in 'include-docs', 'import-omz') { '' } else { 'generate ' }
    # When YAFFA-K itself fails (e.g. include-docs --check), it has said why:
    # Gradle's "FAILURE: Build failed" block after that is left out of stderr.
    # Any other Gradle failure (e.g. a compile error) is shown. $LASTEXITCODE
    # is YAFFA-K's/Gradle's either way.
    $blanks = @()
    $block = $null
    & $wrapper -p (Join-Path $folder 'YAFFA-K') -q run "--args=$command$options" 2>&1 | ForEach-Object {
        if ($_ -isnot [System.Management.Automation.ErrorRecord])
        {
            return $_
        }
        $line = "$_"
        if ($null -eq $block -and $line -eq 'FAILURE: Build failed with an exception.')
        {
            $block = @()
        }
        if ($null -ne $block)
        {
            $block += $line
        }
        elseif ($line -eq '')
        {
            $blanks += $line
        }
        else
        {
            $blanks + $line | ForEach-Object { [Console]::Error.WriteLine($_) }
            $blanks = @()
        }
    }
    if ($null -ne $block -and -not ($block -match 'finished with non-zero exit value'))
    {
        $blanks + $block | ForEach-Object { [Console]::Error.WriteLine($_) }
    }
}

<#
.SYNOPSIS
  Draft Oh My Zsh alias files with YAFFA-K's importer into <user folder>/temp/import/omz/; from any folder.
.DESCRIPTION
  Like yaffa_k: the importer's arguments must go inside Gradle's --args.
.PARAMETER variable
  The name of the environment variable holding the YAFFA source folder (e.g. YAFFA_HOME_FOLDER).
.PARAMETER plugins
  Oh My Zsh plugins to import (default: every plugin with a config/alias_<plugin>_omz.yaml), and importer options such as --skip-review.
#>
function import_omz
{
    $variable = "$($args[0])"
    $plugins = @($args | Select-Object -Skip 1)
    $folder = "$([Environment]::GetEnvironmentVariable($variable))"
    $wrapper = if ($folder) { Join-Path $folder 'YAFFA-K\gradlew.bat' } else { '' }
    if (-not $wrapper -or -not (Test-Path -LiteralPath $wrapper -PathType Leaf))
    {
        Write-Warning (_YaffaText no_yaffa_folder @{ dir = $folder; file = 'YAFFA-K/gradlew.bat'; variable = $variable })
        return
    }
    & $wrapper -p (Join-Path $folder 'YAFFA-K') -q run "--args=import-omz $plugins"
}

<#
.SYNOPSIS
  Write each docs/ template's output with files included, with YAFFA-K's include-docs (e.g. README.md from docs/README.md); run from the YAFFA root.
.DESCRIPTION
  Like yaffa_k: the arguments must go inside Gradle's --args.
.PARAMETER options
  Templates to write, by name in docs/ (e.g. README) or path (default: every docs/*.md with an output line), and include-docs options such as --check.
#>
function include_docs
{
    if (-not (Test-Path -LiteralPath .\YAFFA-K\gradlew.bat -PathType Leaf))
    {
        Write-Warning (_YaffaText no_gradle_wrapper @{ wrapper = 'YAFFA-K\gradlew.bat' })
        return
    }
    & .\YAFFA-K\gradlew.bat -p YAFFA-K -q --console=plain run "--args=include-docs $args"
}

<#
.SYNOPSIS
  Rebuild pre-commit and YAFFA-P/.venv on the newest installed Python (C:/Python3* on Windows, else python3), after a Python upgrade removed the one they were built on; from any folder.
.DESCRIPTION
  A virtual environment stays tied to the Python it was built on, and Chocolatey
  installs each minor version in its own C:\Python3<minor>, removing the old one.
.PARAMETER variable
  The name of the environment variable holding the YAFFA source folder (e.g. YAFFA_HOME_FOLDER).
#>
function py_rebuild
{
    $variable = "$($args[0])"
    $folder = "$([Environment]::GetEnvironmentVariable($variable))"
    $requirements = if ($folder) { Join-Path $folder 'YAFFA-P\requirements-dev.txt' } else { '' }
    if (-not $requirements -or -not (Test-Path -LiteralPath $requirements -PathType Leaf))
    {
        Write-Warning (_YaffaText no_yaffa_folder @{ dir = $folder; file = 'YAFFA-P/requirements-dev.txt'; variable = $variable })
        return
    }
    # The newest C:\Python3<minor>, by minor version as a number (Python315 after Python39), else python3
    $python = Get-ChildItem -Path 'C:\Python3*\python.exe' -ErrorAction Ignore |
        Sort-Object { [int]($_.Directory.Name -replace '\D', '') } |
        Select-Object -Last 1 -ExpandProperty FullName
    if (-not $python)
    {
        $python = Get-Command python3 -CommandType Application -ErrorAction Ignore |
            Select-Object -First 1 -ExpandProperty Source
    }
    if (-not $python)
    {
        Write-Warning (_YaffaText no_python @{ where = 'C:/Python3*/python.exe, python3' })
        return
    }
    Write-Host (_YaffaText py_rebuild @{ python = $python })
    # uv can't reinstall a tool whose Python is gone: uninstall it first
    uv tool uninstall pre-commit *> $null
    uv tool install --python $python pre-commit
    if ($LASTEXITCODE) { return }
    # The hook environments were built on the old Python too
    pre-commit clean
    Push-Location $folder
    try { pre-commit install-hooks } finally { Pop-Location }
    if ($LASTEXITCODE) { return }
    & $python -m venv --clear (Join-Path $folder 'YAFFA-P\.venv')
    if ($LASTEXITCODE) { return }
    $venvPython = Join-Path $folder 'YAFFA-P\.venv\Scripts\python.exe'
    if (-not (Test-Path -LiteralPath $venvPython -PathType Leaf))
    {
        $venvPython = Join-Path $folder 'YAFFA-P/.venv/bin/python'
    }
    & $venvPython -m pip install -q -r $requirements
}

<#
.SYNOPSIS
  Warn if a folder doesn't exist; returns $true if it exists, $false otherwise.
.PARAMETER folderInfo
  Description of the folder, used in the warning (e.g. 'YAFFA user folder').
.PARAMETER folderName
  Path of the folder to check; '~' and relative paths are expanded.
#>
function informExistFolder
{
    param(
        [string]$folderInfo = 'Folder',
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]$folderName
    )

    $folderNameExpanded = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($folderName)
    if (-not (Test-Path -Path $folderNameExpanded -PathType Container))
    {
        Write-Warning "$folderInfo does not exist: '$folderName' => '$folderNameExpanded'"
        return $false
    }
    return $true
}
