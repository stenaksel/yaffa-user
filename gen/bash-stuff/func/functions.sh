# shellcheck shell=bash
# BASH-STUFF functions — edit this file directly, then run: bafs reload

# @description Create a directory and immediately cd into it
# @param dir string Directory path to create and enter

function mkcd() {
  mkdir -p "$1" && cd "$1"
}

# @description Print the OS user's full name (e.g. "Sten Aksel Heien"), or the login name when none is set

function _user_full_name() {
  local login="${USER:-${USERNAME:-$(id -un)}}" name="" logon
  case "$OSTYPE" in
    darwin*) name="$(id -F 2>/dev/null)" ;;
    msys* | cygwin*)
      # Windows keeps the display name of whoever signed in last — used only if that's this user.
      # MSYS2_ARG_CONV_EXCL stops Git Bash turning reg's /v into a path.
      logon='HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Authentication\LogonUI'
      if [[ "$(MSYS2_ARG_CONV_EXCL='*' reg query "$logon" /v LastLoggedOnSAMUser 2>/dev/null)" == *"\\$login"* ]]; then
        name="$(MSYS2_ARG_CONV_EXCL='*' reg query "$logon" /v LastLoggedOnDisplayName 2>/dev/null |
          sed -n 's/.*REG_SZ *//p' | tr -d '\r')"
      fi
      ;;
    *) name="$(getent passwd "$login" 2>/dev/null | cut -d: -f5 | cut -d, -f1)" ;;
  esac
  echo "${name:-$login}"
}

# @description Print a greeting message
# @param names string One or more names to greet (defaults to the OS user's full name)

function salute() { # example function for alias "greet"
  local joined
  (($#)) || set -- "$(_user_full_name)"
  joined="$(printf '%s, ' "$@")"
  joined="${joined%, }"
  echo "Hello, ${joined:+, $joined} welcome to YAFFA!"
}

# @description Detect the Kotlin version configured by the Gradle or Maven project in a directory
# @param dir string Directory to search (defaults to the current directory)

function kotlin_project_version() {
  local dir="${1:-.}" file version

  for file in "$dir/build.gradle.kts" "$dir/build.gradle"; do
    [[ -f "$file" ]] || continue
    # Kotlin DSL: kotlin("jvm") version "X"  /  Groovy DSL: id 'org.jetbrains.kotlin.jvm' version 'X'
    version="$(
      grep -oE "(kotlin\(|id[( ])[\"'][^\"']*[\"']\)?[[:space:]]+version[[:space:]]+[\"'][^\"']+[\"']" "$file" \
        | grep -oE "[\"'][^\"']+[\"']\$" | tr -d "\"'" | head -n1
    )"
    if [[ -z "$version" ]]; then
      # No literal version in the plugins block — the version may instead
      # come from a version catalog (gradle/libs.versions.toml).
      local catalog="$dir/gradle/libs.versions.toml"
      [[ -f "$catalog" ]] && version="$(
        grep -E '^[[:space:]]*kotlin[[:space:]]*=' "$catalog" \
          | head -n1 | sed -E 's/^[^=]+=[[:space:]]*"([^"]+)".*/\1/'
      )"
    fi
    if [[ -n "$version" ]]; then
      echo "Kotlin $version (Gradle: $file)"
      return 0
    fi
    _YaffaText no_kotlin_version build Gradle dir "$dir" >&2
    return 1
  done

  if [[ -f "$dir/pom.xml" ]]; then
    # Prefer a <kotlin.version> property — the conventional way kotlin-maven-plugin's
    # own <version> is usually set — before falling back to a literal plugin version.
    version="$(grep -oE '<kotlin\.version>[^<]+</kotlin\.version>' "$dir/pom.xml" | sed -E 's/<[^>]+>//g' | head -n1)"
    if [[ -z "$version" ]]; then
      version="$(
        grep -A1 '<artifactId>kotlin-maven-plugin</artifactId>' "$dir/pom.xml" \
          | grep -oE '<version>[^<]+</version>' | sed -E 's/<[^>]+>//g' | head -n1
      )"
    fi
    if [[ -n "$version" ]]; then
      echo "Kotlin $version (Maven: $dir/pom.xml)"
      return 0
    fi

    # Not found locally — it may be inherited from a parent POM not present
    # in this directory. Fall back to the effective POM (same command as the
    # 'mep' alias), which has parent inheritance already merged/interpolated.
    if command -v mvn &>/dev/null; then
      local effective_pom
      effective_pom="$(mvn -f "$dir/pom.xml" help:effective-pom 2>/dev/null)"
      version="$(grep -oE '<kotlin\.version>[^<]+</kotlin\.version>' <<<"$effective_pom" | sed -E 's/<[^>]+>//g' | head -n1)"
      if [[ -z "$version" ]]; then
        version="$(
          grep -A1 '<artifactId>kotlin-maven-plugin</artifactId>' <<<"$effective_pom" \
            | grep -oE '<version>[^<]+</version>' | sed -E 's/<[^>]+>//g' | head -n1
        )"
      fi
      if [[ -n "$version" ]]; then
        echo "Kotlin $version (Maven effective-pom, inherited: $dir/pom.xml)"
        return 0
      fi
    fi

    _YaffaText no_kotlin_version build Maven dir "$dir" >&2
    return 1
  fi

  _YaffaText no_kotlin_project dir "$dir" >&2
  return 1
}

# @description Regenerate gen/bash-stuff/ and gen/ps1-stuff/ with YAFFA-P (the Python generator), or run its list, aliases or version command; from any folder
# @param variable string The name of the environment variable holding the YAFFA source folder (e.g. YAFFA_HOME_FOLDER)
# @param options string generate's options (e.g. bash, --help); a first list, aliases or version runs that command instead of generate

function yaffa_p() {
  local variable="$1"
  shift
  local folder="${!variable}"
  if [[ ! -f "$folder/YAFFA-P/src/generator.py" ]]; then
    _YaffaText no_yaffa_folder dir "$folder" file YAFFA-P/src/generator.py variable "$variable" >&2
    return 1
  fi
  # YAFFA-P's own commands go through as they are; anything else is generated.
  case "$1" in
    generate | list | aliases | version) ;;
    *) set -- generate "$@" ;;
  esac
  python "$folder/YAFFA-P/src/generator.py" "$@"
}

# @description Regenerate gen/bash-stuff/ and gen/ps1-stuff/ with YAFFA-K (the Kotlin generator), or run its include-docs or import-omz command; from any folder
# @param variable string The name of the environment variable holding the YAFFA source folder (e.g. YAFFA_HOME_FOLDER)
# @param options string Extra YAFFA-K options, passed on inside Gradle's --args (e.g. --help); a first include-docs or import-omz runs that command instead of generate

function yaffa_k() {
  # Gradle only hands the app what's inside --args="...", so extra options
  # must go in there — appended after the command they'd reach Gradle itself.
  local variable="$1"
  shift
  local folder="${!variable}"
  if [[ ! -f "$folder/YAFFA-K/gradlew" ]]; then
    _YaffaText no_yaffa_folder dir "$folder" file YAFFA-K/gradlew variable "$variable" >&2
    return 1
  fi
  # YAFFA-K's own commands go through as they are; anything else is generated.
  local command="generate "
  [[ $1 == include-docs || $1 == import-omz ]] && command=""
  # When YAFFA-K itself fails (e.g. include-docs --check), it has said why:
  # Gradle's "FAILURE: Build failed" block after that is left out of stderr.
  # Any other Gradle failure (e.g. a compile error) is shown. The exit status
  # is YAFFA-K's/Gradle's either way.
  {
    "$folder/YAFFA-K/gradlew" -p "$folder/YAFFA-K" -q run --args="$command$*" 2>&1 1>&3 3>&- | awk '
      /^FAILURE: Build failed with an exception\.\r?$/ { block = 1 }
      block { buffer = buffer $0 "\n"; if (/finished with non-zero exit value/) app_failed = 1; next }
      /^\r?$/ { blanks = blanks $0 "\n"; next }
      { printf "%s%s\n", blanks, $0; blanks = "" }
      END { if (!app_failed) printf "%s%s", blanks, buffer }
    ' >&2
    return "${PIPESTATUS[0]}"
  } 3>&1
}

# @description Draft Oh My Zsh alias files with YAFFA-K's importer into <user folder>/temp/import/omz/; from any folder
# @param variable string The name of the environment variable holding the YAFFA source folder (e.g. YAFFA_HOME_FOLDER)
# @param plugins string Oh My Zsh plugins to import (default: every plugin with a config/alias_<plugin>_omz.yaml), and importer options such as --skip-review

function import_omz() {
  # Like yaffa_k: the importer's arguments must go inside Gradle's --args.
  local variable="$1"
  shift
  local folder="${!variable}"
  if [[ ! -f "$folder/YAFFA-K/gradlew" ]]; then
    _YaffaText no_yaffa_folder dir "$folder" file YAFFA-K/gradlew variable "$variable" >&2
    return 1
  fi
  "$folder/YAFFA-K/gradlew" -p "$folder/YAFFA-K" -q run --args="import-omz $*"
}

# @description Write each docs/ template's output with files included, with YAFFA-K's include-docs (e.g. README.md from docs/README.md); run from the YAFFA root
# @param options string Templates to write, by name in docs/ (e.g. README) or path (default: every docs/*.md with an output line), and include-docs options such as --check

function include_docs() {
  # Like yaffa_k: the arguments must go inside Gradle's --args.
  if [[ ! -f ./YAFFA-K/gradlew ]]; then
    _YaffaText no_gradle_wrapper wrapper YAFFA-K/gradlew >&2
    return 1
  fi
  ./YAFFA-K/gradlew -p YAFFA-K -q --console=plain run --args="include-docs $*"
}

# @description Rebuild pre-commit and YAFFA-P/.venv on the newest installed Python (C:/Python3* on Windows, else python3), after a Python upgrade removed the one they were built on; from any folder
# @param variable string The name of the environment variable holding the YAFFA source folder (e.g. YAFFA_HOME_FOLDER)

function py_rebuild() {
  # A virtual environment stays tied to the Python it was built on, and Chocolatey
  # installs each minor version in its own C:\Python3<minor>, removing the old one.
  local variable="$1"
  local folder="${!variable}"
  if [[ ! -f "$folder/YAFFA-P/requirements-dev.txt" ]]; then
    _YaffaText no_yaffa_folder dir "$folder" file YAFFA-P/requirements-dev.txt variable "$variable" >&2
    return 1
  fi
  # The newest C:\Python3<minor> (sort -V puts Python315 after Python39), else python3
  local python
  python=$(compgen -G '/c/Python3*/python.exe' | sort -V | tail -n 1)
  [[ -n $python ]] || python=$(command -v python3)
  if [[ -z $python ]]; then
    _YaffaText no_python where "C:/Python3*/python.exe, python3" >&2
    return 1
  fi
  _YaffaText py_rebuild python "$python"
  # uv can't reinstall a tool whose Python is gone: uninstall it first
  uv tool uninstall pre-commit >/dev/null 2>&1
  uv tool install --python "$python" pre-commit || return
  # The hook environments were built on the old Python too
  pre-commit clean && (cd "$folder" && pre-commit install-hooks) || return
  "$python" -m venv --clear "$folder/YAFFA-P/.venv" || return
  local venv_python="$folder/YAFFA-P/.venv/Scripts/python.exe"
  [[ -f $venv_python ]] || venv_python="$folder/YAFFA-P/.venv/bin/python"
  "$venv_python" -m pip install -q -r "$folder/YAFFA-P/requirements-dev.txt"
}
