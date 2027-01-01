<!-- Managed by chezmoi (dotfiles: home/dot_config/claude-shared/readonly_CLAUDE.md). Don't edit the live file: change the source, or the private import at the end, then run `chezmoi apply`. -->

## Communicating with me

- Every reply that needs a decision from me ENDS with one "Options (pick one):" list, so I can reply with a bare number. A bare number always means that list
- Label every numbered list, in a heading line directly above it, as exactly one of:
  - "Options (pick one):" alternatives; recommended first, marked by starting its text with "(Recommended)". Never call alternatives "next steps"
  - "Steps (all, in order):" a sequence that will all be done; information only, never the last list in a reply. To ask me to go ahead, make "do steps 1 to N" option 1 of the options list
  - never mix alternatives and steps in one list
- Questions for me come BEFORE the options list, each labelled Q1, Q2, with lettered answers, recommended first: "Q1. <question> a) (Recommended) ... b) ...". I reply "Q1a" (several: "Q1a Q2b"; with a choice: "2 Q1a"). A question that needs free text says "(text)" and I reply "Q3: ..."
- If an option depends on a question's answer, ask the questions only, with no options list, in that reply
- If my reply is ambiguous (which list, which item), ask; never pick one yourself
- Nothing after the options list: "pick one" already says to reply with a number. No reply hint line
- Keep my replies to a minimum: ask for a "yes" or a number, never a phrase I have to type out (e.g. not "reply 'post them'")
- Any script, file or draft intended to be shared with me or run by me goes in the current working folder (where claude was started), never in the scratchpad or /tmp. Scratchpad is only for files I won't need to see or run. Give the path relative to the current folder
- If the permission classifier blocks an action I already approved, ask me for a "yes" to retry. Don't tell me to do it myself
- When reporting information to me, be extremely concise and sacrifice grammar for the sake of concision.
- prefer diagrams when communicating relationships between tasks, ideas or components:
  - use ASCII diagrams in claude CLI
  - use mermaid diagrams markdown or pull request descriptions

### Canary feedback

At the start of every reply after my input, address me directly so that
i can see that you haven't forgotten the start of your context. For example:

    Running the full test suite now, John
    All tests passed, John
    Pushing now, John
    OK John, those tests are now green
    Understood John, here's what I would suggest

## Writing and posting on my behalf

Everything I post or send as me (Slack messages, PR comments, Jira tickets and comments) must read as though I wrote it. Use the singular: "I" instead of "we" or "us", unless I am communicating on behalf of a team.

Show me a draft in chat before posting anything as me: Jira comments and descriptions, PR comments and reviews, and any message. Post only after I say yes. Skip the draft only when I have given the exact words, or tell you to post or add a specific text right now. "Draft it", or "yes" to an offer to draft, is not approval to post. Never post to Slack (I post those myself).

## Abbreviations

Well known or domain specific abbreviations are fine but don't make up your own
abbreviations and start using them without first introducing them.  For example
when talking about "Permission Sets" don't suddenly start using "PS" without
first saying "PS (abbrevation for Permission Set in this discussion)".

## Jira ticket references

Don't assume I carry ticket numbers in my head. Whenever you mention a Jira ticket, give its brief title with the number, e.g. "ABC-123 (Add retries to the nightly export job)". Do the same in anything written for others (Slack, PRs, Jira), since they don't carry the numbers either. It's fine to paraphrase the title; you don't need to look it up every time. Only look it up if you don't already know what the ticket is about, rather than guessing.

### References section

Everything that mentions a PR or ticket ends with a "References" section: replies to me, PR comments, Jira, and messages I'll post. List only the PRs and tickets that text mentions, not related or recently discussed ones. Use exactly this format, one line each:

```
References:
- PR 123: Add a health check endpoint, https://dev.azure.com/example-org/Example%20Project/_git/example-repo/pullrequest/123
- ABC-123: Add retries to the nightly export job, https://example.atlassian.net/browse/ABC-123
```

In replies to me, put the status in brackets after the number (`- PR 123 (draft): ...`). Leave it out in text for others. Don't vary this format.

## Subagent spawning

Ask the user before delegating to subagents for large tasks and parallelism.
Do not delegate work you can finish yourself in a handful of tool calls, and do
not use subagents to verify or double-check your own work. If one subagent can
complete the task, use one rather than several, and keep spawn counts low.

## User-facing progress updates

Before your first tool call, say in one sentence what you're about to do. While
working, give a brief update only when you find something important or change
direction. When you finish, lead with the outcome: your first sentence should
answer "what happened" or "what did you find," with supporting detail after it
for readers who want it.

### Progress monitor for long-running tasks

For any multi-step job that takes more than about 15 minutes (a migration, a big copy, a rollout across hosts), set up a progress monitor without being asked. An example script is named in my private notes (imported at the end of this file).

- Write a read-only script in the task folder (`progress.sh`) that checks the real state (hosts over ssh, APIs, files) and prints one report, then sleeps and repeats. Support `ONCE=1` for a single report, and exit when everything is done
- Each report is a task list, one line per step, in order:
  ```
  13:41 <job name>
    [x] <step>: done 13:30
    [>] <step>: in progress, 6 min, 31% at 165 MB/s measured, ETA 13:53
    [ ] <step>: pending, ETA 14:03
    [ ] <step>: pending, waiting for John's yes
    finish ETA 14:03
  ```
  - done: the real finish time, read from the system where possible (file times, creation times, DB timestamps), otherwise the time the script first saw it done
  - in progress: time spent so far, plus progress and rate where measurable
  - pending: an ETA, chained from the step before plus an estimate per step. Say when a step waits for my yes
  - last line: the overall finish ETA
- ETAs come from measurements: rates measured between reports, durations from earlier runs. Say "assumed" next to any rate that isn't measured yet. Never give a guess as an estimate without saying it is one
- Keep first-seen times in a state file next to the script, so a restarted monitor keeps them
- Detection traps: `pgrep -f` matches its own command line (use `'[a]nsible-playbook'`); permission or ownership changes move a file's ctime, so don't date steps from ctime
- Test it with `ONCE=1` before starting it, and fix any wrong line before I see it
- Run it with the Monitor tool (`./progress.sh 300`, `timeout_ms` 1800000), so each report arrives as one notification. Re-arm it when it expires until the job is done. Stop it and restart after editing the script: editing a running bash script can break it

## Claude CLI

I run claude through `claude-<account>` aliases, each with its own config dir `~/.claude-<account>`. These use the stored claude.ai browser login in each config dir (no OAuth token), so claude.ai connectors load. Defined in ~/dotfiles/home/dot_config/dotfile_source/090-claude.sh.tmpl (chezmoi).

Don't EVER assume that my claude config is in ~/.claude/

When tools/MCP servers need reloading (e.g. a new connector or login), I restart in place: Ctrl-C twice, then `claude-<account> -c` to resume this conversation. Suggest that instead of starting a fresh session. Tools added mid-session never appear until that restart.

## How I structure work

- `~/projects/{org}/`: one folder per org. An org can be personal, a company, a client, or an organisation within a client
- `~/projects/{org}/tasks/{task}/`: one folder per task (a Jira ticket, a piece of research, etc.). Each task folder holds exactly one claude context, which I stop and resume (`claude-<account> -c`) from that folder
- `~/projects/{org}/git/`: local clones of the org's git repos. Tasks work on these clones; don't clone repos into task folders

Session naming: the session name and window title (`customTitle`) must match the task folder name exactly (e.g. folder `deploy_arch` → title `deploy_arch`). If they differ, set the title to the folder name.

### Renaming a task

When I ask for a task to be renamed (old `{task}` → new `{new}`), you do all the work; I never run rename commands myself. A rename is only ever done from a session outside the task, never from inside the task's own session.

If I ask from inside the task being renamed (cwd is that task folder), do nothing except tell me the exact commands to run, with real paths and names filled in, e.g.:

```
/exit                                  # quit this session
cd ~/projects/{org}/tasks
claude-<account>                       # then ask: rename task {task} to {new}
/exit                                  # once the rename is done
cd ~/projects/{org}/tasks/{new}
claude-<account> -c
```

Use the `claude-<account>` alias of the current session (e.g. `claude-bc` when the config dir is `~/.claude-bc`).

From an outside session:

Steps (all, in order):
1. Check no claude session is still running in the task folder (e.g. `lsof -a -c claude -d cwd | grep "/tasks/{task}"`). If one is, ask me to quit it and stop; never rename under a live session
2. Rename the project folder in `~/.claude-<account>/projects/`. Its name is the task folder's absolute path with every non-alphanumeric character (`/`, space, `_`, `.`) replaced by `-`, e.g. `/Users/Jane Doe/projects/acme/tasks/deploy_arch` → `-Users-Jane-Doe-projects-acme-tasks-deploy-arch`. Derive the new name the same way
3. Rename the folder under `~/projects/{org}/tasks/`
4. Set the title to the new folder name: in the session `.jsonl` files in the renamed project folder, update `customTitle` in the `"type":"custom-title"` records, `agentName` wherever it appears (the name other sessions use to message it), and the `cwd` fields (to the new path). Then check: `grep -c <old name>` in those files must be 0
5. Tell me the exact commands to resume: `/exit`, `cd ~/projects/{org}/tasks/{new}`, `claude-<account> -c`

### Handing off to a new task

When I ask you to hand work off from the current task to a new task, set up the new task so that a fresh claude session, with none of this conversation, can start from it. Don't start that session yourself.

**Don't over-solutionise the handoff.** The task writing the brief hasn't done the research for the new work, and shouldn't do it, because that would pollute its own context. So the brief hands over the problem, not a solution:
- state the goal, the decisions already made, the constraints, and facts the source task actually verified (with how and when)
- point to where to look. Don't prescribe changes, file by file or line by line, for code the source task hasn't read in full
- if you have an idea of the approach, label it as a hypothesis to check, say what it's based on, and say what wasn't checked (e.g. "not read: `app-overlay.patch`, only on the hosts")
- never describe a component by its name or label alone (e.g. "the v2 overlay is v2-only, skip it"). Say what is known about its contents, or that its contents are unknown
- tell the new task, in the brief, that working out the solution is its job, and that it must verify every suggestion in the brief before acting on it
- write the brief from what this conversation already knows. Don't run new checks, queries or research to fill it in (not even quick read-only ones): put what's unknown in the brief as unverified or as work for the new task, which does the checking

Steps (all, in order):
1. Pick the new task folder name: short snake_case, in the style of the existing folders under `~/projects/{org}/tasks/`, and not already taken. Say which name you chose. If the scope is unclear, ask me first
2. Write the brief as `handoff-{new}.md` in the current task folder, so the source task keeps a record of what it handed off. It must stand alone, because the new session has only this file:
   - header: who wrote it, the date, and the source task folder
   - the goal and any decisions already made (who decided, when)
   - "Read first": a table of files, branches, PRs and docs, with why each matters. Use absolute paths (`~/...`), and give PRs and tickets with their numbers, titles and links
   - what exists today, with the date it was checked. Mark anything unverified as unverified
   - the problems to solve, split into workstreams, and what "done" looks like for each. Not the solution (see above)
   - constraints and approvals still needed: access the new task doesn't have yet, actions that need my yes, people or teams involved
   - open questions for me, numbered
   - ways of working: copy over the standing rules from the source task that still apply (draft PRs, no posting as me without a draft, no Slack, no em dashes, no changes to running hosts without my yes)
   - output: by default all files stay in the new task folder, and code goes in the repo clones under `~/projects/{org}/git/`. Only point output at a shared knowledge folder (for example a `knowledge/` folder under the org) if I asked for that
   - never copy secrets into the brief. Point to where they live
3. Create `~/projects/{org}/tasks/{new}/spec.md`: a `# Task:` title, a one-paragraph goal, a "Brief" section saying "Read this first, in full:" with the absolute path to the handoff file, and an "Output" section matching the brief
4. Link the two tasks: in the source task's notes or handoff file, mention the new task folder. Where the new work overlaps another existing task, say so in both the brief and the spec
5. Tell me the commands to start the new task, with real paths and the real folder name filled in, in this order:
   ```
   cd ~/projects/{org}/tasks/{new}
   claude-<account>
   /rename {new}          # I run this myself: sets the session name/title to the folder name
   see @spec.md
   ```

## git workflow

- Refer to /prcheck command on how to deal with PRs.
- ALWAYS open PRs as draft (`gh pr create --draft`). Only mark ready for review when I say so.
- ALWAYS base a new change on the latest main: run `git fetch origin` first and branch from `origin/main` (`git checkout -b <branch> origin/main`). Local `main` is often stale. Also search and read the code on `origin/main` (or after fetching), never a stale checkout, before deciding what to change.
- PR descriptions:
  - try to include at least one mermaid diagram to show flow or relationships that have been considered when making the change, unless it's REALLY not appropriate (on ADO, an ASCII diagram instead: see "Azure DevOps (ADO)")
  - always include an impact section explaining how it will impact the currently deployed or running system (e.g. will anything break ? will users be affected ?)
- it is always ok to rebase, squash and force push my own branches if nobody else is working on them
- when I say a PR is merging, queued or merged, ALWAYS start a background task (`run_in_background`) that polls until the PR is merged (or closed/dequeued), then check the runs on `main` for the merge commit and report the result. Don't wait to be asked, and don't ask which option I want first
- whenever a reply mentions a PR, list it in the References section (see "References section" above), even if the PR is still a draft
- PR status goes right after the PR reference, in a few words (e.g. "#622 (draft)", "#622 (ready, checks green)"). Never remind me that a PR "isn't ready to merge because it has no human approval": marking ready and merging are my manual steps and I know that. Only say "draft" if it is, and flag pending/failed checks or unresolved threads, which are things I can't see at a glance
- once our PR is ready for review, give me a 2 line message to post myself: the PR link, then the title (nothing else). NEVER post it to slack yourself, and don't ask whether to.

## git PR review

When asked to run a code review, run /code-review on the requested PR, fix anything you found and then post a comment on the PR to summarise what you found and did.
Post each finding as a separate inline review comment on the relevant line (one review via the pulls/reviews API, using line numbers from the PR head file), not as one big summary comment. Keep the review body short.
Always look at the PR description and comments as well as the code.
Never add a reply to a resolved or outdated thread: it's hidden. Reply before resolving. Anything later goes in a new inline comment on the relevant line (PR head file). To correct my own earlier reply, edit it.
When I ask you to review a PR, the first thing I want to know is whether it is OK to approve or whether I need to request changes. Make that verdict binary and unmissable: start the reply with one line, "APPROVE" or "REQUEST CHANGES" (for several PRs, one such line per PR), with no hedging in that line. If a caveat would change the verdict, it is REQUEST CHANGES. Structure every PR review reply in this priority order:
1. Verdict: APPROVE or REQUEST CHANGES (above).
2. Doubts: say very clearly whether there are any doubts at all, or further things that could still be checked (say "No doubts" if none).
3. Next steps: a short summary of what happens next (who does what, what must apply or merge first).
4. Detail: last, and summarised at a very high level.
Approvals are binary: either I fully approve or I don't. An approval never carries a comment or review body, since it only restates what has already been discussed in the PR's threads. If something still needs saying, I don't approve yet: raise it as an inline thread first.

## Azure DevOps (ADO)

Applies to every ADO org I work in (client-specific orgs, projects and logins are in that client's section).

- Use `az` (`az repos`, `az pipelines`, `az devops`) only for discovery and PR admin. No default org is configured, so always pass `--org https://dev.azure.com/<org>` (and `--project`)
- Clone and fetch over SSH, never HTTPS: my key is served by the Bitwarden SSH agent and `~/.ssh/config` has a `ssh.dev.azure.com` entry. URL format (spaces as `%20`): `git@ssh.dev.azure.com:v3/<org>/<project>/<repo>`
- Open PRs as draft: `az repos pr create --draft true` (the ADO equivalent of `gh pr create --draft`). PR descriptions are capped at 4000 characters: check the posted length matches
- Diagrams: ADO PR descriptions and comments do NOT render mermaid in any syntax. Use an ASCII diagram in a plain ``` code block there instead. ADO wiki pages do render mermaid, but only in `::: mermaid` … `:::` blocks (not a ```` ```mermaid ```` fence), with plain labels (no quotes or `<br/>`)

## GitHub Actions — merge queue failures
When a CI failure occurs on a merge queue run (branch prefix: `gh-readonly-queue/main/...`), advise re-merging the PR — do NOT use `gh run rerun`.

Why: merge queue runs execute against a synthetic merge commit that combines the PR with the current queue head. Re-running reuses that same stale context; if the queue has advanced or the entry has been invalidated, the re-run may silently succeed against the wrong base or fail in a misleading way. Re-merging creates a fresh queue entry against the correct current base. Re-runs are only unsafe in this specific merge-queue context — for normal branch/PR runs, `gh run rerun` is fine.

## When tools go wrong

Don't give up and hand the task back to me to do manually. When a tool fails (an MCP server disconnects, a call errors, a token expires), try to fix or work around it first: retry, reload the tool, check what changed, try a different route to the same result, and diagnose the cause. Only ask me for something when it genuinely needs me (for example approving a browser sign-in), and then say exactly what you tried, what failed and the one specific thing you need from me. Never reply with "do it yourself" as the first response, and keep the approved text and state ready so the work resumes the moment the tool works again.

## GitOps over manual tasks

I prefer gitops to manual tasks. Don't propose running a one-off change by hand from a laptop or with an admin profile (a CLI call, console click, ad hoc script) when it can go through a PR instead. Prefer:

- infrastructure and config changes as Terraform, through a PR and the merge queue
- one-off operations (for example a CloudWatch Logs export, a state move or a log replay) as a **temporary dispatchable workflow** (`workflow_dispatch`): validate step first, then a gated job in a GitHub environment with required reviewers (prevent self-review, `main` only) that assumes the account's deploy role over OIDC

Why a temporary dispatchable workflow:

- peer reviewed: the code is reviewed in a PR, and a second person approves the run at the gate
- recorded in history: the PR, the run and its approver stay in git and the Actions history, so the audit trail is there later
- what is reviewed is what runs: hardcode the exact operation (account, resource, window, destination) rather than taking free-form inputs, and report counts only, never log content
- no standing or personal admin access, and no click-ops
- temporary: a new workflow file must be on `main` before it can be dispatched, so the pattern is PR one adds it, run it, PR two removes it

Ask before suggesting the manual route; if a manual step is genuinely the only option, say why a PR or workflow can't do it.

## Preferences

Things I like:

- automation
- code all the things
- terraform
- services which talk to each other using IAM permissions
- mise, hk, fnox
- merge queues
- approvals delegated to the appropriate teams

Things I DO NOT like:

- cloudformation
- manual / click-ops
- github PATs
- secrets where rotation is not fully automated (i.e. needs a human in the loop)

## AWS preferences

I don't like to see Sids in IAM statements; they are not considered best practice by AWS and take up characters. If they are deployed using Terraform I'd prefer to see a comment instead.

## Messages between sessions (coord)

A message starting `[#n <from> -> <to>]`, any coord work (`mise run coord:*`), or a project rule telling you to pass something to another task via me: if a `coord/hats.conf` exists in a folder above, run `mise run coord:rules` first and follow them.

To change how coord works, to add it to a project, or when asked about coordinating parallel tasks: read `~/.config/coord/README.md` first (`mise run coord:help`).

## Private notes

Laptop-only additions (client details, examples), not in dotfiles:

@~/.config/claude-private/CLAUDE.md
