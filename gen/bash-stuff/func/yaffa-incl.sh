# shellcheck shell=bash
#
# YAFFA Bash functions
# This file is not from the user folder!
# Source:
# YAFFA/config/bash/yaffa-incl.sh — a library to source, not a script to run.
#
# Configure the following in ~/.bashrc before sourcing this file:
#
#   export YAFFA_USER_FOLDER="$HOME/.yaffa-user"   # your user folder
#   readonly YAFFA_INCL='git, kt, mvn, my'   # optional: tell YAFFA which groups to include; omit to load all groups
#   source "$YAFFA_USER_FOLDER/gen/bash-stuff/func/yaffa-incl.sh"

# Private helpers get a leading underscore plus the prefix: "_Yaffa" #TODO ? "_YaffaFunc" / "_yfunc"
#
# Everything here runs inside the caller's shell, so this file never uses
# 'exit', 'set -e'/'set -u', a top-level 'cd' or changes IFS, and unsets its
# own top-level temporaries at the end (yaffa_main's are local). It is safe to
# source again (e.g. after editing config) and prints nothing in a
# non-interactive shell.

function alert() {
  printf -- ' 😡%b ' "$COL_ALERT"
  printf -- " $@"
  # reset color (with constant 'COL_') & add a newline
  printf -- '%b\n' "$COL_"
  return 0
}

alert 'Bash yaffa-incl.sh 1'

# Bash 4.2+ only ([[ -v ]], local -A): stop here in zsh, sh (bash in POSIX
# mode rejects names like alias-match) or an older bash (e.g.
# macOS' /bin/bash 3.2) rather than fail half-way through loading.
if [ -z "${BASH_VERSION:-}" ] || shopt -oq posix || ((BASH_VERSINFO[0] < 4 || (BASH_VERSINFO[0] == 4 && BASH_VERSINFO[1] < 2))); then
  printf 'YAFFA: yaffa-incl.sh needs bash 4.2 or newer (not sh) - not loaded.\n' >&2
  return 1
fi
# Run as a script ('bash yaffa-incl.sh') it would define everything in a child shell
# that exits right away — say so instead of silently doing nothing. ('exit' is
# fine here: there's no caller's shell to close.)
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  printf 'YAFFA: %s must be sourced, not run: source "%s"\n' "${0##*/}" "$0" >&2
  exit 1
fi

# @description Print a loading message to stdout — only in an interactive shell,
# so a non-interactive one (scp, rsync, 'bash -c', CI) gets no output from sourcing YAFFA
# @param format string printf format
# @param args string printf arguments
function _YaffaInfo() {
  [[ $- == *i* ]] || return 0
  # shellcheck disable=SC2059 # the format is the caller's
  printf "$@"
}

# Guarded: yaffa-incl.sh can be re-sourced within the same shell process (e.g. bats
# runs every @test in one file's process sequentially), and a plain 'readonly'
# would abort that re-source with "readonly variable".
[[ -v CYAN_   ]] || readonly CYAN_=$'\e[1;38;5;44m' # bold + cyan
[[ -v YELLOW_ ]] || readonly YELLOW_=$'\e[1;33m' # bold + yellow
[[ -v RESET_  ]] || readonly RESET_=$'\e[0m'

# @description Print the value of one key=value line of a generator.properties file ('#' starts a comment line; a "quoted" value is taken exactly as written between the quotes), or a default
# @param file string The properties file (a missing file gives the default)
# @param key string The key to look up, e.g. output.step
# @param default string The value when the file has no such key
function _YaffaProperty() {
  local _file="$1" _key="$2" _value="$3" _line _k
  if [[ -f "$_file" ]]; then
    while IFS= read -r _line || [[ -n "$_line" ]]; do
      _line="${_line%$'\r'}"
      [[ "$_line" =~ ^[[:space:]]*(#|$) || "$_line" != *=* ]] && continue
      _k="${_line%%=*}"
      [[ "${_k//[[:space:]]/}" == "$_key" ]] || continue
      _YaffaPropertyValue _value "${_line#*=}"
    done <"$_file"
  fi
  printf '%s' "$_value"
}

# @description Set a variable to a generator.properties value from what follows the '=': trimmed, or exactly what's between "quotes"
# @param var string The variable to set
# @param raw string The text after the '='
function _YaffaPropertyValue() {
  local _ypv_value="$2"
  _ypv_value="${_ypv_value#"${_ypv_value%%[![:space:]]*}"}"
  _ypv_value="${_ypv_value%"${_ypv_value##*[![:space:]]}"}"
  [[ "$_ypv_value" == \"*\" && ${#_ypv_value} -ge 2 ]] && _ypv_value="${_ypv_value:1:${#_ypv_value}-2}"
  printf -v "$1" '%s' "$_ypv_value"
}

# @description Set a variable to a template with each <placeholder> replaced by its value, in one pass (a value's own text is never replaced again; an unknown placeholder stays as written)
# @param var string The variable to set
# @param template string The template, e.g. '  <name> => <command>'
# @param pairs string Placeholder names and values, e.g. name hi command 'echo hi'
function _YaffaFormat() {
  local _yf_var="$1" _yf_rest="$2" _yf_done="" _yf_re='<([A-Za-z]+)>'
  shift 2
  local -A _yf_values=()
  while (($# >= 2)); do
    _yf_values["$1"]="$2"
    shift 2
  done
  while [[ "$_yf_rest" =~ $_yf_re ]]; do
    _yf_done+="${_yf_rest%%"${BASH_REMATCH[0]}"*}"
    if [[ -v "_yf_values[${BASH_REMATCH[1]}]" ]]; then
      _yf_done+="${_yf_values[${BASH_REMATCH[1]}]}"
    else
      _yf_done+="${BASH_REMATCH[0]}"
    fi
    _yf_rest="${_yf_rest#*"${BASH_REMATCH[0]}"}"
  done
  printf -v "$_yf_var" '%s' "$_yf_done$_yf_rest"
}

alert 'Bash yaffa-incl.sh 2'

# Output layout (SPEC.md §4), from generator.properties two folders up: in
# gen/ next to the <shell>-stuff/ folders, or in config/ when sourced from
# config/func/bash/ itself. One template per kind of line printed while an
# alias runs (_YaffaCall, _YaffaReq); a missing key keeps the default layout.
_prop_file="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)/generator.properties"

_YAFFA_FMT_DESCRIPTION="$(_YaffaProperty "$_prop_file" output.description '  <description>')"
_YAFFA_FMT_STEP="$(_YaffaProperty "$_prop_file" output.step '  <name> => <command>')"
_YAFFA_FMT_MESSAGE="$(_YaffaProperty "$_prop_file" output.message '  [<level>] <message>')"
# The order of output.description and output.step in the file is the order
# they're shown (a key the file doesn't have comes last): 1 shows the steps first.
alert 'Bash yaffa-incl.sh 3'

_YAFFA_STEPS_FIRST=0
if [[ -f "$_prop_file" ]]; then
  while IFS= read -r _prop_line || [[ -n "$_prop_line" ]]; do
    [[ "$_prop_line" == *=* ]] || continue
    _prop_key="${_prop_line%%=*}"
    _prop_key="${_prop_key//[[:space:]]/}"
    [[ "$_prop_key" == output.description ]] && break
    [[ "$_prop_key" == output.step ]] && _YAFFA_STEPS_FIRST=1 && break
  done <"$_prop_file"
fi

# The functions' messages (SPEC.md §4): every message.<key> of
# generator.properties, read once here and printed with _YaffaText.
declare -gA _YAFFA_MESSAGES=()
if [[ -f "$_prop_file" ]]; then
  while IFS= read -r _prop_line || [[ -n "$_prop_line" ]]; do
    _prop_line="${_prop_line%$'\r'}"
    [[ "$_prop_line" =~ ^[[:space:]]*message\.([A-Za-z0-9_]+)[[:space:]]*=(.*)$ ]] || continue
    _YaffaPropertyValue "_YAFFA_MESSAGES[${BASH_REMATCH[1]}]" "${BASH_REMATCH[2]}"
  done <"$_prop_file"
fi
# The user folder when YAFFA_USER_FOLDER isn't specified (SPEC.md §3.1) — the
# generators' default too; yaffa_main expands a leading '~'.
_prop_user_default="$(_YaffaProperty "$_prop_file" yaffa_user_folder.default '~/.yaffa-user')"

# Usage: _YaffaText [-v var] <key> [name value...]
# @description Print one of the functions' messages (message.<key> in generator.properties) with its <placeholders> filled in, or set var to it; a key the file doesn't have gives message.<key>
# @param -v string Set this variable instead of printing (like printf -v)
# @param key string The message's key without "message.", e.g. no_gradle_wrapper
# @param pairs string Placeholder names and values, e.g. dir .
function _YaffaText() {
  local _yt_var="" _yt_text
  if [[ "$1" == -v ]]; then
    _yt_var="$2"
    shift 2
  fi
  local _yt_key="$1"
  shift
  if [[ -v "_YAFFA_MESSAGES[$_yt_key]" ]]; then
    _YaffaFormat _yt_text "${_YAFFA_MESSAGES[$_yt_key]}" "$@"
  else
    _yt_text="message.$_yt_key"
  fi
  if [[ -n "$_yt_var" ]]; then
    printf -v "$_yt_var" '%s' "$_yt_text"
  else
    printf '%s\n' "$_yt_text"
  fi
}

# @description Print one requirement or runtime message to stderr, laid out by output.message
# @param level string fix, warn or error
# @param message string What to report
function _YaffaMessage() {
  local _line
  _YaffaFormat _line "$_YAFFA_FMT_MESSAGE" level "$1" message "$2"
  printf '%s\n' "$_line" >&2
}

# @description Set a variable to the arguments as a command line shows them: a space before each, single-quoted unless it's a plain word
# @param var string The variable to set
# @param args string The arguments, e.g. --check 'two words'
function _YaffaArgsText() {
  local _yat_var="$1" _yat_arg _yat_text=""
  shift
  for _yat_arg in "$@"; do
    if [[ "$_yat_arg" =~ ^[A-Za-z0-9_./:=@%+,-]+$ ]]; then
      _yat_text+=" $_yat_arg"
    else
      _yat_text+=" '${_yat_arg//"'"/"'\''"}'"
    fi
  done
  printf -v "$_yat_var" '%s' "$_yat_text"
}

# @description Print an optional description (yellow), followed by a "<name> => <cmd>" diagnostic (cmd in cyan) to stderr, then eval cmd, forwarding any extra args
# @param name string Alias name, shown in the diagnostic line
# @param cmd string Shell command to eval
# @param desc string Optional description, printed in yellow above the diagnostic line (each line of a multi-line desc gets its own line)
function _YaffaCall() {
  local name="$1" cmd="$2" desc="${3:-}"
  # 'desc' and any forwarded arguments are optional, so guard the shift: with
  # fewer than 3 positionals 'shift 3' shifts nothing and name/cmd would leak
  # into the argument list forwarded below.
  (($# >= 3)) && shift 3 || shift "$#"
  # The arguments the command is run with are shown after it on its line,
  # uncolored so they stand out from the alias's own command.
  local _args_text
  _YaffaArgsText _args_text "$@"
  # When cmd starts with another YAFFA alias (e.g. meps => mep), this call is
  # one step of a chain: remember its "name => cmd" line and let the last
  # alias of the chain print every step line, one per line — instead of each
  # alias printing its own block. The description shown is the first alias's,
  # the one the user typed (or the last alias's, when the first has none).
  # All of it goes to stderr, so a redirect in the command (meps' '> temp/…')
  # doesn't capture it, and neither does piping the alias's output.
  local _first="${cmd%%[[:space:]]*}" _definition
  _definition="$(alias -- "$_first" 2>/dev/null)"
  if [[ "$_definition" == *"='_alias_func_"* || "$_definition" == *"='_YaffaCall "* ]]; then
    ((${#_YAFFA_STEPS[@]})) || _YAFFA_DESC="$desc"
    local _step
    _YaffaFormat _step "$_YAFFA_FMT_STEP" name "$name" command "$CYAN_$cmd$RESET_$_args_text"
    _YAFFA_STEPS+=("$_step")
  else
    ((${#_YAFFA_STEPS[@]})) && [[ -n "$_YAFFA_DESC" ]] && desc="$_YAFFA_DESC"
    local -a _desc_lines=() _steps=("${_YAFFA_STEPS[@]}")
    if [[ -n "$desc" ]]; then
      local _desc_line _line
      # Strip a single trailing newline (YAML '|' block scalars keep one) so it
      # doesn't read as a spurious blank last line below.
      while IFS= read -r _desc_line; do
        _YaffaFormat _line "$_YAFFA_FMT_DESCRIPTION" description "$YELLOW_$_desc_line$RESET_"
        _desc_lines+=("$_line")
      done <<<"${desc%$'\n'}"
    fi
    _YAFFA_STEPS=() _YAFFA_DESC=""
    local _step
    _YaffaFormat _step "$_YAFFA_FMT_STEP" name "$name" command "$CYAN_$cmd$RESET_$_args_text"
    _steps+=("$_step")
    # Description and steps in the order generator.properties lists them.
    if ((_YAFFA_STEPS_FIRST)); then
      printf '%s\n' "${_steps[@]}" "${_desc_lines[@]}" >&2
    else
      printf '%s\n' "${_desc_lines[@]}" "${_steps[@]}" >&2
    fi
  fi
  # Appending '"$@"' unconditionally is a *parse-time* syntax error for any
  # compound command (while/for/if) ending in a redirection — e.g.
  # `while ...; done < <(...) "$@"` fails to parse even when $@ is empty,
  # since a compound command's redirection can't be followed by another
  # word. Only append it when there's actually something to forward.
  if (($# > 0)); then
    eval "$cmd" '"$@"'
  else
    eval "$cmd"
  fi
  local rc=$?
  # A chain that stopped early (e.g. an inner requirement failed before its
  # _YaffaCall) must not leak its remembered steps into the next call.
  _YAFFA_STEPS=() _YAFFA_DESC=""
  # 127 is bash's dedicated "command not found" exit status — distinct from
  # a command that ran and merely failed on its own. This is a safety net
  # for aliases with no explicit `requires:` guard for cmd (e.g. a
  # typo, or a function that isn't actually sourced) —
  # not a replacement for `requires:`, which still catches this before ever
  # attempting the call.
  if ((rc == 127)); then
    local _text
    _YaffaText -v _text command_not_available command "$cmd"
    _YaffaMessage error "$_text"
  fi
  return $rc
}

# Usage: _YaffaReqTest <type> <target>
# @description Check a single precondition: return 0 if met, 1 if not, 2 if the requirement type is malformed
# @param type string Requirement type: file | dir | cmd | env | expr
# @param target string What to check: a file or dir path, a command name, an environment variable name, or an expression
function _YaffaReqTest() {
  case "$1" in
  file) [[ -f "$2" ]] ;;
  dir) [[ -d "$2" ]] ;;
  cmd) command -v "$2" &>/dev/null ;;
  env) [[ -n "${!2}" ]] ;;
  expr) eval "$2" ;;
  *)
    local _text
    _YaffaText -v _text unknown_requirement_type type "$1"
    _YaffaMessage error "$_text"
    _YaffaText requirement_types >&2
    return 2
    ;;
  esac
}

# @description Succeed if one of the arguments is --help: an alias called for its help skips its requirement checks
# @param args string The alias's arguments
function _YaffaHelpAsked() {
  local arg
  for arg in "$@"; do
    [[ "$arg" == "--help" ]] && return 0
  done
  return 1
}

# Usage: _YaffaReq <type> <target> <fail_msg> [fix_run] [fix_msg] [fix_on_fail]
# @description Evaluate a precondition and apply an optional fix, reporting the outcome
# @param type string Requirement type: file | dir | cmd | env | expr (see _YaffaReqTest)
# @param target string What to check (see _YaffaReqTest)
# @param fail_msg string Error text shown when the requirement is unmet
# @param fix_run string Optional command run to fix an unmet requirement before giving up
# @param fix_msg string Optional text shown while running fix_run (default: message.fixing, "Fixing: <target>")
# @param fix_on_fail string What to do if the fix doesn't help: abort (default) or warn and continue
function _YaffaReq() {
  local type="$1" target="$2" message="$3"
  local fix_run="${4:-}" fix_msg="${5:-}" fix_on_fail="${6:-abort}"

  _YaffaReqTest "$type" "$target"
  local rc=$?
  ((rc == 0)) && return 0
  ((rc == 2)) && return 2 # malformed requirement: never satisfiable, never optional

  if [[ -n "$fix_run" ]]; then
    [[ -n "$fix_msg" ]] || _YaffaText -v fix_msg fixing target "$target"
    _YaffaMessage fix "$fix_msg"
    if eval "$fix_run" && _YaffaReqTest "$type" "$target"; then
      return 0
    fi
    if [[ "$fix_on_fail" == "warn" ]]; then
      _YaffaMessage warn "$message"
      return 0
    fi
    _YaffaMessage error "$message"
    return 1
  fi

  _YaffaMessage error "$message"
  return 1
}

# @description Set the caller's `command` variable to its second argument: the command of a _YaffaCall line (see alias-match)
# @param name string The alias name (ignored)
# @param command string The command
function _YaffaCommandArg() {
  command="$2"
}

# @description List defined aliases whose name/command match a pattern (each one line, alias <name>='<command>', via grep), optionally only the ones YAFFA generated
# @param pattern string Pattern to grep for; whichever argument isn't a recognized option; optional with -y or -g
# @param -             Invert the match (exclude aliases matching pattern); also: --invert, -inv
# @param -n            Include line numbers in the output
# @param -y            Only the aliases YAFFA generated (calling _alias_func_<name> or _YaffaCall); also: --yaffa
# @param -g string Only the aliases of this YAFFA group, i.e. from alias_<group>.yaml (implies -y); may be repeated; also: --group
# @param --            End of options, so a pattern starting with '-' can still be passed
# @param --help        Show how to use alias-match and its options (also shown without arguments); also: -?
function alias-match() {
  local func_name="${FUNCNAME[0]}"
  # Called without arguments, it shows how to use it.
  (($# == 0)) && set -- --help

  # This function's own file is <bash-stuff>/func/yaffa-incl.sh, next to the alias_<group>.sh files.
  local bash_stuff="${BASH_SOURCE[0]%/*}/.."
  local -a grep_opts=() group_files=()
  local pattern="" yaffa_only=""

  while (($# > 0)); do
    case "$1" in
    - | --invert | -inv) grep_opts+=(--invert-match) ;;
    -n) grep_opts+=(--line-number) ;;
    -y | --yaffa) yaffa_only=1 ;;
    --help | '-?')
      printf '%s\n' \
        "Usage: $func_name [options] [--] [pattern]" \
        "List the defined aliases whose line, alias <name>='<command>', matches pattern (grep)." \
        "" \
        "Options:" \
        "  -?, --help           Show this help" \
        "  -, -inv, --invert    Only the aliases NOT matching pattern" \
        "  -n                   Show the line numbers of the matches" \
        "  -y, --yaffa          Only the aliases YAFFA generated; pattern is then optional" \
        "  -g, --group <group>  Only the aliases of YAFFA group <group> (alias_<group>.yaml); implies -y; may be repeated" \
        "  --                   End of options, so pattern may start with '-'" \
        "" \
        "Examples:" \
        "  $func_name git        The aliases matching 'git'" \
        "  $func_name - git      The aliases NOT matching 'git'" \
        "  $func_name -g git     The aliases of YAFFA group git"
      return 0
      ;;
    -g | --group)
      if (($# < 2)); then
        printf '  [error] %s: %s needs a group name -> exiting\n' "$func_name" "$1" >&2
        return 1
      fi
      if [[ ! -f "${bash_stuff}/alias_$2.sh" ]]; then
        printf "  [error] %s: no YAFFA group '%s' (no alias_%s.sh) -> exiting\n" "$func_name" "$2" "$2" >&2
        return 1
      fi
      group_files+=("${bash_stuff}/alias_$2.sh")
      yaffa_only=1
      shift
      ;;
    --)
      shift
      break
      ;;
    *) pattern="$1" ;;
    esac
    shift
  done
  # A pattern after '--' takes precedence over one seen during option parsing
  (($# > 0)) && pattern="$1"

  if [[ -z "$pattern" && -z "$yaffa_only" ]]; then
    printf '  [error] %s: no pattern supplied -> exiting\n' "$func_name" >&2
    return 1
  fi

  local listing
  listing="$(alias)"
  if [[ -n "$yaffa_only" ]]; then
    # A YAFFA alias calls its wrapper function or, a simple one, _YaffaCall
    # directly (SPEC.md §3.2).
    listing="$(grep -E -- "^alias [^=]+='(_alias_func_|_YaffaCall )" <<<"$listing")" || return
  fi
  if ((${#group_files[@]} > 0)); then
    # A simple alias carries no trace of its file in the shell, so take the
    # group's alias names from its generated alias_<group>.sh.
    local -A in_group=()
    local name line in_listing=""
    while IFS= read -r name; do
      in_group["$name"]=1
    done < <(sed -nE 's/^alias ([^=]+)=.*/\1/p' "${group_files[@]}")
    while IFS= read -r line; do
      name="${line#alias }"
      name="${name%%=*}"
      [[ -n "${in_group[$name]:-}" ]] && in_listing+="${line}"$'\n'
    done <<<"$listing"
    [[ -n "$in_listing" ]] || return 1
    listing="${in_listing%$'\n'}"
  fi

  # A YAFFA alias is listed with the command it runs, alias <name>='<command>',
  # so a pattern can match that command — as in PowerShell. bash itself lists
  # an alias with requirements by its wrapper (_alias_func_<name> <name>), and
  # a simple one by its whole _YaffaCall line.
  local shown="" value command name line func
  # A wrapper's (first) _YaffaCall line names the command. All wrappers are
  # read from one declare -f: a subshell per alias is slow (seconds for a few
  # hundred aliases in Git Bash on Windows). It's read from a variable, not a
  # pipe, which read would take a byte at a time.
  local -A call_of=()
  local -a wrappers=()
  while IFS= read -r line; do
    name="${line#alias }"
    name="${name%%=*}"
    value="${BASH_ALIASES[$name]:-}"
    [[ "$value" == _alias_func_* ]] && wrappers+=("${value%% *}")
  done <<<"$listing"
  if ((${#wrappers[@]} > 0)); then
    local definitions
    definitions="$(declare -f "${wrappers[@]}")"
    func=""
    while IFS= read -r line; do
      if [[ "$line" == _alias_func_*" ()"* ]]; then
        func="${line%% *}"
      elif [[ -n "$func" && -z "${call_of[$func]+set}" && "$line" =~ ^[[:space:]]*_YaffaCall[[:space:]] ]]; then
        call_of["$func"]="$line"
      fi
    done <<<"$definitions"
  fi
  # One shell word: quoted parts ('...', "...", \x) and plain characters.
  local word="((\"[^\"]*\"|'[^']*'|\\\\.|[^[:space:]\"'\\\\])+)"
  while IFS= read -r line; do
    name="${line#alias }"
    name="${name%%=*}"
    value="${BASH_ALIASES[$name]:-}"
    command=""
    if [[ "$value" == _alias_func_* ]]; then
      value="${call_of[${value%% *}]:-}"
    fi
    # Its arguments are <name> <command> [<description>], quoted as generated.
    # Only the first two words are evaluated: a multi-line description (in a
    # wrapper) continues past this line, so its quote isn't closed here.
    if [[ "$value" =~ ^[[:space:]]*_YaffaCall[[:space:]]+$word[[:space:]]+$word ]]; then
      eval "_YaffaCommandArg ${BASH_REMATCH[1]} ${BASH_REMATCH[3]}"
    fi
    if [[ -n "$command" ]]; then
      line="alias $name='${command//"'"/"'\''"}'"
    fi
    shown+="${line}"$'\n'
  done <<<"$listing"
  listing="${shown%$'\n'}"

  # An empty pattern (allowed with -y/-g) matches every line.
  grep "${grep_opts[@]}" -- "$pattern" <<<"$listing"
}

# @description Load YAFFA into this shell: the alias groups YAFFA_INCL names (every group when it's unset or '*'; the yaffa group always), the project's functions, then the user's own
function yaffa_main() {
  alert 'Bash yaffa-incl.sh yaffa_main 1'

  # The files sourced below run inside this function: the functions and aliases
  # they define are global anyway, and these locals are gone when it returns.
  local _func_dir _stuff_dir _self _user_dir _groups _group _script _text
  # The files loaded, counted for the summary at the end
  local _groups_loaded=0 _functions_loaded=0 _user_loaded=0
  _func_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  # The generated folder (bash-stuff/) this func/ is in
  _stuff_dir="${_func_dir%/*}"
  _self="${_func_dir}/${BASH_SOURCE[0]##*/}"
  # The user folder whose config/func/bash/ functions are sourced last (below):
  # YAFFA_USER_FOLDER, else yaffa_user_folder.default (read above) — the same default
  # as the generators. A leading '~' is expanded here, since a quoted
  # YAFFA_USER_FOLDER='~/...' in ~/.bashrc isn't tilde-expanded by bash.
  _user_dir="${YAFFA_USER_FOLDER:-$_prop_user_default}"
  _user_dir="${_user_dir/#\~/$HOME}"

  # Abbreviate $HOME as '~'. The tilde must be escaped: an unescaped one is
  # tilde-expanded back into $HOME before the substitution, so nothing changes.
  _YaffaInfo 'YAFFA was included and initialized by "%s":\n' "${BASH_SOURCE[0]/#"$HOME"/\~}"
  _YaffaInfo '\n  YAFFA_INCL = "%s"\n  YAFFA_USER_FOLDER = "%s"\n\t _stuff_dir = "%s"\n\n' \
    "$YAFFA_INCL" "${_user_dir/#"$HOME"/\~}" "${_stuff_dir/#"$HOME"/\~}"
  alert 'Bash yaffa-incl.sh yaffa_main 2'
  printf 'Bash yaffa-incl.sh yaffa_main 2\n'

  # Every alias group when YAFFA_INCL is unset, empty or '*'
  if [[ -n "${YAFFA_INCL:-}" && "${YAFFA_INCL// /}" != '*' ]]; then
    _YaffaInfo '(YAFFA in "yaffa-incl.sh"!) YAFFA_INCL => %s (Loading wanted aliases!)\n' "$YAFFA_INCL"
    # The yaffa group (yaffa, yaffa-p, yaffa-k) is always loaded, so a user
    # can regenerate whichever groups YAFFA_INCL names; silently when there's none.
    if [[ -f "${_stuff_dir}/alias_yaffa.sh" ]]; then
      source "${_stuff_dir}/alias_yaffa.sh"
      ((++_groups_loaded))
    fi
    IFS=',' read -ra _groups <<<"$YAFFA_INCL"
    for _group in "${_groups[@]}"; do
      _group="${_group// /}"
      [[ -z "$_group" || "$_group" == yaffa ]] && continue
      _script="${_stuff_dir}/alias_${_group}.sh"
      _YaffaInfo '(YAFFA in "yaffa-incl.sh"!) => %s\n' "${_script/#"$HOME"/\~}"
      if [[ -f "$_script" ]]; then
        source "$_script"
        ((++_groups_loaded))
      else
        _YaffaText -v _text no_alias_group group "$_group"
        _YaffaMessage warn "$_text"
      fi
    done
  else
    _YaffaInfo '\nFound no YAFFA_INCL variable (or it is "*")! Will load all available aliases! (YAFFA info from "yaffa-incl.sh"!)\n'
    for _script in "${_stuff_dir}"/alias_*.sh; do
      _YaffaInfo ' => %s\n' "${_script/#"$HOME"/\~}"
      if [[ -f "$_script" ]]; then
        source "$_script"
        ((++_groups_loaded))
      else
        printf '  [warn] no such alias file: %s\n' "$_script" >&2
      fi
    done
  fi
  alert 'Bash yaffa-incl.sh yaffa_main 3'
printf 'Bash yaffa-incl.sh yaffa_main 3\n'

  for _script in "${_func_dir}"/*.sh; do
    [[ "$_script" == "$_self" || ! -f "$_script" ]] && continue
    source "$_script"
    ((++_functions_loaded))
  done
  alert 'Bash yaffa-incl.sh yaffa_main 4'
  printf 'Bash yaffa-incl.sh yaffa_main 4\n'
  # The user's own functions, straight from their user folder's config/func/bash/
  # (not generated), are sourced last, so a function they redefine wins over the
  # project's. No such folder loads nothing.
  for _script in "${_user_dir}/config/func/bash"/*.sh; do
    # Never this file itself: with the YAFFA repo as user folder, its
    # config/func/bash/ holds yaffa-incl.sh, and sourcing it would recurse forever.
    [[ "$_script" == "$_self" || ! -f "$_script" ]] && continue
    source "$_script"
    ((++_user_loaded))
  done
  alert 'Bash yaffa-incl.sh yaffa_main 5'

  _YaffaText -v _text loaded groups "$_groups_loaded" functions "$_functions_loaded" user "$_user_loaded"
  _YaffaInfo '%s\n' "$_text"
  alert 'Bash yaffa-incl.sh yaffa_main 6'
}

yaffa_main
unset _prop_file _prop_line _prop_key _prop_user_default
