# bw-load: add SSH key to agent + export Claude tokens from disk (skips each if already done)
bw-load() {
  local key="$HOME/.ssh/lqueryvg-github"
  [[ -f "$key" ]] || { echo "bw-load: $key not found — run bw-setup first" >&2; return 1; }
  ssh-add -l 2>/dev/null | grep -q "$key" || ssh-add "$key"

  local work_file="$HOME/.claude-work-token" other_file="$HOME/.claude-other-token"
  [[ -f "$work_file" ]]  || { echo "bw-load: $work_file not found — run claude-setup first" >&2; return 1; }
  [[ -f "$other_file" ]] || { echo "bw-load: $other_file not found — run claude-setup first" >&2; return 1; }
  export CLAUDE_WORK_TOKEN=$(< "$work_file")
  export CLAUDE_OTHER_TOKEN=$(< "$other_file")
}

# bw-setup: one-time interactive setup — fetches SSH key from Bitwarden and writes it to disk
bw-setup() {
  command_exists bw || { echo "bw-setup: bw not found — run: mise install" >&2; return 1; }

  local key="$HOME/.ssh/lqueryvg-github"
  if [[ -f "$key" ]]; then
    echo "bw-setup: $key already exists, skipping"
    return 0
  fi

  local session
  session=$(bw unlock --biometrics) || { echo "bw-setup: unlock failed" >&2; return 1; }

  local private_key
  private_key=$(BW_SESSION="$session" bw get item "lqueryvg-github" | jq -r '.notes') \
    || { echo "bw-setup: failed to retrieve key" >&2; return 1; }

  mkdir -p "$HOME/.ssh"
  chmod 700 "$HOME/.ssh"
  printf '%s\n' "$private_key" > "$key"
  chmod 600 "$key"
  echo "bw-setup: key written to $key"
  ssh-add "$key"
}

# claude-setup: one-time fetch of Claude OAuth tokens from Bitwarden, written to disk
claude-setup() {
  command_exists bw || { echo "claude-setup: bw not found — run: mise install" >&2; return 1; }

  local work_file="$HOME/.claude-work-token" other_file="$HOME/.claude-other-token"
  if [[ -f "$work_file" && -f "$other_file" ]]; then
    echo "claude-setup: token files already exist, skipping"
    return 0
  fi

  local session
  session=$(bw unlock --raw) || { echo "claude-setup: unlock failed" >&2; return 1; }
  BW_SESSION="$session" bw get password "claude-work-token"  > "$work_file"  || { echo "claude-setup: failed to retrieve claude-work-token" >&2;  return 1; }
  BW_SESSION="$session" bw get password "claude-other-token" > "$other_file" || { echo "claude-setup: failed to retrieve claude-other-token" >&2; return 1; }
  chmod 600 "$work_file" "$other_file"
  echo "claude-setup: tokens written"
}
