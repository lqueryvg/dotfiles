# bw-load: add the GitHub SSH key to the agent (skips if already loaded)
bw-load() {
  local key="$HOME/.ssh/lqueryvg-github"
  [[ -f "$key" ]] || { echo "bw-load: $key not found — run bw-setup first" >&2; return 1; }
  ssh-add -l 2>/dev/null | grep -q "$key" || ssh-add "$key"
}

# bw-setup: one-time interactive setup — fetches SSH key from Bitwarden and writes it to disk
bw-setup() {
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

# Auto-load the SSH key in every new shell (silent; no-op until bw-setup has
# written the key). Run bw-load manually to see output.
bw-load >/dev/null 2>&1
