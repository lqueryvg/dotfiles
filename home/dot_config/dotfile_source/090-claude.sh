_claude_with_account() {
  local config_dir="$1" token_var="$2"
  shift 2
  local token="${(P)token_var}"
  if [[ -z "$token" ]]; then
    echo >&2 "claude: $token_var is not set — run bw-load first"
    return 1
  fi
  CLAUDE_CONFIG_DIR="$config_dir" CLAUDE_CODE_OAUTH_TOKEN="$token" command claude "$@"
}

alias claude-work='_claude_with_account "$HOME/.claude-work" CLAUDE_WORK_TOKEN'
alias claude-other='_claude_with_account "$HOME/.claude-other" CLAUDE_OTHER_TOKEN'

claude() { echo >&2 "Use claude-work or claude-other (or 'command claude' to bypass)."; return 1; }
