#!/usr/bin/env bash
# {user}\.bashrc
# ===============
# ~\.bashrc <- executed by bash for non-login shells.
# ==================================================
export HISTCONTROL=ignoredups # ignore consecutive duplicates
export HISTCONTROL=erasedups # erase all earlier duplicates, keep only last

export LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8 # So sorting order, date formats, and error messages are always in US English
 # Get the filename
current_file=${BASH_SOURCE[0]:-<?>}
# NB! Global variable current_filename WILL CHANGE probably when importing other files, so don't use later in this file
current_filename=${current_file##*/} #TODO check if in use (switch to function)
caller_file=${BASH_SOURCE[1]:-<unknown>}

printf 'Running %s  (full name: %s)\n' "${BASH_SOURCE[0]##*/}" "${BASH_SOURCE[0]:-<?>}"
# [[ -v caller_file && -n $caller_file ]] && printf 'dbg_println: (caller_file variable => %s)\n' "${caller_file}"
printf '( starter: %s )\n\n' "$caller_file"

# Need to add the location of commands (created with
export PATH="$HOME/.local/bin:$PATH"

DEBUG_YAFFA=true # <- flag to toggle debug output while configuring bash-stuff

# Need color for texts here in bashrc (before .bash_stuff_colors.sh gets imported) Prefixed COL_
# Hint: The $'...' syntax used here is a special form of quoting in Bash called **ANSI-C Quoting**,
# which allows backslash-escaped characters (like for Escape) to be replaced as specified by the ANSI C standard. `\e`
if [[ ! -v COL_ ]]; then # skip the whole block when already assigned (e.g. bashrc sourced twice)
  readonly COL_=$'\e[0m' # No Color (bash-style ANSI C-quoted string representing the terminal reset code)
  readonly COL_WHITE=$'\e[38;5;255m'
  readonly COL_GRAY=$'\e[1;38;5;244m' # bold + gray (adjust 245–247 for lighter)
  readonly COL_YELLOW=$'\e[38;5;220m'
  readonly COL_CYAN=$'\e[1;38;5;44m' # bold + cyan
  readonly COL_BLUE=$'\e[38;5;39m'
  readonly COL_RED=$'\e[38;5;196m'
  readonly COL_ALERT=$'\e[1;38;5;196m'
  readonly COL_GREEN=$'\e[38;5;34m' # medium green
fi
 #readonly COL_GREEN=$'\e[38;5;82m'   # lighter green
 #DEBUG_COLOR_NAME='COL_GREY' # Name of default debug color
 #printf 'COL_DBG setting:'
 #readonly COL_DBG="${!DEBUG_COLOR_NAME:-COL_GRAY}" # The actual debug color (value)
 #readonly color_name="${DEBUG_COLOR_NAME:-COL_GRAY}"; local color="${!color_name}"
 #printf 'COL_DBG setting:'
 #readonly COL_DBG="$COL_GRAY"

#alias c=clear
#alias gco='git checkout' # Change to branch <name>
#alias gcob='git checkout -b' # Creates a new branch and checks out the new branch
#alias gcom='git checkout main' # Change to branch: main
#alias glg='git log --graph --oneline --decorate'
#alias gld='git log --pretty=format:"%h %ad %s" --date=short'
#alias gp='git pull'
#alias gpr='git pull --rebase'
#alias gs='git status'
#alias gss='git status --short'
#alias mdu='mvn versions:display-dependency-updates'
#alias mddu='mdu'
#alias mvddu=mdu
#alias mcu='printf "\"Maven Check Updates - Dependencies (also check: mcu-p)\" \n" && mdu' # the Maven version of Node 'ncu'
#alias mep='mvn help:effective-pom'
#alias meps='printf "=> mvn help:effective-pom ..." && mep > temp/effective-pom.xml && printf "... saved to ${CYAN}temp/effective-pom.xml${NC}\n"'
#alias mci='mvn clean install'
#alias mi='mvn install'
#alias mvnc='python -m webbrowser https://search.maven.org/' # Open Maven Central Repository
# # My own nice aliases for working with Kotlin development (and Maven)
#alias ktlc='mvn ktlint:check' # format your Kotlin sources
#alias ktlf='mvn ktlint:format' # heck your Kotlin sources for code style violations
#alias ktlr='mvn ktlint:ktlint' # generate project report of code style violations
#alias kt_='kotlinc -version'

PROMPT_COMMAND="history -a; $PROMPT_COMMAND"
# Save and reload the history
export HISTFILE=~/.bash_history
export HISTSIZE=10000 # commands in memory
export HISTFILESIZE=20000 # commands on disk
shopt -s histappend # append instead of overwrite on exit
export HISTCONTROL=ignoredups # ignore consecutive duplicates
 #export HISTCONTROL=erasedups # erase all earlier duplicates, keep only last
export HISTCONTROL=ignorespace # don't save commands prefixed with a space to history

#readonly BASH_STUFF_USE_INTERNAL_DEBUG
#readonly BASH_STUFF_USE_INTERNAL_DEBUG=false
[[ -v BASH_STUFF_USE_INTERNAL_DEBUG ]] || readonly BASH_STUFF_USE_INTERNAL_DEBUG=true
#readonly BASH_STUFF_DEBUG=true                     # <- (Optional) assigning the text string "true" to the variable.
#readonly BASH_STUFF_DEBUG='true'                     # <- (Optional) assigning the text string "true" to the variable.
#readonly BASH_STUFF_DEBUG="$COL_YELLOW" # <- (Optional) constant assigned the color wanted =>  debug=true
#readonly BASH_STUFF_DEBUG=COL_YELLOW # <- (Optional) constant assigned the color wanted =>  debug=true
#readonly BASH_STUFF_DEBUG="$COL_WHITE" # <- (Optional) constant assigned the color wanted =>  debug=true
#readonly BASH_STUFF_DEBUG=COL_WHITE # <- (Optional) constant assigned the color wanted =>  debug=true
#readonly BASH_STUFF_DEBUG="$COL_GRAY"   # <- (Optional) constant assigned the color wanted =>  debug=true
#readonly BASH_STUFF_DEBUG='false'      # <- (Optional) constant assigned the text string "false" -> debug=false
#readonly BASH_STUFF_DEBUG=             # <- (Optional) constant declared, but without any value -> debug=false

# Internal bash-stuff variables/constants are prefixed with "BS" ... "that's not bullshit" :-)
# DEBUG_YAFFA is a flag used to toggle debug output while configuring bash-stuff
# Hint:
# Bash treats values as strings by default.
# Quotes are only strictly necessary if the string contains spaces, special characters (like $, *, ;),
# or to prevent globbing (wildcard expansion)
#DEBUG_YAFFA=true      # <- assigning the text string 'true' to the variable.
#DEBUG_YAFFA=false     # <- assigning the text string 'false' to the variable.
#DEBUG_YAFFA=report    # <- assigning the text string 'report' to the variable.
#DEBUG_YAFFA=bingo     # <- assigning the text string 'bingo' to the variable.

# Check if Argument is a Declared Variable
# If you pass the name of a variable to a function, you can check if it has been declared using declare -p.

function is_variable() {
  if [[ -z "$1" ]]; then
    echo "Error: No variable name provided"
    return 1
  fi

  if declare -p "$1" &>/dev/null; then
    echo "$1 is a defined variable"
    return 0
  else
    echo "$1 is just a string (or undefined)"
    return 1
  fi
}

function is_int() {
  # Optional: maybe print an error message
  if [[ $# -eq 0 || -z "$1" ]]; then
    printf 'Error: "is_int" requires one non-empty argument! No variable name provided (at %s:%s)\n' \
      "${BASH_SOURCE[1]##*/}" \
      "${BASH_LINENO[0]}" >&2
    return 1
  fi

  # Returns 0 (true) if the argument is a valid integer, 1 (false) otherwise.
  [[ $# -eq 1 && "$1" =~ ^-?[0-9]+$ ]]
  #    $# -eq 1: Ensures exactly one argument was passed.
  #       If the function is called without arguments (is_int), it will correctly return false (1)
  #       instead of potentially succeeding against an empty string.
  #    ^-?: The ^ anchors to the start of the string, and -? optionally allows a single leading negative sign.
  #    [0-9]+$: Matches one or more digits and ensures the string ends ($) immediately after them, preventing strings like "123abc" from passing.
  #    No return needed:
  #       In Bash, the exit status of a function is the exit status of the last command executed.
  #       Since returns 0 on match and 1 on mismatch, the function behaves like a boolean check automatically.
}

# Example Usage:
# if is_int "$var"; then
#     echo "Valid integer!"
# fi

# Check if Argument is an Integer

function check_integer() {
  local arg="$1"
  if [[ "$arg" =~ ^-?[0-9]+$ ]]; then
    echo "It's an integer"
  else
    echo "It's not an integer"
  fi
}

function println() { # printf + turn off color and add a newline
 #    debug_show_pos
 #    debug_show_params "$@"
  printf -- "$@"
  printf '\n%b' "$COL_" # always turn off color setting
}

#    printf '%s\n%b' "${@:1}" "$COL_" # printf & add newline + reset color (constant 'COL_')

# debug_show_params "$@"

function debug_show_params() {
  echo 'TODO debug_show_params'
  local param_count=$#
  # Loop from 1 to the total number of parameters
  local i
  for (( i = 1; i <= param_count; i++ )); do
    # ${!i} is indirect expansion: if i=1, it evaluates to $1
    printf -- '\t[%s] (%d. -> "%s")\n' "${LINENO[0]}" "$i" "${!i}" >&2
  done

}

function dbg_info() {
  # Print the current stack trace to stdout/stderr to visualize the loop
  # FUNCNAME: [0]=dbg_function, [1]=caller, [2]=grand-caller...
  local stack_trace=$(printf " -> %s" "${FUNCNAME[@]:1}")

  #    dbg_info ' %s (call @ %s:%s) [Stack: %s]' \
  println ' %s (call @ %s:%s) [Stack: %s]' \
    "${FUNCNAME[1]}" \
    "${BASH_SOURCE[2]##*/}" \
    "${BASH_LINENO[1]}" \
    "$stack_trace" >&2
  return 0

  printf -- ' ℹ️%b ' "$COL_BLUE"
  printf -- " $@"
  # reset color (with constant 'COL_') & add a newline
  printf -- '%b\n' "$COL_"
  return 0
}

function dbg_function() {
  #    local print_stacktrace="${1:-false}"
  #    if [[ print_stacktrace != 'false']]; then
  #    # Print the current stack trace to stdout/stderr to visualize the loop
  #    # FUNCNAME: [0]=dbg_function, [1]=caller, [2]=grand-caller...
  local stack_trace=$(printf " -> %s" "${FUNCNAME[@]:1}")

  dbg_info ' %s (call @ %s:%s) [Stack: %s]' \
    "${FUNCNAME[1]}" \
    "${BASH_SOURCE[2]##*/}" \
    "${BASH_LINENO[1]}" \
    "$stack_trace" >&2
#  return 0
#  #    fi
#
#  #    dbg_info ' %s (call @ %s:%s)' \
#  #        "${FUNCNAME[1]}" \
#  #        "${BASH_SOURCE[2]##*/}" \
#  #        "${BASH_LINENO[1]}" >&2
#  #    return 0
#
#  printf -- ' ℹ️%b ' "$COL_BLUE"
#  printf -- " $@"
#  # reset color (with constant 'COL_') & add a newline
#  printf -- '%b\n' "$COL_"
  return 0
}

function test_printf() {
  dbg_function
  local func_name="${FUNCNAME[0]}"
  local line_no_caller="${BASH_LINENO[0]}"
  local param_count=$#
  #    printf '\tGOT %s PARAMS\n' "$param_count"

  if ((param_count == 0)); then
    #        printf ' [%s] without any params!\n' "${LINENO[0]}" >&2
    _alert "\t[${LINENO[0]}] Error: Missing argument to function $func_name (caller @ $line_no_caller)" >&2
    return 1
  else
    printf -- '[%s] ENTERED %s (caller @ %s)' "${LINENO[0]}" "$func_name" "$line_no_caller" >&2
    #        printf -- ' with %s params:%b\n' "$#" "$COL_YELLOW" >&2
    #        printf -- ' with %s params:%b\n' "$#" "$COL_YELLOW" >&2
    printf -- ' with %s params:%b\n' "$param_count" "$COL_YELLOW" >&2
    #        printf -- '\t[%s] with %s params:%b\n' "${LINENO[0]}" "$param_count" "$COL_YELLOW" >&2
  fi

  #    debug_show_params "${@:2}"
  # Loop from 1 to the total number of parameters
  local i
  for (( i = 1; i <= param_count; i++ )); do
    # ${!i} is indirect expansion: if i=1, it evaluates to $1
    printf -- '\t[%s] (%d. -> "%s")\n' "${LINENO[0]}" "$i" "${!i}" >&2
    #        printf -- '\t[%s] (%d. -> "%s")\n' "${LINENO[0]}" "$i" "${!i}" >&2
  done
  printf '\n%b' "$COL_"
  return 0
}

function printf_tester() {
  echo 'in printf_tester:'
  dbg_function
  test_printf '\t: stack_index=%s \n' "${1:-<?>}"
  return

  echo '   in printf_tester'

  echo 'test_printf 0:'
  test_printf
  _alert '-----'
  echo 'test_printf 1:'
  test_printf 'passing one param'
  _alert '-----'
  echo 'test_printf 2:'
  test_printf 'passing two params' 'this is second'
  _alert '-----'
  echo 'test_printf 1 variable:'
  first='A string variable'
  test_printf "${first}"
  return 0
}

# -----------------------------------------------------------------------------
# Function: dbg_printf
# Description: Prints a debug message to stdout with optional color formatting.
#              Automatically appends a newline and resets the color after printing.
#
# Usage: dbg_printf [COLOR] "FORMAT_STRING" [ARGUMENTS...]
#
# Parameters:
#   COLOR (Optional) : An ANSI color code (e.g., COL_YELLOW).
#                      If the first argument starts with an ANSI escape sequence,
#                      it is treated as the color.
#                      Default: COL_GRAY (if no color is provided).
#   FORMAT_STRING    : The printf-style format string.
#   ARGUMENTS        : Optional arguments corresponding to placeholders in the
#                      format string (e.g., %s, %d).
#
# Examples:
#   dbg_printf "System check started."
#   dbg_printf "$COL_YELLOW" "Warning: Disk space low (%d%%)" 15
# -----------------------------------------------------------------------------

function dbg_printf() {
  dbg_function
  local param_count=$#
  local func_name="${FUNCNAME[0]}"
  if ((param_count == 0)); then
    _alert "Error: missing argument to function %s from caller:1 %s" "$func_name" "$(get_caller_info 1)" >&2
    return # TODO: Is it OK to return here?
  fi
  debug_show_params
  #    printf '\tENTERED f %s with %s params (1. -> "%s")\n' "$func_name" "$param_count" "$1"
  printf -- '¤\t%s: ENTERED f %s with %s params (1. -> "%s")\n' "${LINENO[0]}" "$func_name" "$param_count" "$1" >&2
  if ((param_count == 2)); then
    printf -- '¤\t%s: ENTERED f %s with %s params (2. -> "%s")\n' "${LINENO[0]}" "$func_name" "$param_count" "${2:-<->}" >&2
  fi
  printf '\t%s: ENTERED f %s with %s params 1(1. -> "%s")\n' "${LINENO[0]}" "$func_name" "$param_count" "$1" >&2
  printf '\t%s: ENTERED f %s with %s params 2(2. -> "%s")\n' "${LINENO[0]}" "$func_name" "$param_count" "$2" >&2
  println '\t%s: ENTERED ln %s with %s params 3(1. -> "%s", 2. -> "%s")\n' "${LINENO[0]}" "$func_name" "$param_count" "$1" "$2" >&2
  return
  #    param_info "$1"
  [[ "$1" == "INTERNAL" ]] \
    && [[ ${BASH_STUFF_USE_INTERNAL_DEBUG:-true} == true ]] \
    && println "INTERNAL so return!"
  #    println "%b\t%s:%b param_count=%d" "$COL_YELLOW" "$func_name" "$COL_DBG" "$param_count"
  local caller_name="${FUNCNAME[1]}"
  if [[ ! -v COL_DBG ]]; then # COL_DBG not yet assigned
    println '\t%bdbg_printf: COL_DBG not yet assigned!' "$COL_YELLOW"
    debug_color_name="${DEBUG_COLOR_NAME:-COL_GRAY}"

    # Accept only debug_color_name that refer to an actually-declared color variable.
    if ! declare -p "$debug_color_name" &>/dev/null; then
      println "\t%bdbg_printf WARN: unknown/invalid color name '%s'! ('COL_GRAY' will be used)" "$COL_YELLOW" "$debug_color_name" >&2
      debug_color_name='COL_GRAY'
    fi

    COL_DBG="${!debug_color_name}"
    #    readonly DEBUG_COLOR_NAME="$color_name"
    println '\t%bdbg_printf DEBUG: COL_DBG setting done!' "$COL_DBG"
    println "\t%bdbg_printf DEBUG: Color name '%s' was used to assign COL_DBG!" "$COL_DBG" "$debug_color_name"
  else
    println '\t%bdbg_printf DEBUG: COL_DBG was already assigned!' "$COL_DBG"
  fi

  #    #    local default_color_name="DEBUG_COLOR_NAME"
  #    #    local color_name="${!default_color_name}" # -> "COL_GRAY"
  #    println "DEBUG -->\t %s -->\t %s <-- dbg_printf caller :" "$(get_caller_info 2)" "$(get_caller_info 1)"
  #    #    printf 'XX%bXX THIS IS PRINTED IN THE COLOR XX%bXX' "$color" "$COL_"
  #
  #    if ((param_count == 0)); then
  #        _alert "Error: missing argument to function %s from caller: %s" "$func_name" "$(get_caller_info 1)"
  #        println "\tA==="
  #        debug_show_params "$@"
  #        println "\tB==="
  #        return 1
  #    fi
  #    #    if [[ "$1" == "INTERNAL" ]]; then                # 1.param value is TODO
  #    #        [[ ${BASH_STUFF_USE_INTERNAL_DEBUG:-true} != true ]] && return
  #    #        color="$1"                               # Assign passed color
  #    #        shift                                    # Remove the color argument
  #    #    elif [[ "$1" == $'\e'* ]]; then                # 1.param value is actually a color
  #    if [[ "$1" == $'\e'* ]]; then                # 1.param value is actually a color
  #        color="$1"                               # Assign passed color
  #        shift                                    # Remove the color argument
  #    elif [[ "$1" =~ ^COL_[A-Za-z0-9_]+$ ]]; then # 1.param value is the name of a color #TODO use only: A-Z_
  #        if [[ ! -v "$1" ]]; then
  #            _alert "Passed argument '$1' to 'function %s' from caller: '%s' have not been declared! (Maybe a TYPO?)" \
  #                "$func_name" "$(get_caller_info 1)"
  #            #            printf '\tError: Unknown argument (%s) to 'function %s' from caller: '%s'\n' "$func_name" "$(get_caller_info 1)"
  ##            return
  #        fi
  #
  #        # param value is a recognised variable (color *name*)
  #        local color_name="$1"           #  of variable named by $1
  #        local color="${!1}"             # indirect expansion: value of variable named by $1
  #        if is_ansi_color_name "$color_name"; then # only accept if it looks like an ANSI escape
  #        if is_ansi_color "$param"; then # only accept if it looks like an ANSI escape
  #            #TODO is_variable_defined "$param"
  #            color="$param"
  #            shift
  #        else
  #            printf '\tError: Unknown "COL_" - NOT an ANSI color (%s) %s\n' "$1"
  #            printf '\tError: Unknown argument (%s) to function %s from caller: %s\n' "$func_name" "$(get_caller_info 1)"
  #        fi
  #        #    else
  #        #        color="$1" # Assign passed color
  #        #        default="${!DEBUG_COLOR_NAME}"
  #    fi
  #    if [[ ! -v BASH_STUFF_DEBUG ]]; then             # BASH_STUFF_DEBUG not defined, alert and use default
  #        if [[ ! -v DEBUG_YAFFA_UNKNOWN_ALERTED ]]; then # NO alert given, so alert now
  #            println "%bdbg_printf: \tBASH_STUFF_DEBUG NOT CONFIGURED!%b default debug_color_name='$debug_color_name'" "$COL_RED" "$color"
  #            println "%bdbg_printf: \tConfigure it with: %bBASH_STUFF_DEBUG=COL_YELLOW %b # <- use specified debug color" "$color" "$COL_WHITE" "$color"
  #            println "%bdbg_printf: \t               or: %bBASH_STUFF_DEBUG=true       %b # <- use default debug color" "$color" "$COL_WHITE" "$color"
  #            println "%bdbg_printf: \t               or: %bBASH_STUFF_DEBUG=false      %b # <- turn of debug output" "$color" "$COL_WHITE" "$color"
  #            # Declaring constant to indicate alert given
  #            readonly DEBUG_YAFFA_UNKNOWN_ALERTED=true
  #        fi
  #    else
  #        if is_ansi_color "$BASH_STUFF_DEBUG" ; then # BASH_STUFF_DEBUG has been defined with a color use that color
  #            color="$BASH_STUFF_DEBUG"                  # BASH_STUFF_DEBUG overrides old setting of COL_DBG
  #            println "%b\tdbg_printf: BASH_STUFF_DEBUG was a color (direct)" "$color"
  #        elif [[ "$BASH_STUFF_DEBUG" == "true" ]]; then
  #            println "%b\tdbg_printf: BASH_STUFF_DEBUG was 'true'" "$COL_RED"
  ##        elif [[ "$BASH_STUFF_DEBUG" == $'\e'* ]]; then # BASH_STUFF_DEBUG has been defined with a color use that color
  #        elif [[ "$BASH_STUFF_DEBUG" == $'COL_'* ]]; then # BASH_STUFF_DEBUG has been defined with a COL_* use that color
  #            color="${!BASH_STUFF_DEBUG}"
  #            println "%b\tdbg_printf: BASH_STUFF_DEBUG was a color name ($BASH_STUFF_DEBUG)" "$color"
  #        fi
  #    fi
  #    #        local color="$COL_GRAY"                                # Default color: use COL_GRAY
  #
  #    # Check if the first argument starts with an escape sequence (\e)
  #    if [[ "$1" == "" ]]; then
  #        #         dbg_println "\t ==> %s" "$(get_caller_info)"
  #        #         dbg_println "\t ==> %s" "$(get_caller_info 1)"
  #        printf '\t%b(dbg_printf: First parameter to dbg_println was an empty string @%s )\t' "$COL_ALERT" "$(get_caller_info 1)"
  #    fi
  #
  #    printf "${color}$@" # Print the color code, then the rest of the passed arguments
  #    # Print color prefix, then the user's printf-format and args
  #    printf '%b' "$color"
  #    println "$@"
}

function dbg_println() {
  dbg_info ' %s (@ %s:%s)' \
    "${FUNCNAME[0]}" \
    "${BASH_SOURCE[1]##*/}" \
    "${BASH_LINENO[0]}" >&2

  # Pass all arguments exactly as they were received
  dbg_printf "$@"
  dbg_info "$@"
  # then turn off color and add a newline
  print "%b\n" "$COL_"
  # Alternative add a newline (which also will turn off color)
  #    println ''

}

function debug_INTERNAL() {
  printf -- '(debug_INTERNAL) @ %s\n' "$(get_caller_info)"
  println '(debug_INTERNAL) @ %s\n' "$(get_caller_info)"
  println '\t(debug_INTERNAL)(Called by  %s)' "$(get_caller_info 1)"
  #    [[ ${BASH_STUFF_USE_INTERNAL_DEBUG:-true} == true ]] && dbg_println "$@"
  #    [[ ${BASH_STUFF_USE_INTERNAL_DEBUG:-true} == true ]] && dbg_println "INTERNAL $@"
  if [[ ! -v BASH_STUFF_INTERNAL_DEBUG_INFO ]]; then # NO info given yet, so info now
    println "debug_INTERNAL: NO info given, so info now!" #//SAH TODO
    case "${BASH_STUFF_USE_INTERNAL_DEBUG-}" in
    true | TRUE)
      printf 'debug_INTERNAL: Internal debug is enabled\n'
      ;;
    *)
      printf 'debug_INTERNAL: Internal debug is disabled\n'
      ;;
    esac
    if [[ -n ${BASH_STUFF_USE_INTERNAL_DEBUG-} ]]; then
      println 'debug_INTERNAL: BASH_STUFF_USE_INTERNAL_DEBUG is configured (non-empty)'
    else
      println 'debug_INTERNAL: BASH_STUFF_USE_INTERNAL_DEBUG is NOT configured (unset or empty)'
    fi

    # Declaring constant to indicate info given
    [[ -v BASH_STUFF_INTERNAL_DEBUG_INFO ]] || readonly BASH_STUFF_INTERNAL_DEBUG_INFO=true
    # TODO Maybe have a variable 'alreadyInformedAbout' that contain hint to already informed info
    # alreadyInformedAbout += 'INTERNAL'
    # and a function isInfomationGiven 'INTERNAL'
  fi
  case ${BASH_STUFF_USE_INTERNAL_DEBUG-} in
  true | TRUE)
    printf 'debug_INTERNAL is enabled\n'
    ;;
  *)
    printf 'debug_INTERNAL is disabled\n'
    return
    ;;
  esac

  # Pass all arguments exactly as they were received
  println "$@"
  #    dbg_println "$@"
}

function _alert() {
  printf -- ' 😡%b ' "$COL_ALERT"
  printf -- " $@"
  # reset color (with constant 'COL_') & add a newline
  printf -- '%b\n' "$COL_"
  return 0
}

function is_ansi_color() {
  dbg_println "\t ==> %s" "$(get_caller_info)"
  [[ $1 =~ ^$'\e'\[[0-9]+(;[0-9]+)*m$ ]]
}

function debug_function_call() {
  debug_show_pos
  debug_show_params "$@"
  local func_name="${FUNCNAME[0]}"
  local caller_name="${FUNCNAME[1]}"
  local params=$#
  first="$1"
  dbg_println "$func_name got $params parameters"
  #    local i=1
  #    local arg=""
  #    for arg in "$@"; do
  ##        dbg_println COL_RED "\t$params parameter(s) supplied for function $func_name! (${i}.: '$arg')"
  #        ((i++))
  #    done

  #    local i=1
  #    for arg in "$@"; do
  #      dbg_println COL_YELLOW "\t$params parameter(s) supplied for function $func_name! (${i}.: '$arg')"
  #      ((i++))
  #    done
  debug_show_pos 'Showing1:'
  #    my_smart_printf "$1"
  my_smart_printf "$first"
  debug_show_pos 'Showing2:'
  my_smart_printf "$2"
  #    local param_info "$first"
  [[ $params -eq 0 ]] \
    && debug_show_pos "1) eq 0 && $params parameter(s) supplied to function $func_name!"
  [[ $params -ne 0 ]] \
    && dbg_println "2) ne 0 && Got $params parameter(s) supplied to function $func_name!"
  [[ $params -eq 1 ]] \
    || debug_show_pos "3) eq 1 || $params parameter(s)?"
  [[ ! $params ]] \
    && dbg_println "4.1) !params && $params parameter(s)?"
  [[ ! $params ]] \
    || dbg_println "4.2) !params || $params parameter(s)?"
  [[ $params ]] \
    && dbg_println "5.1) params && $params parameter(s) supplied to function $func_name!"
  [[ $params ]] \
    || dbg_println "5.2) params || $params parameter(s) supplied to function $func_name!"
  [[ $params -ne 0 ]] \
    || dbg_println "6) ne 0 || $params parameter(s) supplied to function $func_name"
  [[ $params -eq 0 ]] \
    && dbg_println "7) eq 0 && $params parameter(s) supplied to function $func_name"
  [[ $params -eq 0 ]] \
    && dbg_println "8) eq 1 && $params parameter(s) supplied to function $func_name \
       => Will not show parameters related to function $caller_name!"
  printf "%b $caller_name " COL_DBG
  [[ $params -ne 0 ]] \
    && printf "'%s' " "$@"
  println ''
  debug_show_pos 'END'
}

function debug_shell_vars() {
  debug_show_pos
  debug_show_params "$@"
  debug_show_pos # && return
  debug_show_pos '' # && return
  debug_show_pos 'Returning from:' # && return
  debug_show_pos COL_YELLOW 'Returning from:' # && return
  debug_show_pos "Returning from: %b" COL_CYAN \
    && return
  #    local func_name="${FUNCNAME[0]}"
  local params=$#
  debug_show_pos 'Dummy1'
  #    [[ $params -eq 0]] && println "1No parameter(s) supplied"
  # dbg_println "1No parameter(s) supplied to function $func_name!  =>  Will list all variables!"
  #    [[ $params -ne 0 ]] && dbg_println "2No parameter(s) supplied to function $func_name!  =>  Will list all variables!"
  local prefix=$1
  #    local param="COL_"
  local txt=$2
  local params="$@" # All function parameters
  local grep_options='' # Accumulated grep options
  local last_param=''
  local _params_to_handle=''
  #    debug_show_pos "About to call: debug_function_call \"<param>\" "
  #    debug_function_call "<param>"
  debug_show_pos 'About to call: debug_function_call \$@ '
  debug_function_call "$@"
  debug_show_pos "About to call: debug_function_call \"\$prefix\" \"\$txt\" "
  debug_function_call "$prefix" "$txt"
  #    debug_show_pos

  # Fill the Bash array shell_vars with the names of shell variables whose names start with $prefix,
  # sorted alphabetically (one name per array element, with newlines removed).
  mapfile -t shell_vars < <(
    compgen -v "$param" \
      | sort
  )
  printf "All Declared variables:$variable\n"
  dbg_println "All Declared variables: '$param'*"

  for variable in "${shell_vars[@]}"; do
    # Indirect expansion to get value of the variable named in $variable
    value=${!variable}
    dbg_println "D1          value: '***$value***'"
    if [[ ${#value} -gt 35 ]]; then
      value="${value:0:30} ..."
      dbg_println "D2 shortened value: '$value'"
    fi
    --continue --quit --abort --skip
    # Only print non-empty value values
    #        [[ -n $value ]] || continue
    #        [[ $constant == BSC_ || $constant == BSC_ALERT || $constant == BSC_UNDERLINE_ON || $constant == BSC_UNDERLINE_OFF ]] && continue
    #        [[ $variable == BSC_DBG ]] && continue

    local COL_WIDTH=40
    #        dbg_println "COL_WIDTH=$COL_WIDTH"
    # Skip printing when the value is the reset code variable BSC_
    if [[ "$variable" == "__"* ]]; then
      dbg_println "D3 : $variable "
    fi
    #        if [[ $variable == 'COL_ALERT' ]]; then
    #            continue
    #        fi
    if [[ $variable == 'COL_' ]]; then
      variable='(reset code)'
    fi
    printf '%b |1a %-*s |2%b %-*s  %-*s  %b|3\n' \
      COL_CYAN "$COL_WIDTH" "$variable" "$value" "$COL_WIDTH" "$variable" "$COL_WIDTH" "$colorDemo" COL_DBG
    #            continue
  done
  debug_show_pos 'Returning from: '
}

function no_args_passed() {
  # True (exit status 0) only when *no* arguments were passed.
  # Note: calling with an empty string (e.g. f '') is still 1 argument.
  (($# == 0))
}

# Function used in debugging to show caller position (debug_text might override color)

function debug_show_pos() {
  local param_count=$#
  if ((param_count == 0)); then
    dbg_println 'NO args to debug_show_pos'
  fi
  #    printf "$COL_YELLOW"
  #    printf 'debug_show_pos 1-> Got %d args\n' "$#"
  dbg_printf '\ndebug_show_pos -> Got %d args\n' $param_count
  #    printf -v arg_info ' _->_ Got %d args:' "$#"
  #    printf "$BASH_STUFF_DEBUG"
  if ((param_count != 0)); then
    # Pass all arguments exactly as they were received
    #        dbg_printf "$@"
    dbg_printf "$@"
    #        printf -- "$@"
  fi
  #    return
  #    printf ' %s' "$(get_caller_info 1)"
  #    printf '\n'
  #        return
  #        dbg_printf "-- $@"
  #    printf '\n Ø2 '
  #    dbg_printf "$@"
  printf '_3_:'
  dbg_println '@ %s' "$(get_caller_info 1)"
  #    printf '_4_:'
  #    dbg_println "@ $debug_text %s" "$(get_caller_info 1)"
  return
  #    local debug_text=''
  #    if [[ $# -eq 1 ]]; then
  #        debug_text="$1"
  #    fi
  #    dbg_printf "@"
  #    dbg_println "$@"
  #    local arg_info=" _->_ Got $# args: $*"
  local arg_info='SAH'
  #TODO check 1
  # TODO check 2
  #TODO: check 3
  #FIXME check 1
  # FIXME check 2
  #FIXME: check 3
  printf -v arg_info ' _->_ Got %d args:' "$#" #TODO sjekk OK
 #    printf -v arg_info ' _->_ Got %d args:' #TODO sjekk OK

  local a escaped
  for a in "$@"; do
    escaped=$a
    escaped=${escaped//\\/\\\\} # \  -> \\
    escaped=${escaped//\"/\\\"} # "  -> \"
    escaped=${escaped//$'\n'/\\n} # newline -> \n (optional)
    escaped=${escaped//$'\t'/\\t} # tab -> \t (optional)
    escaped=${escaped//$'\e'/\\e} # ESC -> \e (optional)
    arg_info+=" \"$escaped\""
  done

  #    printf '%s\n' "$arg_info"
  #    return

  #    dbg_println "$arg_info"
  #    println 'HERE'
  #    println "$arg_info"

  #    dbg_printf "@ $1"
  dbg_printf "@ $(get_caller_info 1)"
  #    dbg_println "$BASH_STUFF_DEBUG" "@$debug_text %s" "$(get_caller_info 1)"

  if no_args_passed "$@"; then
    arg_info = 'No args passed'
  fi
  #    dbg_println " $arg_info"
  println "__1__Got $# args: $*"
  #    println "$arg_info"
}

function my_smart_printf() {
  local param="$1"
  println 'BEFORE'
  debug_show_pos
  println 'AFTER'
  dbg_println "param=$param"
  println 'AFTER2'

  # 1. Get location of the caller
  local caller_file=${BASH_SOURCE[1]##*/}
  #    local caller_file=${BASH_SOURCE[1]}
  local caller_line_num="${BASH_LINENO[0]}"
  # 1. Fix: Handle relative paths if PWD changed or if file is in HOME
  if [[ ! -f "$caller_file" ]]; then
    if [[ -f "$HOME/$caller_file" ]]; then
      # Fallback: found it in home directory (common for .bashrc)
      caller_file="$HOME/$caller_file"
    else
      # Error: Cannot locate the source file
      _alert "DEBUG: Source file '%s' not found. Cannot parse variable name.\n" "$caller_file"
      _alert 'DEBUG: Source file "%s" not found. Cannot parse variable name.\n\' "$caller_file"
      # Return or proceed with just value
      dbg_println "Actual value passed is:%b $param\" COL_CYAN
            dbg_println 'Actual value passed is:%b %s" COL_CYAN "$param"
      return
    fi
  fi

  # 2. Read the specific line from the source file
  # (Requires "sed' which is standard in Git Bash/Linux)
  local source_code_line=$(sed "${caller_line_num}q;d" "$caller_file")

  # 3. Simple parsing (Demonstration only)
  # We look for the function name, followed by spaces, then capture the arg
  # This regex assumes the call looks like: function_name "$var"
  if [[ "$source_code_line" =~ ${FUNCNAME[0]}[[:space:]]*\"\$([a-zA-Z_][a-zA-Z0-9_]*)\" ]]; then
    local detected_var_name="${BASH_REMATCH[1]}"
    debug_show_pos
    dbg_println "You passed the variable named: %b'$detected_var_name' %b= $param %b(from line $caller_line_num in '$caller_file')" COL_YELLOW COL_CYAN COL_GRAY
  else
    _alert "Could not detect a variable name in source: $source_code_line \t%b <- line $caller_line_num in '$caller_file'" "$COL_CYAN"
    dbg_println COL_YELLOW "$source_code_line \t%b <- line $caller_line_num in '$caller_file'" COL_GRAY
  fi

  dbg_println COL_CYAN "Actual value passed: %b\"$@\"" COL_YELLOW
  dbg_println COL_CYAN "Actual value passed: %b\"$param\"" COL_YELLOW
}

function param_info() {
  debug_show_pos
  dbg_println 'param_info -> info about param:'
  #    printf '%s\n' "${@:1}"
  #    printf 'This is the info:\t'
  dbg_println 'Parameter:\t%s XXX' "${@:1}"
  debug_show_pos
  local param="$1"
  local COL_WIDTH=40
  printf 'b:%b |1b cw:%-*s|2b:%b cw:%-*s cw:%-*s  b:%b|3\n' \
    COL_RED "$COL_WIDTH" "param" "value" "$COL_WIDTH" "variable" "$COL_WIDTH" "colorDemo" COL_DBG
  if is_ansi_color "$param"; then
    #        printf '\n printf: -p1:[%s]\n printf: -p2:[%s]\n %b' "$1" "$2" COL_

    #        printf '\n printf: +p0|===%s===|\n' "$2"
    dbg_println "$param" 'is_ansi_color!'
    #TODO use println:
    printf '\t printf: +pa1_| is_ansi_color: %b###<color>###%b |\n' "$1" COL_DBG
    printf '\t printf: +pa2|\"%b' "$2"
    printf '\t printf: +pa20|\n\"\n%b\n' "${@:2}"
    printf '\t printf: +pa20|"%b"\n' "${@:2}"
    printf '\t printf: +pa2_|"%b"' "${@:2}"
    printf '\t printf: +pa2a|"%b\n' "$1" "${@:2}"
    printf "\n$2\n" "${@:3}" # "${@:3}" if function potentially got more than 2 params send the rest to printf
    printf '\t printf: +p2b|"%b\n&&&&\n' "$1"
    printf "${@:2}" # "${@:2}" if function potentially got more than 1 param send the rest to printf
    printf '\n\t%b"=== |\n' COL_DBG
  else
    printf '\n%b printf: +p1a| !is_ansi_color: ###%b<NO color>%b###|\n' COL_DBG COL_ COL_DBG
    printf '\n printf: +p2_|"%b\n' "${@:1}"
    printf '\n printf: +p2_|"_%b_"\n' "${@:1}"
    printf '\t|¤¤ %b ¤¤|\n' COL_DBG
    printf ' printf: +p1b|%b\n' "${@:1}"
    printf ' printf: +p1c|%s%b\n' "[?\n$1]" "${@:1}"
    printf ' printf: +p1d|%s%b\n' "[?" "${@:1}"
    printf '  %b |##\n' COL_DBG
  fi
  printf ' dbg_println printf: %b\n' COL_
}

function test_show_func_call_info() {
  dbg_println '\t ==> %s' "$(get_caller_info)"
  show_func_call_info
}

function test_getFileInfo() {
  dbg_println '\t ==> %s' "$(get_caller_info)"
  printf '%b test_getFileInfo:%b \t' COL_YELLOW COL_DBG
  local info=$(getFileInfo)
  printf "$info\n"
}

function get_func_name() {
  local stack_index="${1:-1}"
  #    dbg_printf '_ get_func_name: stack_index=%d \n' "$stack_index"
  test_printf 'get_func_name: stack_index=%s \n' "${1:-1}"
  test_printf "get_func_name: stack_index=$stack_index"
  #    dbg_println "_ get_func_name: stack_index=$stack_index"
  return 2
  #    printf "$stack_index"
  local max_stack_index=${#BASH_LINENO[@]}

  # Validate that stack_index is a non-negative integer
  if [[ ! "$stack_index" =~ ^[0-9]+$ ]]; then
    _alert 'Error: Invalid stack_index argument1: "%s" (when calling "%s") - Must be a non-negative integer!\n' "${stack_index}" "${FUNCNAME[0]}" >&2
    return 2
  fi

  local status=0
  local func_name="?"
  printf "DEBUG: stack_index=$stack_index ${FUNCNAME[0]} was called from the file0 ${BASH_SOURCE[0]} at line number ${LINENO[0]} \n\n"
  return 1

  #    printf "(si) $stack_index"
  #    return

  # 1. Manually check for conditions
  if [[ ! "$stack_index" =~ ^[0-9]+$ ]]; then
    status=2
  elif ((stack_index >= ${#FUNCNAME[@]})); then
    status=1
  else
    # Only access the array if validation passed
    func_name="${FUNCNAME[$stack_index]}"
  fi

  printf "$status"
  return
  case "$status" in
  0)
    printf '%s' "$func_name"
    ;;
  1)
    printf 'ERROR: Stack frame index "%s" out of bounds.\n' "$stack_index" >&2
    return 1
    ;;
  2)
    printf "ERROR: Stack frame index invalid: '%s'! Must be a non-negative integer.\n" "$stack_index" >&2
    return 2
    ;;
  esac
}

function get_caller_line() {
  local stack_index="${1:-1}"
  local max_stack_index=${#BASH_LINENO[@]}

  # Validate that stack_index is a non-negative integer
  if [[ ! "$stack_index" =~ ^[0-9]+$ ]]; then
    _alert 'Error "%s": Invalid stack_index argument2: "%s" (when calling "%s") - Must be a non-negative integer!\n' "hallo" "$stack_index" "${FUNCNAME[0]}" >&2
    return 2
  fi

  # Ensure the requested stack frame exists
  if [[ "$stack_index" -ge "$max_stack_index" ]]; then
    _alert 'Error: stack_index out of bounds: "%d" (Max index is "%d" in this call to "%s")!\n' "$stack_index" "$((max_stack_index - 1))" "${FUNCNAME[0]}" >&2
    return 1
  fi

  printf "%s" "${BASH_LINENO[$stack_index]}"
}

function get_caller_info() {
  local stack_index="${1:-0}"
  printf 'get_caller_info()\n'
  # Check if we have 1 argument and if it is a valid integer (digits only)
  if [[ $# -eq 1 && "$1" =~ ^[0-9]+$ ]]; then
    stack_index="$1"
  fi
  # Capture output and exit code
  local line_number=${BASH_LINENO[stack_index]}
  local exit_status=$?

  case "$exit_status" in
  0)
    local bash_source=${BASH_SOURCE[stack_index + 1]}
    local func_name=${FUNCNAME[stack_index]}
    printf '%s was called from the file1 %s at line number %s}\n' "${FUNCNAME[stack_index]}" "${BASH_SOURCE[stack_index + 1]}" "$line_number" >&2
    printf "${FUNCNAME[stack_index]} was called from the file2 ${BASH_SOURCE[stack_index + 1]} at line number $line_number}\n"
    ;;
  1)
    printf 'Error: stack_index "%s" out of bounds.\n' "$stack_index" >&2
    return 1
    ;;
  2)
    printf 'Error: Invalid stack_index provided ("%s"). Must be a non-negative integer.\n' "$stack_index" >&2
    return 2
    ;;
  esac
}

function test_getFileInfo() {
  println '\t ==> %s' "$(get_caller_info)"
  local info=$(getFileInfo 'xxx')
  printf "{ $info }\n" # => unknown argument
}

function get_caller_info() {
  local stack_index="${1:-0}"
  # Check if we have 1 argument and if it is a valid integer (digits only)
  if [[ $# -eq 1 && "$1" =~ ^[0-9]+$ ]]; then
    stack_index="$1"
  fi
  #    println "DEBUG: format_caller_info($stack_index)"
  #    local input_info="${FUNCNAME[stack_index + 1]}"
  local input_info="...$(get_func_name stack_index)..."
  #    local input_info="$1"
  case "$input_info" in
  "")
    echo 'caller: <unknown>'
    ;;
  "source")
    echo 'caller: "<source>"'
    ;;
  *)
    echo "caller: function $input_info"
    ;;
  esac
}

function is_bash_stuff_settings_OK() {
  println 'In is_bash_stuff_settings_OK'
  debug_show_pos
  println 'In is_bash_stuff_settings_OK1'
  if [[ -z "$BASH_STUFF_PATH" ]]; then # The -z operator directly checks if a string is empty
 #    debug_show_pos
    dbg_println "Reported by ${FUNCNAME[0]}:"
    _alert 'BASH_STUFF_PATH not configured!'
    _alert 'You need to set BASH_STUFF_PATH to location of bash-stuff folder!'
    dbg_println COL_YELLOW "\tFailure reported! ( => Returning from $(get_caller_info 0) )"
    return 1 # Signal failure
  fi
  println 'In is_bash_stuff_settings_OK2'
  [[ "${BASH_STUFF_DEBUG:-not}" == 'not' ]] \
    && dbg_println 'BASH_STUFF_DEBUG not configured! (=> NO debug!)'
  println 'In is_bash_stuff_settings_OK3'
  [[ "$BASH_STUFF_DEBUG" == 'false' ]] \
    && dbg_println 'BASH_STUFF_DEBUG = false!  (=> NO debug!)'
  println 'In is_bash_stuff_settings_OK4'
  [[ "$BASH_STUFF_DEBUG" == 'true' ]] \
    && dbg_println 'BASH_STUFF_DEBUG = true!'
  println 'In is_bash_stuff_settings_OK5'
  [[ "$BASH_STUFF_DEBUG" == $'\e'* ]] \
    && dbg_println 'BASH_STUFF_DEBUG = true! It has been defined with a color, so%b using that color' "$BASH_STUFF_DEBUG"
  println 'In is_bash_stuff_settings_OK6'

  debug_show_pos
  #    [[ -f "$BASH_STUFF_PATH/bashrc_incl.sh" ]] && dbg_println "Found xxx bashrc_incl.sh in 'BASH_STUFF_PATH' -> $BASH_STUFF_PATH"
  if [[ ! -f "$BASH_STUFF_PATH/src/bashrc_incl.sh" ]]; then
    _alert 'Could not find bashrc_incl.sh in "BASH_STUFF_PATH": %s!' "$BASH_STUFF_PATH/src"
    dbg_println '\tReturning from: %s!' "$(get_caller_info 0)"
    return 1 # Signal failure
  else
    debug_show_pos
    dbg_println "🙂\tFound bashrc_incl.sh in 'BASH_STUFF_PATH' -> $BASH_STUFF_PATH/src"
    debug_show_pos
  fi
  #TODO get list of all "BSC_" constants and verify is_ansi_color?

  dbg_println "1🙂\tFound bashrc_incl.sh in 'BASH_STUFF_PATH' -> $BASH_STUFF_PATH/src"
  debug_show_pos
  dbg_println "2🙂\tFound bashrc_incl.sh in 'BASH_STUFF_PATH' -> $BASH_STUFF_PATH/src"
  dbg_println '  is_bash_stuff_settings_OK => OK'
}

#variable =>
#debug_show_pos 'HERE!!'

function test_something {
  #    if is_ansi_color "$COL_"; then
  #        printf "is_ansi_color TRUE!\n"
  #    else
  #        printf "is_ansi_color FALSE!\n"
  #    fi
  printf ''
}

function include_yaffa() {
  # ==== Sten Aksel YAFFA config start ====
  export YAFFA_HOME_FOLDER="$HOME/code/YAFFA" # yaffa "home" source code root folder; YAFFA's own aliases run from it
  printf 'Bash profile: %s\n' "${BASH_SOURCE[0]}"
  export YAFFA_USER_FOLDER="$HOME/.yaffa-user"

  # ==== Sten Aksel YAFFA config end ====

  # ==== Start YAFFA ====
  # Using YAFFA for adding useful functions and aliases to the shell — the same
  # procedure as <user folder>\yaffa_profile.ps1 for PowerShell.
  # YAFFA user folder: $YAFFA_USER_FOLDER, defaults to ~/.yaffa-user (as for the generators)
  local yaffa_user_folder="${YAFFA_USER_FOLDER:-}"
  if [[ -z "$yaffa_user_folder" ]]; then
    yaffa_user_folder="$HOME/.yaffa-user"
    printf 'Environment variable YAFFA_USER_FOLDER not set, using default: %s\n' '~/.yaffa-user'
  fi
  _alert 'Bash HERE 1'
  # A quoted '~' isn't expanded by bash; expand a leading '~' or '~/' (but not '~user')
  case $yaffa_user_folder in
  '~') yaffa_user_folder=$HOME ;;
  '~/'*) yaffa_user_folder="$HOME/${yaffa_user_folder#\~/}" ;;
  esac
  yaffa_user_folder="${yaffa_user_folder%/}" # drop a trailing slash to avoid '//' in paths

  # Your generated files (project + your own aliases) are in <user folder>/gen/bash-stuff
  local yaffaImportFile="$yaffa_user_folder/gen/bash-stuff/func/yaffa-incl.sh"
  _alert 'Bash HERE 2'

  [[ -v YAFFA_INCL ]]  || readonly YAFFA_INCL='default, yaffa, yaffa-dev'
#  readonly YAFFA_INCL='default, yaffa, yaffa-dev'
  #readonly YAFFA_INCL='default, git, kt, mvn, my, yaffa'   # optional; omit to load all groups
  #readonly BASH_STUFF_SHOW_ALIASES='kt, my' # <- Configure the aliases to show on startup
  _alert 'Bash HERE 3'

  local yaffa_generate_hint='Run a YAFFA generator (it creates <user folder>/gen); put your own aliases in <user folder>/config. YAFFA not loaded.'
  if [[ ! -d "$yaffa_user_folder" ]]; then
    printf 'WARNING: YAFFA user folder does not exist: %s\n' "$yaffa_user_folder" >&2
    printf 'WARNING: %s\n' "$yaffa_generate_hint" >&2
    return 1
  fi
  _alert 'Bash HERE 4'

  if [[ ! -f "$yaffaImportFile" ]]; then
    printf "WARNING: YAFFA user folder has no generated files (missing '%s').\n" "$yaffaImportFile" >&2
    printf 'WARNING: %s\n' "$yaffa_generate_hint" >&2
    return 1
  fi
  _alert 'Bash HERE 5'

  source "$yaffaImportFile"
  _alert 'Bash HERE 6'
  _alert '-----1'

  printf 'YAFFA loaded "bash_stuff"!\n'
  return 0

  # =====================================

}
function shell_startup() {
  echo "shell_startup ..."
  include_yaffa
  dbg_function

  #  readonly BSC_=$'\e[0m' # No Color (bash-style ANSI C-quoted string representing the terminal reset code)
  #  readonly BSC_ALERT=$'\e[48;5;196;38;5;229m' # 48;5;196 -> background color red, 38;5;229 -> text color yellow, m -> end the sequence
  #
  #  printf '%b Line 1) ALERT background color!\n'  "$BSC_ALERT"
  #  printf ' Line 2) Also ALERT background color!\n'
  #  printf ' Line 3) NO ALERT background color!\n'
  #  printf ' Line 4) NO ALERT background color!\n'

  dbg_printf "(_) ${FUNCNAME[0]} was called from the file ${BASH_SOURCE[0]} at line number ${LINENO[0]}\n" >&2
  eval "$(zoxide init bash)"
  return
  is_bash_stuff_settings_OK \
    || _alert "Returning from $(get_caller_info)" \
    && return 1
  #    printf 'DEBUG: (get_caller_line 0)="%d" (line position here in function "%s" writing this)\n' "$(get_caller_line 0)" "${FUNCNAME[0]}"
  #    printf 'DEBUG: (get_caller_line _)="%d" (line where this function "%s" was called from)\n' "$(get_caller_line)" "${FUNCNAME[0]}"
  #    printf 'DEBUG: (get_caller_line 1)="%d" (line where this function "%s" was called from)\n' "$(get_caller_line 1)" "${FUNCNAME[0]}"
  #    printf "_ DEBUG get_caller_line _ @ => %s (in file ${BASH_SOURCE[1]} at line ${LINENO[0]})\n" "$(get_caller_line)"
  #    printf "0 DEBUG get_caller_line 0 @ => %s (in file ${BASH_SOURCE[1]} at line ${LINENO[$i]})\n" "$(get_caller_line 0)"
  #    printf "1 DEBUG get_caller_line 1 @ => %s (in file ${BASH_SOURCE[1]} at line ${LINENO[$i]})\n" "$(get_caller_line 1)"

  #    printf 'DEBUG: (get_caller_info)='%s'\n' "$(get_caller_info)"
  #return
  #    printf 'DEBUG: (get_caller_info 1)='%s'\n' "$(get_caller_info 1)"
  #return
  local localName="${FUNCNAME[0]} in file ${BASH_SOURCE[1]}"
  printf 'DEBUG: (get_func_name)  ="%s" from %s\n' "$(get_func_name)" "${FUNCNAME[0]}"

  dbg_printf "(_) ${FUNCNAME[0]} was called from the file ${BASH_SOURCE[0]} at line number ${LINENO[0]}\n" >&2
  return
  printf "(_) %s was called from the file4 ${BASH_SOURCE[1]} at line number ${BASH_LINENO[0]}\n" "$(get_func_name)" >&2
  printf "(_) DEBUG get_caller_line _ @ => %s (${localName} at line ${LINENO[0]})\n" "$(get_caller_line)"
  printf "(_) DEBUG get_caller_line _ @ => %s ($localName at line ${LINENO[0]})\n" "$(get_caller_line)"
  printf "(0) DEBUG get_caller_line 0 @ => %s (${FUNCNAME[0]} in file ${BASH_SOURCE[1]} at line ${LINENO[0]})\n" "$(get_caller_line 0)"
  printf "(1) DEBUG get_caller_line 1 @ => %s (${FUNCNAME[0]} in file ${BASH_SOURCE[1]} at line ${LINENO[0]})\n" "$(get_caller_line 1)"
  printf "(2) DEBUG get_caller_line 2 @ => %s (${FUNCNAME[0]} in file ${BASH_SOURCE[1]} at line ${LINENO[0]})\n" "$(get_caller_line 2)"
  #    printf "$(get_caller_info)"
  printf '(3) DEBUG shell_startup: (get_caller_line)="%s"\n' "$(get_caller_line)"
  printf '(4 0) DEBUG shell_startup: (get_caller_line 0)="%s"\n' "$(get_caller_line 0)"
  printf '(5 1) DEBUG shell_startup: (get_caller_line 1)="%s"\n' "$(get_caller_line 1)"
  printf '(6 2) DEBUG shell_startup: (get_caller_line 2)="%s"\n' "$(get_caller_line 2)"
  printf '(7 3) DEBUG shell_startup: (get_caller_line 3)="%s"\n' "$(get_caller_line 3)"
  printf '(8 a) DEBUG shell_startup: (get_caller_line a)="%s"\n' "$(get_caller_line a)"

  printf 'DEBUG: (get_func_name A)  ="%s" from %s\n' "$(get_func_name A)" "${FUNCNAME[0]}"
  printf 'DEBUG: (get_func_name)  ="%s" from %s\n' "$(get_func_name)" "${FUNCNAME[0]}"
  printf 'DEBUG: (get_func_name 0)="%s" from %s\n' "$(get_func_name 0)" "${FUNCNAME[0]}"
  printf 'DEBUG: (get_func_name 1)="%s" from %s\n' "$(get_func_name 1)" "${FUNCNAME[0]}"
  #    printf 'DEBUG: (get_caller_line A)  =" %s" from %s ==> shell_startup line number\n' "$(get_caller_line A)" "${FUNCNAME[0]}"
  #    printf 'DEBUG: (get_caller_line)  =" %s" from %s ==> shell_startup line number\n' "$(get_caller_line)" "${FUNCNAME[0]}"
  #    printf 'DEBUG: (get_caller_line 0)=" %s" from %s ==> shell_startup line number\n' "$(get_caller_line 0)" "${FUNCNAME[0]}"
  #    printf 'DEBUG: (get_caller_line 1)="%s" from %s ==> shell_startup caller line number\n' "$(get_caller_line 1)" "${FUNCNAME[0]}"
  #    return
  #    #    test_something
  #    #    dbg_show_callstack
  #    println 'TESTING INTERNAL in shell_startup'
  #    debug_INTERNAL 'LETS SEE'
  #    return
  #    println '-- one'
  #    #    dbg_printf COL_CYAN 'one'
  #    #    dbg_printf "$COL_CYAN" 'one'
  #    #    dbg_printf '0=== \n'
  #    #    debug_show_pos '0=== '
  #    debug_show_pos "0===$COL_CYAN === === === === === === === === === === === === === === === === "
  #    show_rc_color_examples
  #    return
  #
  #    debug_show_pos "0===$COL_CYAN === === === === === === === === === === === === === === === === "
  #    debug_show_pos
  #    debug_show_pos "0===$COL_CYAN === === === === === === === === === === === === === === === === "
  #    is_bash_stuff_settings_OK || _alert "Returning from $(get_caller_info 0)" #&& return 1
  #    local importFile="$BASH_STUFF_PATH/src/bash_stuff_examples.sh"
  #    debug_show_pos 'About to source %s!' "$importFile"
  #    [[ -v BASH_STUFF_PATH && -f "$importFile" ]] && source "$importFile"
  #    show_color_examples
  #    show_more_examples
  #    debug_show_pos "1===$COL_CYAN === === === === === === === === === === === === === === === === "
  #    printf 'printf : '
  #    printf 'This first%b show red%b and then back to normal.\n' "$COL_RED" "$COL_"
  #    printf 'printf : '
  #    printf 'This first%b show cyan%b and then back to normal.\n' "$COL_CYAN" "$COL_"
  #    printf 'dbg_println    : '
  #    local MSG_FMT='This first%b show red%b and then %s.'
  #    dbg_println "$MSG_FMT" "$COL_RED" "$COL_WHITE" "white"
  #    printf "println: "
  #    println "$MSG_FMT" "$COL_RED" "$COL_WHITE" "white"
  #    printf "printf : "
  #    printf "$MSG_FMT \n" "$COL_RED" "$COL_" "back to normal"
  #    printf "_alert  : "
  #    _alert "$MSG_FMT" "$COL_RED" "$COL_YELLOW" "yellow"
  #    printf "_alert   (with yellow string):"
  #    _alert "%b$MSG_FMT" "$COL_YELLOW" "$COL_RED" "$COL_YELLOW" "yellow"
  #    debug_show_pos "$COL_CYAN 2=== === === === === === === === === === === === === === === === === "
  #    debug_shell_vars 'COL_' 'Declared color-constants:'
  #    #    debug_shell_vars '__git_' 'Declared git-constants:'
  #    #    debug_shell_vars
  #    #    show_rc_color_examples
  #    debug_show_pos "Returning from: $COL_ALERT" && return 1
  #    is_bash_stuff_settings_OK || _alert "Returning from $(get_caller_info 0)" #&& return 1
  #
  #    # Import the include script for 'bash-stuff'
  #    #    debug_show_pos
  #
  #    # -v BASH_STUFF_PATH: checks that the variable BASH_STUFF_PATH is set and have a value.
  #    # -f "$BASH_STUFF_PATH/src/bash_stuff_colors.sh": checks that the file bash_stuff_colors.sh exists and is a regular file in the src directory.
  #    # If the test succeeds, source loads and executes that script in the current shell (affecting current environment/session).
  #
  #    # Only source a file if BASH_STUFF_PATH is not set && file exists:
  #    local importFile="$BASH_STUFF_PATH/src/bash_stuff_examples.sh"
  #    debug_show_pos 'About to source %s!' "$importFile"
  #    [[ -v BASH_STUFF_PATH && -f "$importFile" ]] && source "$importFile"
  #    debug_show_pos "$COL_CYAN After sourcing %s!" "$importFile"
  #    debug_show_pos "$COL_ALERT Returning from: " && return
  #    dbg_println COL_RED "DEBUG: \tF+\tIncl  bashrc_incl.sh in 'BASH_STUFF_PATH' ($BASH_STUFF_PATH)\n"
  #    dbg_println '------------------------------------------------------------------ printFileInfo (default)'
  #    printf "$(printFileInfo)"
  #    dbg_println '------------------------------------------------------------------ printFileInfo (caller)'
  #    printFileInfo 'caller'
  #    dbg_println '------------------------------------------------------------------ show_func_call_info'
  #    show_func_call_info
  #    dbg_println '------------------------------------------------------------------ test_getFileInfo'
  #    test_getFileInfo
  #    dbg_println '------------------------------------------------------------------ test_getFileInfo ?'
  #    test_getFileInfoX
  #    dbg_println '------------------------------------------------------------------ test_show_func_call_info'
  #    test_show_func_call_info
  #    dbg_println '------------------------------------------------------------------ '
  #    dbg_println '------------------------------------------------------------------ .bashrc importing END\t ^'
  #    dbg_println "Returning from ${FUNCNAME[0]:-_} line ${LINENO[0]:-_ }" && return 1 # Signal failure
  #
  # Save and reload the history
  export HISTFILE=~/.bash_history
  export HISTSIZE=10000 # commands in memory
  export HISTFILESIZE=20000 # commands on disk
  shopt -s histappend # append instead of overwrite on exit
  export HISTCONTROL=ignoredups # ignore consecutive duplicates
 #export HISTCONTROL=erasedups # erase all earlier duplicates, keep only last
  export HISTCONTROL=ignorespace # don't save commands prefixed with a space to history

  #
  #    # Append to the history file, don't overwrite it
  shopt -s histappend
  #
  #    # After each command, append to the history file and reload the history
  PROMPT_COMMAND='history -a; history -c; history -r'
  #    export PATH="/usr/bin:$PATH"
  #
  #    # The -v operator checks if a variable is set (for Bash 4.2+).
  #    if [[ ! -v 'xBASH_STUFF_PATH' ]]; then
  #        _alert "DEBUG: - - -C- Didn't find the environment variable 'BASH_STUFF_PATH'! ( $BASH_STUFF_PATH )\n"
  #        printf "DEBUG: \n$BSC_ALERT                                                                             $BSC_"
  #        printf "DEBUG: \n$BSC_ALERT  $BSC_                                                                         $BSC_ALERT  $BSC_"
  #        printf "DEBUG: \n$BSC_ALERT  $BSC_ $_FG_RED ERROR!  _Variable$_FG_CYAN BASH_STUFF_PATH$_FG_RED is NOT DECLARED!                      $BSC_ALERT  $BSC_"
  #        printf "DEBUG: \n$BSC_ALERT  $BSC_                                                                         $BSC_ALERT  $BSC_  "
  #        printf "DEBUG: \n$BSC_ALERT  $BSC_  Declare variable$_FG_CYAN BASH_STUFF_PATH$BSC_ to point to the 'bash-stuff' folder!  $BSC_ALERT  $BSC_  "
  #        printf "DEBUG: \n$BSC_ALERT  $BSC_                                                                         $BSC_ALERT  $BSC_  "
  #        printf "DEBUG: \n$BSC_ALERT  $BSC_    Example: if 'bash-stuff' location is in your home folder, then use:  $BSC_ALERT  $BSC_  "
  #        printf "DEBUG: \n$BSC_ALERT  $BSC_            $_FG_CYAN export BASH_STUFF_PATH=\"%s\"$BSC_                   $BSC_ALERT  $BSC_  " "~/bash-stuff/src"
  #        printf "DEBUG: \n$BSC_ALERT  $BSC_            $_FG_CYAN export BASH_STUFF_PATH=\"%s\"$BSC_                   $BSC_ALERT  $BSC_  " "\$HOME/bash-stuff/src"
  #        printf "DEBUG: \n$BSC_ALERT  $BSC_                                                                         $BSC_ALERT  $BSC_"
  #        printf "DEBUG: \n$BSC_ALERT                                                                             $BSC_\n"
  #    #   return 1 # Signal failure
  #    fi
  #    if [[ ! -e "$BASH_STUFF_PATH" ]]; then
  #        _alert "DEBUG: \n${BSC_ALERT}WARNING! Location set by 'BASH_STUFF_PATH' does not exist! -> %s $BSC_\n\n" "$BASH_STUFF_PATH"
  #        printf "DEBUG: \n${BSC_ALERT}WARNING! Location set by 'BASH_STUFF_PATH' does not exist! -> %s $BSC_\n\n" "$BASH_STUFF_PATH"
  #        return 1 # Signal failure
  #    fi
  #    if [[ ! -e "$BASH_STUFF_PATH/bashrc_incl.sh" ]]; then
  #        _alert "DEBUG:  $_FG_RED WARNING!$_BSC_ALERT bashrc_incl.sh$BSC_ $_FG_RED=> NOT found (in $BASH_STUFF_PATH)!$BSC_\n"
  #        printf "DEBUG: \n$BSC_ALERT                                                                             $BSC_"
  #        printf "DEBUG:  $_FG_RED WARNING!$_BSC_ALERT bashrc_incl.sh$BSC_ $_FG_RED=> NOT found (in $BASH_STUFF_PATH)!$BSC_\n"
  #        printf "DEBUG: \n$BSC_ALERT                                                                             $BSC_"
  #        printf "DEBUG: \n                                                                       $BSC_\n"
  #        return 1 # Signal failure
  #    fi
  #
  #    dbg_println '- - -G'
  #
  #    # Other none bash-stuff things
  #    alias ed="$IDEA_PRG" # 'ed' aka 'edit' (nice for personal use to edit files with IDEA)
  #
  #    dbg_println '- - -1 (show declared variables)'
  #    ## Function to show declared variables excluding those prefixed with '_'
  #    #dbg_println "Listing declared variables \(excluding those prefixed with '__git'\):"
  #    #for var in $(compgen -v); do
  #    #  if [[ $var != __git* ]]; then
  #    #    dbg_println COL_RED "DEBUG: %s: %s\n" $var "${!var}"
  #    #  fi
  #    #done
  #    #dbg_println "  Variables prefixed with '__git' where not listed!"
  #
  #    #dbg_println '- - -2 (show non-git aliases)'
  #    ##alias | grep -v "git"
  #    ##alias | grep -v "git" | awk -F'[ =]' '{dbg_println COL_RED "DEBUG: %-20s %s\n", $2, substr($0, index($0,$3))}'
  #    #alias | grep -v "git" | awk -F'[ =]' '{gsub(/^'\''|'\''$/, "", $3); dbg_println COL_RED "DEBUG: %-20s %s\n", $2, substr($0, index($0,$3))}'
  #    #
  #    #dbg_println ''
  #    #dbg_println '- - -2 (show git aliases)'
  #    #alias | grep "git" | awk -F'[ =]' '{gsub(/^'\''|'\''$/, "", $3); dbg_println COL_RED "DEBUG: %-20s %s\n", $2, substr($0, index($0,$3))}'
  #    ## Loop through the aliases
  #    #dbg_println "Aliases that do not call 'git':"
  #    #for alias_definition in $(alias -p); do
  #    #  # Extract the alias name and command
  #    #  alias_name=$(dbg_println "$alias_definition" | cut -d'=' -f1 | awk '{print $2}')
  #    #  alias_command=$(dbg_println "$alias_definition" | cut -d"'" -f2)
  #    #
  #    #  # Check if the alias command does not contain 'git'
  #    #  if [[ "$alias_command" != *"git"* ]]; then
  #    #    dbg_println "$alias_name => $alias_command"
  #    #  fi
  #    #done
  #
  #    #else
  #    #dbg_println "- - -E Fant 'BASH_STUFF_PATH' lokasjonen:    $BASH_STUFF_PATH"
  #    #  fi
  #    dbg_println '- - -H'
  #
  #    dbg_println '- - -I'
  #
  #    dbg_println '====='
  #
  #    # EDITOR configuration will set wanted editor when doing git rebase (instead of default vim)
  #    export IDEA_PATH="$HOME/AppData/Local/Programs/IntelliJ\ IDEA\ Ultimate"
  #    # export IDEA_PATH="$HOME/AppData/Local/Programs/IntelliJ IDEA Ultimate"
  #    export IDEA_PRG="$IDEA_PATH/bin/idea64.exe"
  #    export EDITOR="$IDEA_PRG --wait"
  #    alias edit="$IDEA_PRG"                               # (nice for personal use)
  #    TOOLBOX_PATH="$HOME/AppData/Local/JetBrains/Toolbox" # Maybe safer to use Toolbox (if installed)
  #    alias edit="$TOOLBOX_PATH/scripts/idea.cmd"
  #    # alias idea="$TOOLBOX_PATH/scripts/idea.cmd"
  #    alias idea=edit
  #    #alias idea
  #    #alias edit
  #    # filename="$HOME/enfil.txt"
  #    # # filename="${BASH_SOURCE[0]}"
  #    # dbg_println COL_RED "DEBUG: filename (full)  : $filename\n"
  #    # filename="${filename##*/}"
  #    # dbg_println COL_RED "DEBUG: filename (-mappe): $filename\n"
  #    # dbg_println COL_RED "DEBUG: filename (-ende) : ${filename%.*}\n"
  #    # filename="${BASH_SOURCE[0]##*/}"
  #    # dbg_println COL_RED "DEBUG: filename: $filename\n"
  #    # dbg_println COL_RED "DEBUG: skriptnavn som startet  : $0\n"
  dbg_println COL_YELLOW "2=== === === === === === === === === === === === === === ===2 === === "
  dbg_println COL_YELLOW "= - - end shell_startup  - - - - - - - - - - - - - - - - - - - - - -="
  dbg_println COL_YELLOW "3=== === === === === === === === === === === === === === ===3 === === %s (end) " "$(get_caller_info)"
}

#debug_show_pos "(HERE before calling 'shell_startup')$COL_CYAN"

#shell_startup || _alert "GOT ERROR! Check output!"
#dbg_println "-- AAA"
#println 'get_caller_line:'
#printf 'DEBUG: (get_caller_line)="%d"\n' "$(get_caller_line)"
#printf 'DEBUG: (get_caller_line 0)="%d"\n' "$(get_caller_line 0)"
#printf "_ DEBUG get_caller_line _ @ => %s (in file ${BASH_SOURCE[1]} at line ${LINENO[0]})\n"  "$(get_caller_line)"
#printf "0 DEBUG get_caller_line 0 @ => %s (in file ${BASH_SOURCE[1]} at line ${LINENO[$i]})\n" "$(get_caller_line 0)"
#printf "1 DEBUG get_caller_line 1 @ => %s (in file ${BASH_SOURCE[1]} at line ${LINENO[$i]})\n" "$(get_caller_line 1)"

#printf 'DEBUG: (get_caller_line 1)="%d"\n' "$(get_caller_line 1)"
#printf 'DEBUG: (get_caller_line 2)="%d"\n' "$(get_caller_line 2)"
#printf 'DEBUG: (get_caller_info2)="%s"\n' "$(get_caller_info2)"

#printf 'DEBUG: (get_caller_info)='%s'\n' "$(get_caller_info 1)"

#echo "call: printf_tester"
#printf_tester
#return 0
#echo "test_printf 0"
#test_printf
#_alert '-----'
#echo "test_printf 1"
#test_printf 'passing one param'
#_alert '-----'
#echo "test_printf 2"
#test_printf 'passing two params' 'this is second'
#_alert '-----'
#echo "test_printf 1 variable"
#first='A string variable'
#test_printf "${first}"
_alert '-----1'

#
#    stack_index="${1:-<?>}"
#    #    dbg_printf '_ get_func_name: stack_index=%d \n' "$stack_index"
#    printf '\t: stack_index=%s \n' "${1:-1}"
#    printf "\t: stack_index=${stack_index}"
#test_printf 'A\t: first param="%s" \n' "${1:-<?>}"
#    test_printf 'B\t: stack_index=%s \n' "${stack_index}"
#    test_printf "C\t: stack_index=${stack_index} \n"
_alert '-----2'
#return 0
printf_tester "${1:-<?>}"
#echo "==> About to source bashrc_incl.sh" >&2
#source $HOME/code/bash-stuff/src/bashrc_incl.sh
#return 0

_alert '-----3: Calling shell_startup'
echo "Calling shell_startup" >&2
shell_startup
_alert '-----4'
return 0
printf '@0 %s' "$(get_caller_info 0)"
printf '@0 %s' "$(test_get_caller_info 0)"
printf '@() %s' "$(get_caller_info)"
printf '@() %s' "$(test_get_caller_info)"
printf '@ %s' "$get_caller_info"
printf '@ %s' "$test_get_caller_info"
printf '@1 %s' "$(get_caller_info 1)"
printf '@1 %s' "$(test_get_caller_info 1)"
return
dbg_println " 4===1 === === === === === === === === === === === === === === === ===4"
println "TESTING INTERNAL outside"
debug_INTERNAL
#debug_INTERNAL "LETS SEE"
return

echo "Calling shell_startup"
shell_startup
dbg_println " 4=== === === === === === === === === === === === === === === === ===4"
debug_show_pos " === End of"
dbg_println " 5=== === === === === === === === === === === === === === === === ===5"
