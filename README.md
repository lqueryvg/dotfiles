# dotfiles

## Quick start

On a fresh Mac, install the Xcode Command Line Tools first (chezmoi needs git):

```sh
xcode-select --install
```

Wait for the install dialog to finish (it can open behind the Terminal window). `git --version` should then print a version.

Then bootstrap. No SSH key is needed yet: the repo is public and is cloned over HTTPS. The key is installed later by `bw-setup`.

```sh
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin init --apply --source ~/dotfiles github.com/lqueryvg/dotfiles
```

Use this exact form: piping the installer into `sh` (`curl ... | sh`) cuts the scripts off
from the keyboard, and the Homebrew install then fails with "insufficient permissions".

If the bootstrap stops part-way, don't run it again. Fix the cause, then resume (the first
command writes all files, the second runs the install scripts; finished steps are skipped):

```sh
~/.local/bin/chezmoi apply --exclude=scripts
~/.local/bin/chezmoi apply
```

If the Homebrew step fails with "insufficient permissions for /opt/homebrew", install Homebrew
by hand (it asks for your Mac password; ignore its "Next steps", the dotfiles set up PATH),
then resume:

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
~/.local/bin/chezmoi apply --exclude=scripts
~/.local/bin/chezmoi apply
```

What to expect:

1. A prompt for your **Claude account names** (see [Claude Code](#claude-code) below).
2. The Homebrew installer asks for your **Mac password** and to **press Return**.
3. A long, sometimes silent, stretch (15 to 30 minutes) while Homebrew packages and mise tools install.
4. Possible macOS permission pop-ups (e.g. Terminal controlling Finder): click Allow.

This installs Homebrew itself, Homebrew packages, mise and its tools, the MesloLGS NF font, vim plugins and macOS defaults. If it stops with an error, see the resume commands above.

Then open a new terminal (e.g. kitty) so the shell config is loaded, and check everything:

```sh
cd ~/dotfiles && mise run test
```

Apps not in the Brewfile (e.g. Firefox, Chrome, Slack, VS Code) are not installed: install them by hand.

---

## Post-bootstrap manual steps

These steps require interactive authentication and cannot be automated.

### Bitwarden (SSH keys)

SSH keys (GitHub, Azure DevOps) come from Bitwarden in one of two ways. The shell picks
automatically: the agent if it is enabled and the app is running, otherwise key files.

#### Option A: Bitwarden SSH agent (keys never touch disk)

1. Open the Bitwarden desktop app, log in, and in **Settings** turn on **Enable SSH agent**.
   Optionally set **Ask for authorization when using SSH agent** to "Remember until vault is locked".
2. Make sure your keys are **SSH key** items in the vault (**New → SSH key**: generate one,
   or **Import key from clipboard**). To import an existing key file:
   `pbcopy < ~/.ssh/lqueryvg-github`, then import, then clear the clipboard.
3. Open a new terminal and check: `ssh-add -l` lists the vault keys, and
   `ssh -T git@github.com` says hello.

The app must be running and unlocked when you use git over SSH.

#### Option B: key file in ~/.ssh


1. Optional: open the Bitwarden desktop app (installed by the Brewfile), log in, and turn on
   **Settings → Security → Unlock with Touch ID** for the app itself. The `bw` CLI does not use it.
2. In a terminal:

```sh
# Log in if needed, fetch the SSH key from the vault and install it to ~/.ssh/lqueryvg-github
bw-setup
```

`bw-setup` will:
- Log in to Bitwarden if needed (email, master password, and an email code on a new
  device), or just unlock if already logged in: one master-password prompt either way
- Write the private key to `~/.ssh/lqueryvg-github` (mode 600)
- Add it to the SSH agent

After that, every new shell runs `bw-load` silently to re-add the key to the agent (e.g. after a restart). Run `bw-load` by hand to see any errors.

3. Switch the dotfiles remote to SSH so you can push (the bootstrap clones over HTTPS):

```sh
git -C ~/dotfiles remote set-url origin git@github.com:lqueryvg/dotfiles.git
```

### GitHub CLI

```sh
gh auth login
```

Needed by `gh` and by the `git open` alias (opens the current repo and branch on GitHub).

### Claude Code

During bootstrap, chezmoi asks for your Claude account names (space-separated). They are
stored only in the local `~/.config/chezmoi/chezmoi.toml`, never in this repo. For each
name `X` you get a `claude-X` alias using config dir `~/.claude-X`. The first account also
gets the shared config from `~/.config/claude-shared/` (source: `home/dot_config/claude-shared/`), linked in on
every `chezmoi apply` by `run_after_60-claude-config.sh.tmpl`:

- `CLAUDE.md` and `commands/*.md` are symlinks to the read-only shared files. Change them in the source and run
  `chezmoi apply`; never edit the live files. Laptop-only notes (client details) go in
  `~/.config/claude-private/CLAUDE.md`, which the shared `CLAUDE.md` imports and which is not in this repo.
- `settings.json`: the shared keys, including the hooks, are merged over the live file; Claude Code's own
  changes to other keys are kept.
- A SessionStart hook (`hooks/drift-check`) tells the session when live config differs from dotfiles.
- The coord hooks (`~/.config/coord/hook`) let parallel sessions message each other; see `~/.config/coord/`.
Bare `claude` is intentionally disabled when any accounts are set.

#### What to enter at the prompt

Enter the names separated by spaces, **main account first**: only the first one gets the
shared config. Leave it blank if you don't use Claude Code on this machine.

To copy them from a laptop that already has this environment, run there:

```sh
chezmoi execute-template '{{ .claudeAccounts }}'
```

If that prints nothing (a machine set up before account names moved out of the repo), list
the account config dirs instead. Each `~/.claude-X` dir is an account named `X`:

```sh
for d in ~/.claude-*/; do basename "$d"; done | sed 's/^\.claude-//'
```

Otherwise, pick short names for your accounts yourself (e.g. `work personal`). The name only
sets the alias (`claude-work`) and config dir (`~/.claude-work`), so any name works.

The prompt is asked only once. To change the answer later, see below.

Run each `claude-X` once and log in with `/login`.

To change the accounts later, edit `claudeAccounts` in `~/.config/chezmoi/chezmoi.toml`
and run `chezmoi apply`. To keep a live edit made by mistake, `chezmoi re-add` it, then commit.

### 1Password (API tokens)

First open the 1Password app, sign in, and enable **Settings → Developer → Integrate with 1Password CLI**. Then:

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
