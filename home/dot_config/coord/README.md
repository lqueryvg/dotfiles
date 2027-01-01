# coord: parallel Claude Code sessions that hand off work to each other

Read this before changing coord, or before adding it to a project. Print it with `mise run coord:help`.

## What it is

One Claude Code session per task folder (`~/projects/<org>/tasks/<task>/`). A **coordinator** session wears one or
more **hats**: roles only one session may play for the others (e.g. `infra`, the only session that applies to
hosts). Tasks hand work to a hat; its wearer replies. Claude Code's own cross-session messaging (`SendMessage`)
carries the messages; `coord` numbers, formats and logs them; hooks give every session the rules and wake the
sessions that need to act. John's yes is always asked in the window of the session that acts, never carried in
a message.

```
 task ──mise run coord:send <hat> <type> "..."──> SendMessage ──> coordinator (wears <hat>)
  ^                                                                 │ hats/<hat>/hat.md: what to do,
  │                                                                 │ "waiting" + John's yes in ITS window
  └──────────────── mise run coord:reply <n> <type> "..." ──────────┘
 every message: id + envelope + one row in <org>/coord/log.md
 session start/resume: hook adds rules, adapters, worn hats, missed messages; wakes the session if needed
```

Envelope (first line of every message, also the receiver's one-line preview):
`[#7 task_a -> infra@coordinator] ready: <text>` and `[#8 infra@coordinator -> task_a re #7] fails: <text>`.

**Project rules never mention coord.** `coord:setup` reads a project's own rules and infers its hats and
**adapters** (project rules like "give John one line for the integration task" -> `coord:send infra ready`).
John approves each hat before it is written.

## Where things live

| What | Where | In git |
|---|---|---|
| `coord` script, `hook`, `RULES.md` (rules for every session), `SETUP.md` (infer hats), this README | dotfiles `home/dot_config/coord/` -> `~/.config/coord/` | yes (public repo: nothing org-specific) |
| mise tasks `coord:*` | dotfiles `home/dot_config/mise/config.toml` | yes |
| hook registration | dotfiles `home/dot_config/claude-shared/settings.json`, merged into the first account's `settings.json` by `run_after_60-claude-config.sh.tmpl` | yes |
| drift warning | dotfiles `home/dot_config/claude-shared/hooks/executable_drift-check` | yes |
| an org's hats and log | `~/projects/<org>/coord/`: `hats.conf` (hat -> session), `hats/<hat>/{hat.md,types,adapters.md,sources}`, `log.md` | no (laptop only) |
| hook call log | `~/.local/state/coord/hook.log` (one line per hook call, plus "wake sent") | no |

## Hooks

| Event | Script | Does |
|---|---|---|
| SessionStart (startup, resume, clear, compact) | `drift-check` | warns when live config differs from dotfiles |
| SessionStart | `coord/hook` | in a folder under an org with `coord/hats.conf`: prints rules, all adapters, the wearer's `hat.md`, waiting messages, stale-hat warnings (Claude Code caps this at 10,000 characters; the hook keeps under it). **Wakes** the session on `resume` always, and on `startup`/`clear` when messages are waiting |
| UserPromptSubmit | `coord/hook` | when the prompt contains a coord envelope: points the session to its hat procedure |

SessionStart output only reaches the model with its next request, and a resumed session does nothing until a
turn starts: hence the wake. The wake posts to the session's own messaging socket:
```
{"type":"auth","token":"$CLAUDE_CODE_MESSAGING_TOKEN"}
{"type":"user","message":{"role":"user","content":"..."}}
```
to `$CLAUDE_CODE_MESSAGING_SOCKET` (both exported to hooks). Only the auth line is documented; the message line
is from Claude Code's own help text. If an update changes it, `hook.log` shows "wake sent" but no turn starts.

## Add coord to a project

1. In a session in the org, ask: "set up coord hats". It runs `mise run coord:setup` and follows `SETUP.md`:
   reads the org's CLAUDE.md and the files it points to, proposes hats (wearer, types, `hat.md`, adapters) with
   cited sources. Nothing is written before John's yes.
2. On yes it writes `<org>/coord/` and runs `mise run coord:stamp <hat> <sources>`.
3. Restart the sessions involved (`claude-<account> -c`). The hooks do the rest.

When the project's rules change, the hook and `coord:check` warn that the hat may be stale: run setup again.

## Change coord itself

1. Edit the **dotfiles source** (`~/dotfiles/home/dot_config/coord/...`, `.../claude-shared/...`), never the live
   files: live CLAUDE.md is a read-only link, and drift-check flags any live edit.
2. `chezmoi apply` (or `chezmoi apply <paths>`).
3. Test before real sessions see it:
   - scripts: run them with a scratch org (`<dir>/coord/hats.conf`) and `COORD_SELF=<session>`
   - the hook: `echo '{"hook_event_name":"SessionStart","source":"resume"}' | CLAUDE_PROJECT_DIR=<task dir> ~/.config/coord/hook`
   - the wake: run the hook as above from inside a session, with its own `CLAUDE_CODE_MESSAGING_*`: the wake
     message arrives in that same session a few seconds later
   - end to end: two throwaway sessions in a trial org (e.g. a `trial/` folder with its own `coord/`, a fake
     "host" file and a scratch git repo), so no real host or repo is touched
4. Running sessions pick up new hooks without a restart; new CLAUDE.md text and hook context need `claude-<account> -c`.
5. Commit and push the dotfiles (public: check for client details first).

## Gotchas learned the hard way

- A session's messaging name is `agentName` in its `.jsonl` records, not the window title. Renaming a task must
  change both (see the rename procedure in CLAUDE.md), or messages to the new name fail.
- mise global tasks run from `~`; `coord` uses `MISE_ORIGINAL_CWD` to find the caller's folder.
- `coord` finds "me" from the Claude process's start folder (`CLAUDE_PID`), because a session's shell often
  moves into a git worktree. Override with `COORD_SELF`.
- Sending to a closed session fails at once; Claude Code has no offline queue. The log is the queue: the
  receiver gets it in its context, and is woken, when it next starts.
- A session in a different permission mode holds incoming messages for John's approval.
- In zsh, `$VAR` holding a command with spaces is not word-split: use a function.
- Only a hat's wearer sends `waiting`; feature tasks never do (John is already in their window).
- "Keep coord quiet": John sees only `>>` lines, outcomes he waits for, and questions.

## Troubleshooting

| Symptom | Check |
|---|---|
| a session ignores coord | `~/.local/state/coord/hook.log`: did SessionStart run for its folder? Is `coord/hats.conf` above it? |
| resumed session doesn't act | hook.log has "wake sent"? If yes but no turn: the socket format changed |
| "no agent named X is reachable" | `ListAgents`: is it running, under that name (`agentName`)? Message stays in the log |
| hat out of date | `mise run coord:check` |
| config drift warning | `chezmoi diff`, then `chezmoi apply` (discard live edit) or `chezmoi re-add` (keep it) |
