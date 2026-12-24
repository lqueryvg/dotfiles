# dotfiles

## Quick start

On a fresh Mac, install the Xcode Command Line Tools first (chezmoi needs git):

```sh
xcode-select --install
```

Then bootstrap:

```sh
curl -fsLS get.chezmoi.io | sh -s -- -b ~/.local/bin init --apply --source ~/dotfiles github.com/lqueryvg/dotfiles
```

This installs Homebrew packages, mise tools, the MesloLGS NF font, vim plugins and macOS defaults. Open a new terminal afterwards so the shell config is loaded.

---

## Post-bootstrap manual steps

These steps require interactive authentication and cannot be automated.

### Bitwarden (SSH key)

Run once after first bootstrap on a new machine:

1. Open the Bitwarden desktop app (installed by the Brewfile), log in, and enable
   Touch ID unlock plus the integration setting that lets the CLI unlock through the
   app (needed for `bw unlock --biometrics`). Copy the settings from your existing machine.
2. In a terminal:

```sh
# Log in the CLI (requires email OTP on new devices)
bw login lqueryvg@gmail.com

# Fetch SSH key from Bitwarden vault and install to ~/.ssh/lqueryvg-github
bw-setup
```

`bw-setup` will:
- Unlock the vault with Touch ID via the desktop app
- Write the private key to `~/.ssh/lqueryvg-github` (mode 600)
- Add it to the SSH agent

After that, every new shell runs `bw-load` silently to re-add the key to the agent (e.g. after a restart). Run `bw-load` by hand to see any errors.

3. Switch the dotfiles remote to SSH so you can push (the bootstrap clones over HTTPS):

```sh
git -C ~/dotfiles remote set-url origin git@github.com:lqueryvg/dotfiles.git
```

### Claude Code

During bootstrap, chezmoi asks for your Claude account names (space-separated). They are
stored only in the local `~/.config/chezmoi/chezmoi.toml`, never in this repo. For each
name `X` you get a `claude-X` alias using config dir `~/.claude-X`. The first account also
gets the shared config from `claude/` (CLAUDE.md, settings.json, commands) whenever it changes.
Bare `claude` is intentionally disabled when any accounts are set.

Run each `claude-X` once and log in with `/login`.

To change the accounts later, edit `claudeAccounts` in `~/.config/chezmoi/chezmoi.toml`
and run `chezmoi apply`. To bring local edits to the shared config back into the repo,
copy them into `claude/` and commit.

### 1Password (API tokens)

```sh
# Load API tokens into the current shell session
op-load
```

Fetches API tokens from the 1Password Employee vault and exports them as env vars. Env vars are scoped to the current shell process — run `op-load` in each terminal that needs them. Re-runs are skipped automatically once loaded; call again if any token failed (e.g. session expired).

---

## Heavyweight apps

Some large applications are noted in the Brewfile but commented out — they are not installed automatically on bootstrap. Install manually when needed:

| App | Cask | Notes |
|-----|------|-------|
| IntelliJ IDEA Ultimate | `intellij-idea` | JetBrains Java/Kotlin IDE |

```sh
brew install --cask intellij-idea
```

---

## Philosophy

- **mise first**: all tools managed by mise where possible
- **Homebrew as last resort**: only when mise has no viable path
- **chezmoi for dotfiles**: templates for machine-specific values; private files use `private_` prefix

---

## Runbook

### Test that dotfiles are working

```sh
mise run test
# or directly:
zsh -i ~/.local/share/chezmoi/scripts/test-shell.sh
```

Checks deployed files, aliases, functions, env vars, and PATH.

### Pull latest dotfiles on an existing machine

```sh
chezmoi update
```

Pulls from GitHub and applies changes. Equivalent to `git pull` + `chezmoi apply`.

### Adopt a new dotfile

```sh
mise run adopt ~/.some-config-file
```

### Add a bin script

Drop it in `bin/` at the repo root. It is immediately on PATH via `~/dotfiles/bin/`. Commit and push to make it available on other machines after `chezmoi update`.

### Add a new shell tool to dotfile_source

Create `home/dot_config/dotfile_source/third-party/<tool>.sh`, then adopt it:

```sh
mise run adopt ~/.config/dotfile_source/third-party/<tool>.sh
```
