#! bash oh-my-bash.module
# edsonarios (Conda env before ⚡, always "(NAME)" with no quotes)

GIT_PS1_SHOWDIRTYSTATE=enabled

# Show 'base' conda env? 1=yes, 0=no
: "${OMB_THEME_EDSONARIOS_SHOW_BASE:=1}"

# Status markers
OMB_THEME_EDSONARIOS_STATUS_BAD="${_omb_prompt_bold_brown}❯_${_omb_prompt_normal} "
OMB_THEME_EDSONARIOS_STATUS_OK="${_omb_prompt_bold_green}❯_${_omb_prompt_normal} "

# --- Helper: render env strictly as (NAME), no external format vars used ---
_omb_theme_render_env() {
  local name=$1
  [[ -z $name ]] && return 0
  printf '(%s)' "$name"
}

_omb_theme_PROMPT_COMMAND() {
  local last=$?

  # Status symbol color
  local ret_status
  if (( last == 0 )); then
    ret_status=${OMB_THEME_EDSONARIOS_STATUS_OK-}
  else
    ret_status=${OMB_THEME_EDSONARIOS_STATUS_BAD-}
  fi

  # Directory segment: "~/" at HOME, else full path with trailing "/"
  local directory
  if [[ $PWD == "$HOME" ]]; then
    directory='\W/'
  else
    directory="$PWD/"
  fi

  # Detect environment (Conda first, then venv)
  local env_name="" env_is_conda=0
  if [[ -n ${CONDA_DEFAULT_ENV-} && ${CONDA_SHLVL:-0} -ge 1 ]]; then
    env_name=${CONDA_DEFAULT_ENV}
    env_is_conda=1
    (( ! OMB_THEME_EDSONARIOS_SHOW_BASE )) && [[ $env_name == base ]] && env_name=""
  fi
  if [[ -z $env_name && -n ${VIRTUAL_ENV-} ]]; then
    env_name="${VIRTUAL_ENV##*/}"
    env_is_conda=0
  fi

  # Env segment (exactly "(NAME)" if present, no quotes)
  local env_prefix=""
  if [[ -n $env_name ]]; then
    env_prefix="$_omb_prompt_bold_purple$(_omb_theme_render_env "$env_name")$_omb_prompt_normal"
  fi

  # Build PS1: env → ⚡ time → path → git → status line
  PS1=$'\n'"${env_prefix:+$env_prefix }⚡ \t $_omb_prompt_bold_teal${directory}$_omb_prompt_bold_green$(__git_ps1 ' (%s)') "$'\n'"${ret_status}"

  return $last
}

# Register the prompt command
if type -t _omb_util_add_prompt_command >/dev/null 2>&1; then
  _omb_util_add_prompt_command _omb_theme_PROMPT_COMMAND
else
  if [[ -n ${PROMPT_COMMAND-} ]]; then
    PROMPT_COMMAND="_omb_theme_PROMPT_COMMAND; $PROMPT_COMMAND"
  else
    PROMPT_COMMAND=_omb_theme_PROMPT_COMMAND
  fi
fi
