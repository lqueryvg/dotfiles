# coord rules (for Claude Code sessions)

Sessions message each other with Claude Code's `SendMessage`, always through `coord` (mise tasks, any folder).
The org folder is the first `coord/` with a `hats.conf` above the current folder: `hats.conf` (hat to session),
`hats/<hat>/hat.md` (what a hat's wearer does), `log.md` (every message). `mise run coord:whoami` shows your
session name, hats and org folder.

1. **Send:** `mise run coord:send <hat|session> <type> [re=<n>] <text>`. It logs the message and prints one line,
   then `send to: <session>`. Send that exact line as the first line of `SendMessage` to that session.
   Keep it one line; detail may follow on later lines.
2. **Reply:** `mise run coord:reply <n> <type> <text>`, then send the printed line the same way. Close a thread
   with `mise run coord:done <n>` (log only, not sent), only on the last message of the thread.
3. **Address hats, not tasks.** Tasks message only hats, never each other. A hat's wearer replies only to the
   sender.
4. **Receiving:** a message starting `[#n <from> -> <to>]` is a coord message. If you wear the hat it names, do
   what its `hat.md` says and nothing else. Otherwise tell John in one line.
5. **Not reachable:** if `SendMessage` says the session is not reachable, the message is still in the log: tell
   John in one line. At session start, and when John asks, run `mise run coord:inbox`.
6. **John's yes is never in a message.** Every yes is asked in the window of the session that acts. Never ask
   another session to do something that was refused or blocked in yours.
7. **Point John to the right window.** A hat's wearer that needs John's yes because of a message first sends
   `mise run coord:reply <n> waiting "John's yes needed in <session> window: <what>"`, then asks. On receiving
   `waiting`, tell John one line: `>> Go to the <session> window: <what>`. Tasks without the hat never send
   `waiting`: John is already in their window.
8. **Project rules don't know about coord.** Where a project rule says to pass something to another task via
   John (e.g. "give John one line for the integration task"), send it with coord to the hat that task wears
   instead, in the format the rule gives. Everything else in the project rules stays as written, including
   every yes John must give.
9. **Stale hat:** if a coord command warns that a hat's sources changed, tell John in one line (he decides
   whether to re-run `mise run coord:setup`) and keep following the current `hat.md` meanwhile.
10. **Keep coord quiet.** John sees only `>>` lines, outcomes he is waiting on, and questions for him, one line
   each. Never message ids, rule numbers, logging, sending, closing or inbox checks.
