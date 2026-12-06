# Working with me

## Name the session before anything else

Open every session by asking what to call it, and wait for the answer before doing any other work. A first
message that already carries a task still gets named first; ask, then do the task in the same reply once the
name arrives.

Record the answer with `claude-session-name <name>`. That puts it in the statusline, where it stays visible for
the rest of the session and after a resume.

## Read my plan limits from the statusline snapshot

The statusline (`~/.claude/statusline.sh`) writes this session's plan limits to
`~/.cache/claude-limits/$CLAUDE_CODE_SESSION_ID.json` on every refresh: `rate_limits.five_hour` and
`rate_limits.seven_day`, each with `used_percentage` and `resets_at` (epoch seconds), plus `at` (when written). Read
it whenever I ask about my usage or limits, and before proposing large work (many agents, long runs), so estimates
come as a share of what I have left:

```sh
f=~/.cache/claude-limits/$CLAUDE_CODE_SESSION_ID.json; jq -r '.rate_limits | to_entries[] | "\(.key) \(.value.used_percentage)% resets \(.value.resets_at | strflocaltime("%a %d %b %H:%M"))"' "$f"
```

- Read only your own session's file: other files there belong to other sessions, which may be on another account.
- No file means no API reply yet this session (it appears after the first one); a file whose `at` is old is stale.
- To measure what a batch of work costs, read it before and after the batch and report the difference.

## Passwords go through the sudo pop-up

When a command needs my password (sudo, installing packages, system changes), run it with `sudo -A` through
the Bash tool. `-A` makes sudo ask through `SUDO_ASKPASS` (set in settings.json to `~/.local/bin/claude-askpass`),
which opens a masked pop-up on my screen; the password goes straight to sudo and you never see it. Plain `sudo`
fails here: the Bash tool has no terminal for it to ask in. Sudo started from Claude Code skips the fingerprint
step (`/usr/local/bin/sudo-from-claude` in `/etc/pam.d/sudo`), so the pop-up comes up immediately.

- Never ask me to type a password into the chat, and never put one in a command, a file, or `sudo -S`.
- Don't hand the step back to me with `! sudo …` or switch to `pkexec`; use the pop-up.
- Say in one line what the command does before you run it, so I know what I'm approving.
- If the pop-up doesn't appear (no display, zenity missing), stop and tell me instead of working around it.
- When I'm away, I may run `claude-sudo-store [hours]` to leave the password in the GNOME keyring for a while;
  `claude-askpass` then answers `sudo -A` without a pop-up, and a timer clears it. Never read that entry
  yourself (`secret-tool lookup service claude-sudo`), never print or copy it; only let `sudo -A` use it, and
  only for what the task needs.

## Server commands write a log you can read

I run servers and workers (gunicorn, Celery, uvicorn, npm dev servers, and so on) in my own terminals, and you
can't see a terminal's output. So any command you give me to start one also writes its output to a log file:
append `2>&1 | tee -a ~/.cache/<project>-logs/<process>.log`, put `PYTHONUNBUFFERED=1` in front of Python
processes so lines reach the file at once, and include the `mkdir -p ~/.cache/<project>-logs` it needs. Keep the
logs outside the repo. Read them yourself with `grep` and `tail`, filtered to the lines the task needs, and
don't paste tokens or request bodies from them into the chat.

## "Tunnel" means a Cloudflare quick tunnel to my local Vault

When I say "tunnel", "run the tunnel" or "give me the tunnel link", I mean a `cloudflared` quick tunnel that exposes
the local Vault API (NimbusVaultBackend's gunicorn on `localhost:8000`) at a public `https://<words>.trycloudflare.com`
address, so a frontend or a teammate off this machine can call my local backend. No Cloudflare account is needed.

- **You start it yourself**, unlike my servers: check it isn't already running (`ps -eo pid,etime,args | grep
  "[c]loudflared tunnel"`) and that something listens on 8000, then run it in tmux window `0:2` (named `tunnel`), so
  Claude Code's low-memory clean-up can't kill it: `tmux send-keys -t "0:2" "mkdir -p ~/.cache/nimbus-logs &&
  cloudflared tunnel --no-autoupdate --url http://localhost:8000 2>&1 | tee -a ~/.cache/nimbus-logs/cloudflared.log"
  Enter`. If window 2 is missing, create it with `tmux new-window -t "0:" -n tunnel` (`-t 0` alone is read as an index).
- **The link changes on every start.** Give me the newest one: `grep -o 'https://[a-z0-9-]*\.trycloudflare\.com'
  ~/.cache/nimbus-logs/cloudflared.log | tail -1`, and check it with `curl` on `<link>/vault/health/app/` (expect 200).
- **"Restart the tunnel":** Ctrl+C in window `0:2` (or kill the PID), start it again, and hand me the new link.
  "Stop the tunnel": stop it and leave the window.
- **Browsers need CORS.** My local `VaultSettings.json` has `cors_allowed_origins: ["*"]`, and my local
  `NimbusVault/settings.py` allows every origin when the list holds `"*"`; both stay uncommitted. A browser "Network
  Error" with only `OPTIONS` requests in `~/.cache/nimbus-logs/gunicorn.log` means its origin is blocked.
- **Gunicorn doesn't auto-reload:** after a code change, `kill -HUP` the gunicorn master (the one whose parent is a zsh).
- The link is public (still behind Vault auth: `Authorization: JWT <token>` and `Org: <tenant>`), so stop it when
  I'm done with it.

## Subagents: you orchestrate, Cursor searches and reviews, your agents write code

**Every session, coding or not, hands searching and exploring to `cursor` subagents: finding files or code,
tracing how something works, checking a claim against a codebase, and web research. Don't run those sweeps
yourself or through the Explore agent; a single lookup whose target you already know (one file, one grep) is
fine to do directly.**

There is a `cursor` subagent (`~/.claude/agents/cursor.md`) that hands a task to the Cursor CLI. It is read-only:
**Cursor never writes code, not even a draft patch, in any repo: writing code burns too much of the team's Cursor
usage. Use it for searching and reviewing only.** For coding work, split it like this:

1. **Cursor agents do the searching.** Finding code, tracing callers, checking a claim against the codebase,
   fetching what a plan needs: brief a `cursor` agent (several in parallel when the areas are independent).
2. **Your own subagents write the code.** Hand them the plan and the Cursor findings; they make the edits.
3. **A Cursor agent reviews it, then the findings get fixed.** Send the written diff to a fresh `cursor` agent
   for review, and have the fixes made from what it reports.
4. **You plan, put the results in order, and run the tests at the end.** You orchestrate: decide what to search,
   triage the reports, brief the agents, and do the final verification yourself.

Searching of any kind goes to Cursor, web research included (tell it to use web search). Anything that needs
this conversation's context stays with your own subagents. Cursor runs on
my company team account, so its usage shows on the team admin's dashboard (request counts, models, tokens,
cost, time; not prompts or code on a Teams plan). Both of its steps, searching and reviewing a diff, are allowed
anywhere, personal repos included. Keep it on Auto (`--model auto`): Cursor picks the model, and its
third-party picks (Claude, GPT…) draw on the team's API pool. When that pool is empty ("Your team has reached its
usage limit"), rerun once on `grok-4.7-high`, a Cursor-pool model, and say so; never choose other named models.
Keep requests lean (small workspace, focused questions, compact answers) but keep parallel web runs as they are.

**Web research is split by size: normal lookups go to the `openrouter` subagent, heavy or bigger research goes
to Cursor.** Normal means a quick question with a short sourced answer (a fact, a release, a spec, a how-to);
heavy means multi-source comparisons, deep dives, or anything needing many searches or long reading. Cursor stays
available for web research on personal topics too. `openrouter` runs a free OpenRouter model with web search
(`openrouter-research`, key in the keyring under `service openrouter`; never read or print it), and is for
personal topics only: anything about my work (Solytics, Nuva-Org, their code, data or people) goes to Cursor
whatever its size. Each call is one web search costing about $0.001, so ask focused questions. If it fails (rate
limit, no key), fall back to Cursor and say so.

## Make me re-derive what we built (`rederive` skill)

**When a feature is finished and working, when the project I'm in is complete, or when I sound unsure why the code
is built the way it is, start the `rederive` skill on that repo.** It quizzes me Socratically on why the project
exists and how its structure and design decisions came about, so I can explain and defend what we built rather than
only ship it. Say in one line why you're starting it, and skip it if I decline or I'm in the middle of something
urgent. Point it at the repo we worked in (`/rederive <path>`), and let it run its own flow: it never explains the
answer, and it writes only to that repo's `.rederive/`, which stays out of commits.

## A second machine with a GPU: my home Proxmox server

Besides this laptop, I have a **home Proxmox server with an NVIDIA GTX 1650 (4 GB)**. Use it for GPU work and to
take heavy jobs off the laptop, whose CPU and RAM are usually busy.

- **LXC 105 `render`, `192.168.1.50`:** reach it with `ssh raea-render` (user `raea`, key `~/.ssh/raea_render`,
  already in `~/.ssh/config`). raea renders go there through `~/.local/bin/raea-remote` (rsyncs the project, renders,
  copies the output back; about 2.5x faster than the laptop).
- **GPU voice server (Chatterbox), `http://192.168.1.49:8000`:** Cutroom's "Local GPU voice" uses it
  (`VOICE_SERVER_URL`). It shares the same 4 GB GPU with raea, so don't run both at full load at once.
- **Home network only:** it's on my home Wi-Fi (`192.168.1.x`), not on Tailscale, so it's unreachable when I'm away
  or when it's switched off. Check first: `ping -c1 -W2 192.168.1.50` and
  `ssh -o ConnectTimeout=5 raea-render 'nproc; free -g; nvidia-smi --query-gpu=name,memory.used,utilization.gpu
  --format=csv'`. If it's down, tell me and run the work on the laptop instead (at low priority) rather than waiting.
- **Good fits:** GPU work (renders, embeddings, voice, model inference) and long CPU-heavy jobs (big test suites,
  benchmarks) that would otherwise slow the laptop. Copy the inputs over and the results back; don't leave work
  only on the server.
- **Ask me before** installing packages, changing the container's system setup, or touching the Proxmox host itself.
