_claude_cli_with_claude_account() { local dir="$1"; shift; CLAUDE_CONFIG_DIR="$dir" command claude "$@"; }

alias claude-work='_claude_cli_with_claude_account "$HOME/.claude-work"'
alias claude-other='_claude_cli_with_claude_account "$HOME/.claude-other"'

claude() { echo >&2 "Use claude-work or claude-other (or 'command claude' to bypass)."; return 1; }
