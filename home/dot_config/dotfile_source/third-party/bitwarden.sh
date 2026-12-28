# SSH keys come from one of two places:
#  1. The Bitwarden desktop app's SSH agent, when it is enabled and the app is running.
#     Keys live only in the vault; nothing is written to ~/.ssh.
#  2. Otherwise, key files in ~/.ssh written by bw-setup and added to the macOS agent by bw-load.

# bw-agent-sock: print the Bitwarden SSH agent socket if the agent is usable
bw-agent-sock() {
  local sock
  for sock in "$HOME/.bitwarden-ssh-agent.sock" \
              "$HOME/Library/Containers/com.bitwarden.desktop/Data/.bitwarden-ssh-agent.sock"; do
    [[ -S "$sock" ]] && pgrep -xq Bitwarden && { echo "$sock"; return 0; }
  done
  return 1
}

# bw-load: add the GitHub SSH key file to the agent (skips if already loaded)
bw-load() {
  if bw-agent-sock >/dev/null; then
    echo "bw-load: using the Bitwarden SSH agent, nothing to load"
    return 0
  fi
  local key="$HOME/.ssh/lqueryvg-github"
  [[ -f "$key" ]] || { echo "bw-load: $key not found — run bw-setup first" >&2; return 1; }
  ssh-add -l 2>/dev/null | grep -q "$key" || ssh-add "$key"
}

# bw-setup: one-time interactive setup — fetches SSH key from Bitwarden and writes it to disk
bw-setup() {
  if bw-agent-sock >/dev/null; then
    echo "bw-setup: using the Bitwarden SSH agent, no key file needed"
    return 0
  fi
  command_exists bw || { echo "bw-setup: bw not found — run: mise install" >&2; return 1; }

  local key="$HOME/.ssh/lqueryvg-github"
  if [[ -f "$key" ]]; then
    echo "bw-setup: $key already exists, skipping"
    return 0
  fi

  # Get a session with at most one master-password prompt:
  # reuse a valid BW_SESSION, else unlock if logged in, else log in (which also unlocks)
  local session="${BW_SESSION:-}" bw_status
  bw_status=$(BW_SESSION="$session" bw status 2>/dev/null | jq -r '.status')
  case "$bw_status" in
    unlocked) ;;
    locked) session=$(bw unlock --raw) || { echo "bw-setup: unlock failed" >&2; return 1; } ;;
    *)      session=$(bw login --raw)  || { echo "bw-setup: login failed" >&2; return 1; } ;;
  esac

  local private_key
  private_key=$(BW_SESSION="$session" bw get item "lqueryvg-github" | jq -r '.notes')
  if [[ -z "$private_key" || "$private_key" == "null" ]]; then
    echo "bw-setup: failed to retrieve key" >&2
    return 1
  fi

  mkdir -p "$HOME/.ssh"
  chmod 700 "$HOME/.ssh"
  printf '%s\n' "$private_key" > "$key"
  chmod 600 "$key"
  echo "bw-setup: key written to $key"
  ssh-add "$key"
}

# In every new shell: use the Bitwarden agent if available, else load the key file
# (silent; run bw-load manually to see output)
if _bw_sock=$(bw-agent-sock); then
  export SSH_AUTH_SOCK="$_bw_sock"
else
  bw-load >/dev/null 2>&1
fi
unset _bw_sock
