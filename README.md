# memsync

Sync your `~/.claude/` config — skills, settings, `CLAUDE.md`, memory — across machines via a shared git repo and symlinks. Edit on any machine, commit, push, pull elsewhere. Changes are live; no copying, no master/consumer.

> **This is a public template.** Fork it, populate with your own `~/.claude/` content on the first machine, then sync that across all your machines. Customize the README, paths, and workflows however you like.

---

## TL;DR

### A) Setting up on a machine where the repo is already populated *(the common case)*

```bash
git clone <your-fork-url> ~/code/memsync
cd ~/code/memsync && ./install.sh
echo "source $HOME/code/memsync/shell/claude-wrapper.sh" >> ~/.zshrc
source ~/.zshrc
```

That's it. Skills/settings/memory are now live in `~/.claude/` via symlinks. Plugins auto-install on next `claude` launch.

**Or — paste this into a fresh Claude Code session for a guided install:**

> Read `~/code/memsync/README.md` and run `./install.sh`. After it completes, invoke `/sync-status` for a verification report. Then remind me to add `source ~/code/memsync/shell/claude-wrapper.sh` to my `~/.zshrc`, install gstack if I use it, and authorize any plugins that need auth.

### B) First-time seed *(very first machine only — the repo is currently empty)*

```bash
git clone <your-fork-url> ~/code/memsync
cd ~/code/memsync
claude
```

Then paste this into the Claude session:

> Read `~/code/memsync/README.md`. First verify the repo contains only scaffolding (`README.md`, `install.sh`, `.gitignore`, `LICENSE`). If that's true, walk me through the **First-time seed** section phase by phase, pausing for my confirmation between phases. Run Phase 0 (safety backup) before anything else. If the repo has more content than scaffolding, stop and tell me — this isn't the seed scenario.

This bootstraps the repo from your existing `~/.claude/`. Done once, ever.

---

## How it works

This repo holds the canonical files. Each machine has symlinks at `~/.claude/<item>` pointing into this repo. Reads and writes to `~/.claude/<item>` transparently hit the repo file. `git commit && push` from any machine; `git pull` on the others — everything stays in sync.

```
~/.claude/CLAUDE.md     ──▶   <repo>/CLAUDE.md      (real file, in this repo)
~/.claude/skills/       ──▶   <repo>/skills/        (real dir, in this repo)
~/.claude/settings.json ──▶   <repo>/settings.json
... etc
```

Local-only state in `~/.claude/` (sessions, cache, plugin binaries, etc.) stays as real files alongside the symlinks. They are not synced.

**`install.sh` is strictly pull-only** — it never writes to this repo, never runs `git add`, `commit`, or `push`. Publishing changes is always a manual, deliberate `git commit && git push` from the repo. This means no automation can accidentally publish your local config to the wrong place.

---

## What gets synced

| Path in repo | Target in `~/.claude/` | Purpose |
| --- | --- | --- |
| `CLAUDE.md` | `~/.claude/CLAUDE.md` | Global user instructions |
| `settings.json` | `~/.claude/settings.json` | Hooks, statusline, plugins, marketplaces |
| `statusline-command.sh` | `~/.claude/statusline-command.sh` | Statusline script |
| `skills/` | `~/.claude/skills/` | Personal skills (incl. `sync-status`) |
| `commands/` *(if present)* | `~/.claude/commands/` | Custom slash commands |
| `agents/` *(if present)* | `~/.claude/agents/` | Custom subagents |
| `keybindings.json` *(if present)* | `~/.claude/keybindings.json` | Custom key bindings |
| `memory/<encoded-path>/` | `~/.claude/projects/<encoded-path>/memory/` | Per-project auto-memory |
| `scripts/` | (referenced by hooks; not symlinked) | Sync helper scripts |
| `shell/claude-wrapper.sh` | (sourced from `~/.zshrc` per machine) | Interactive end-of-session push prompt |

## What is NOT synced (and why)

These remain real, local, per-machine. Never move them into this repo.

| Path | Reason |
| --- | --- |
| `~/.claude/sessions/` | Live conversation state — multi-machine writes corrupt it |
| `~/.claude/projects/<encoded>/` (everything except `memory/`) | Conversation transcripts — large, per-machine |
| `~/.claude/cache/`, `downloads/`, `backups/` | Regenerated automatically |
| `~/.claude/file-history/`, `paste-cache/`, `shell-snapshots/`, `session-env/`, `ide/`, `telemetry/` | Volatile runtime state |
| `~/.claude/history.jsonl` | Local prompt history |
| `~/.claude/.credentials.json` | **SECRETS — never commit** |
| `~/.claude/mcp-needs-auth-cache.json` | Per-machine auth state |
| `~/.claude/plugins/<name>/` | Plugin binaries — `settings.json` lists marketplaces and `enabledPlugins`, plugins reinstall themselves on first `claude` launch |
| `~/.claude/settings.local.json` | Per-machine override (paths, env-specific bits) |
| Skills installed by external tools (e.g., gstack) | The tool manages its own install per-machine; gitignore them in your fork |

---

## Setup on a machine (detailed)

This is the **only** install flow after the repo has been seeded. It works on every machine, every time. Pull-only — it cannot overwrite the repo.

### Prerequisites

- **Claude Code** — https://claude.com/claude-code
- **Git** + **GitHub access** (SSH key, `gh auth login`, or HTTPS token)

### Step 1 — Clone your fork

```bash
git clone <your-fork-url> ~/code/memsync
cd ~/code/memsync
```

You can put it anywhere — `~/code/memsync` is just a convention. Keep the path consistent across your machines if you use absolute path settings (e.g., marketplace `directory` paths in `settings.json`).

### Step 2 — Run the installer

```bash
./install.sh
```

`install.sh` symlinks every synced item from the repo into `~/.claude/`. If a real file already exists at any sync path, it's moved aside once as `<item>.bak.<timestamp>` before being replaced. Re-running is safe and won't accumulate backups.

### Step 3 — Per-machine extras (one-time)

These don't sync; do them once on each machine.

1. **Source the shell wrapper** — adds an interactive push prompt at every `claude` exit:
   ```bash
   echo "source $HOME/code/memsync/shell/claude-wrapper.sh" >> ~/.zshrc
   source ~/.zshrc
   ```

2. **Install any external skill managers** (gstack, etc.) per their own instructions. Their skills will reappear under `~/.claude/skills/`.

3. **Authorize plugins** that need OAuth/API keys on first use. `settings.json` already lists `enabledPlugins`, so they auto-install at next `claude` launch — but auth is per-machine.

4. **Verify absolute paths in `settings.json`**. If `extraKnownMarketplaces` or hooks reference paths that don't exist on this machine, override them in `~/.claude/settings.local.json` (which is gitignored — local-only).

### What's live immediately vs. on next `claude` launch

| Thing | When it's live |
| --- | --- |
| Skills (incl. `/sync-status`), `CLAUDE.md`, `settings.json`, `commands/`, `agents/` | **Immediately after install.sh** (just symlinked files) |
| Plugins listed in `enabledPlugins` | **After next `claude` launch** (~30–60s auto-install) |
| External-managed skills | After you separately install the manager (gstack, etc.) |
| Plugin auth (Figma, Supabase MCP, etc.) | After you authorize each on first use |

---

## Automated setup with Claude Code

After cloning, paste the TL;DR (A) prompt into a fresh `claude` session. Claude will:

1. Read this README
2. Run `./install.sh`
3. Verify symlinks resolved (each `~/.claude/<item>` should be a symlink into the repo)
4. Invoke `/sync-status` for a structured status report
5. Remind you to source the shell wrapper, install gstack (if used), and authorize plugins

### If the repo is empty (only scaffolding)

If Claude finds the repo contains only `README.md`, `install.sh`, `.gitignore`, `LICENSE`, the repo has never been seeded. In that case:

- `install.sh` runs cleanly but creates zero symlinks (every sync source is missing).
- `/sync-status` does not exist yet (it's created in seed Phase 2).
- `~/.claude/` items remain real local files.

This may be the intended seed machine, but **Claude must stop and ask** rather than run the seed implicitly. The seed is a one-shot, semi-destructive bootstrap that publishes this machine's `~/.claude/` to GitHub as canonical. Always have a human confirm.

### Things Claude cannot do during setup

- **Trigger plugin install** — `/plugin install` and other slash commands are user input, not tools. Plugins auto-install when you launch a fresh `claude` after `install.sh`.
- **Source the shell wrapper** — modifying `~/.zshrc` is a shell action you run yourself.
- **Install external skill managers** — they're separate tools with their own installers.
- **Resolve absolute-path issues** in `settings.json` — Claude can identify them; you decide how to override.

---

## First-time seed (very first machine only)

⚠ **Skip this entirely if the repo is already populated.** This is a one-off bootstrap done by exactly one machine, exactly once, ever. After this, no machine ever runs the seed flow again — they just clone + `install.sh`.

### When this applies

Only when:
- The repo contains **only scaffolding** (`README.md`, `install.sh`, `.gitignore`, `LICENSE`) — no `skills/`, no `CLAUDE.md`, no `settings.json`, etc.
- This specific machine has the canonical `~/.claude/` content you want all your machines to share.

If `git status` of the cloned repo shows it already has skills, settings, etc., **do not run this**. Use the regular Setup flow.

### Phase 0 — Safety backup

```bash
cp -R ~/.claude ~/.claude.backup.$(date +%Y%m%d-%H%M%S)
```

### Phase 1 — Clone and copy your existing config

```bash
git clone <your-fork-url> ~/code/memsync
cd ~/code/memsync

cp -R ~/.claude/skills .
cp ~/.claude/CLAUDE.md ~/.claude/settings.json ~/.claude/statusline-command.sh .
[ -d ~/.claude/commands ] && cp -R ~/.claude/commands .
[ -d ~/.claude/agents ] && cp -R ~/.claude/agents .
[ -f ~/.claude/keybindings.json ] && cp ~/.claude/keybindings.json .
```

### Phase 2 — Add the `/sync-status` skill

```bash
mkdir -p skills/sync-status
cat > skills/sync-status/SKILL.md << 'SKILL_EOF'
---
name: sync-status
description: Review and optionally push uncommitted changes in the memsync repo. Invoke before ending a session to avoid losing work.
---

# sync-status

When the user invokes this skill:

1. Run `bash $HOME/code/memsync/scripts/check-sync-status.sh` and show the output to the user.
2. If the working tree is clean and up-to-date, confirm: "All sync changes are committed and pushed."
3. If the working tree is dirty:
   - Show the user a concise summary of changes.
   - Ask: "Push these changes? [y/N]"
   - If yes: ask for a commit message (default to `Update from $(hostname) on $(date +%Y-%m-%d)` if blank), then run:
     ```
     cd $HOME/code/memsync && git add -A && git commit -m "<msg>" && git push
     ```
   - Confirm success or surface any errors.
4. If the repo is behind origin (remote has new commits): offer to pull first. If ahead (local has unpushed commits): offer to push.

This skill is the deliberate, interactive way to review and publish sync changes mid-session. Use it before ending a long session.
SKILL_EOF
```

### Phase 3 — Add the helper scripts

```bash
mkdir -p scripts

cat > scripts/check-sync-status.sh << 'SCRIPT_EOF'
#!/usr/bin/env bash
# Print the status of the memsync repo: dirty files, ahead/behind counts.
# Used by the SessionEnd hook and the /sync-status skill.
REPO="${HOME}/code/memsync"
[ -d "${REPO}/.git" ] || exit 0

cd "$REPO" 2>/dev/null || exit 0

DIRTY="$(git status --porcelain 2>/dev/null)"
AB="$(git rev-list --left-right --count HEAD...@{u} 2>/dev/null)"
AHEAD="$(echo "$AB" | awk '{print $1}')"
BEHIND="$(echo "$AB" | awk '{print $2}')"

if [ -z "$DIRTY" ] && [ "${AHEAD:-0}" = "0" ] && [ "${BEHIND:-0}" = "0" ]; then
  echo "memsync: clean and up to date"
  exit 0
fi

echo ""
echo "=== memsync status ==="
if [ -n "$DIRTY" ]; then
  echo ""
  echo "Uncommitted changes:"
  echo "$DIRTY" | head -30
fi
[ "${AHEAD:-0}" != "0" ] && echo "" && echo "Local commits not pushed: $AHEAD"
[ "${BEHIND:-0}" != "0" ] && echo "" && echo "Remote commits not pulled: $BEHIND (run 'git pull' in $REPO)"
echo ""
echo "To publish:"
echo "  cd $REPO && git add -A && git commit -m '...' && git push"
echo ""
SCRIPT_EOF
chmod +x scripts/check-sync-status.sh

cat > scripts/sync-pull-on-start.sh << 'SCRIPT_EOF'
#!/usr/bin/env bash
# Auto-pull the memsync repo on session start, if safe.
# Skips silently if dirty, offline, or unconfigured.
REPO="${HOME}/code/memsync"
[ -d "${REPO}/.git" ] || exit 0

cd "$REPO" 2>/dev/null || exit 0

# Skip if local has uncommitted changes (don't risk a merge on top)
if [ -n "$(git status --porcelain 2>/dev/null)" ]; then
  echo "memsync: local changes present, skipping auto-pull"
  exit 0
fi

BEFORE="$(git rev-parse HEAD 2>/dev/null)"
git pull --quiet --ff-only 2>/dev/null || exit 0
AFTER="$(git rev-parse HEAD 2>/dev/null)"

if [ "$BEFORE" != "$AFTER" ]; then
  COUNT="$(git rev-list --count "$BEFORE..$AFTER" 2>/dev/null)"
  echo "memsync: pulled $COUNT new commit(s) from origin"
fi
SCRIPT_EOF
chmod +x scripts/sync-pull-on-start.sh
```

### Phase 4 — Add the shell wrapper

```bash
mkdir -p shell
cat > shell/claude-wrapper.sh << 'WRAPPER_EOF'
# Wrapper around the claude CLI. After every claude exit (including Esc-Esc,
# Ctrl-D, /exit), if memsync has uncommitted changes, prompt to push.
#
# Source this file from your ~/.zshrc or ~/.bashrc:
#   source ~/code/memsync/shell/claude-wrapper.sh

claude() {
  command claude "$@"
  local exit_code=$?
  local repo="${HOME}/code/memsync"

  [ -d "${repo}/.git" ] || return $exit_code

  local dirty
  dirty="$(git -C "$repo" status --porcelain 2>/dev/null)"
  [ -z "$dirty" ] && return $exit_code

  echo ""
  echo "=== memsync has uncommitted changes ==="
  git -C "$repo" status --short
  echo ""

  printf "Commit and push now? [y/N] "
  local ans
  read -r ans
  if [ "$ans" = "y" ] || [ "$ans" = "Y" ]; then
    printf "Commit message (blank for default): "
    local msg
    read -r msg
    [ -z "$msg" ] && msg="Update from $(hostname) on $(date +%Y-%m-%d)"
    git -C "$repo" add -A && \
    git -C "$repo" commit -m "$msg" && \
    git -C "$repo" push
  fi

  return $exit_code
}
WRAPPER_EOF
```

### Phase 5 — Add hooks to `settings.json`

`settings.json` was copied from your `~/.claude/` in Phase 1. Now patch it to register the SessionStart and SessionEnd hooks. **Recommended: use the `update-config` skill** if you have it — it knows the canonical hook syntax and won't break existing hooks. Or use jq:

```bash
# Backup first
cp settings.json settings.json.preseed.bak

# Patch (merges into existing hooks if any)
jq '. + {
  hooks: ((.hooks // {}) + {
    SessionStart: (((.hooks // {}).SessionStart // []) + [{
      hooks: [{type: "command", command: "$HOME/code/memsync/scripts/sync-pull-on-start.sh"}]
    }]),
    SessionEnd: (((.hooks // {}).SessionEnd // []) + [{
      hooks: [{type: "command", command: "$HOME/code/memsync/scripts/check-sync-status.sh"}]
    }])
  })
}' settings.json > settings.json.new && mv settings.json.new settings.json
```

Verify with `cat settings.json | jq '.hooks'` — you should see both `SessionStart` and `SessionEnd` entries pointing at the script paths.

### Phase 6 — Memory migration (optional)

For each project's auto-memory you want synced:

```bash
ENCODED="-Users-yourname-code-someproject"   # the actual folder name in ~/.claude/projects/
mkdir -p memory
mv ~/.claude/projects/$ENCODED/memory memory/$ENCODED
ln -s "$(pwd)/memory/$ENCODED" ~/.claude/projects/$ENCODED/memory
```

⚠ Memory only carries to other machines if the project lives at the **same absolute path** on each machine. If your projects live at different paths across machines, the encoded folder names won't match and memory won't be active.

### Phase 7 — Review and push

```bash
git status
git diff --stat
```

**Before committing, confirm none of these are staged:**
- `.credentials.json` or anything matching `*credential*` / `*secret*` / `*token*` / `*.key` / `*.pem`
- `*.jsonl` transcripts
- Anything from "What is NOT synced"

After review:

```bash
git add -A
git commit -m "Initial seed from $(hostname)"
git push
```

### Phase 8 — Install on this machine

The seed moved/copied your config into the repo. Now create the symlinks back from `~/.claude/`:

```bash
./install.sh
```

Originals were already moved during seed, but if `install.sh` finds anything still real at sync paths, it backs them up as `.bak.<timestamp>`.

### Phase 9 — Source the shell wrapper

```bash
echo "source $HOME/code/memsync/shell/claude-wrapper.sh" >> ~/.zshrc
source ~/.zshrc
```

(Repeat on every machine after running `install.sh`. Per-machine, not synced.)

### After the seed

The repo is populated. Every other machine just runs the regular **Setup on a machine** flow at the top — three commands and they're synced. The seed is done forever; never run again.

---

## Daily workflow

Edits to anything synced go straight to the repo via symlinks. No "rsync to repo" step.

```bash
# edit anywhere — these are all the same file:
$EDITOR ~/.claude/CLAUDE.md
$EDITOR ~/code/memsync/CLAUDE.md
```

To publish, you have three layers of safeguard:

### Layer 1 — `/sync-status` skill (interactive, mid-session)

Most deliberate. While in a `claude` session, type:

```
/sync-status
```

Claude shows what changed, asks if you want to push, prompts for a commit message, runs `git add/commit/push`.

### Layer 2 — Shell wrapper (interactive, after every `claude` exit)

If you sourced `shell/claude-wrapper.sh` in your `~/.zshrc`, every time `claude` exits — including Esc-Esc — your shell takes over and prompts:

```
=== memsync has uncommitted changes ===
 M skills/foo/SKILL.md
 M CLAUDE.md

Commit and push now? [y/N]
```

Answer `y` for an interactive commit/push, `N` to defer. Catches forgotten changes when you don't remember to invoke `/sync-status`.

### Layer 3 — SessionEnd hook (passive, fallback)

If neither of the above caught it, the SessionEnd hook prints a recap to your terminal after Claude Code exits — informational only, no prompt. Useful on machines where the shell wrapper isn't sourced yet.

### Pulling updates

`git pull` manually, or rely on the SessionStart hook to auto-pull whenever you launch a fresh `claude` session (only if the working tree is clean — won't risk a merge on top of your local changes).

---

## Memory

Auto-memory lives at `~/.claude/projects/<encoded-path>/memory/`, where `<encoded-path>` is the URL-encoded absolute path of the project's working directory.

### How `install.sh` handles memory

For each `memory/<encoded>/` folder in the repo, `install.sh`:
1. Creates `~/.claude/projects/<encoded>/` if missing
2. Symlinks `~/.claude/projects/<encoded>/memory` → repo's `memory/<encoded>/`

### How auto-memory writes propagate

Claude saves memory to `~/.claude/projects/<encoded>/memory/<file>.md` → symlink → file lands in `<repo>/memory/<encoded>/`. `git status` in the repo shows the new memory file. Commit and push to share with other machines.

### Path-key caveat

Memory only carries across machines if the project lives at the **same absolute path** on each machine. Workaround: symlink the project to the canonical path, e.g. `ln -s ~/work/dev/foo ~/Desktop/projects/foo`.

---

## Troubleshooting

**Broken symlink** (`ls -la` shows the link but `cat` errors)
The repo got moved/renamed. Either move it back, or re-run `install.sh` from the new location.

**`git status` shows untracked files from external skill managers (gstack, etc.)**
Add their skill folder names to `.gitignore` under the example pattern at the bottom.

**`settings.json` merge conflict on push**
Two machines edited it independently. Resolve as a normal git merge. Move per-machine bits to `~/.claude/settings.local.json` (gitignored — not synced).

**I want to keep my local version of one item, not sync it**
After `install.sh` runs, `~/.claude/<item>.bak.<timestamp>` has your original. To revert just that item:
```bash
rm ~/.claude/<item>                                    # remove the symlink
mv ~/.claude/<item>.bak.<timestamp> ~/.claude/<item>   # restore local
```

**Re-running `install.sh` is safe**
It's idempotent. Existing correct symlinks are silently re-pointed. Real files at sync paths are backed up *once* and replaced.

**The seed went sideways and I want to redo it**
Force-clear the repo on the remote, then re-run the seed:
```bash
cd <repo>
git rm -rf .
# (re-add README.md, install.sh, .gitignore, LICENSE)
git commit -m "reset seed" && git push --force
```
Destructive — only do this if you're certain.

---

## Why symlinks (briefly)

A symlink at `~/.claude/CLAUDE.md` is a tiny pointer that says "to read or write me, go to `<repo>/CLAUDE.md`." The OS handles this transparently — Claude Code reads `~/.claude/CLAUDE.md` and gets the repo's content; it writes there and the change lands in the repo. No copy step.

This means the "edit" and "the file in the repo" are the same operation. After editing, `git status` in the repo immediately shows the change. After `git pull` on another machine, the new content is live in `~/.claude/<item>` because the symlink target updated.

`install.sh` is just `mkdir -p ~/.claude` and a series of `ln -sfn` commands. It never copies, never writes to the repo, never pushes.

---

## License

MIT — see [LICENSE](LICENSE) file. Fork freely, modify freely, redistribute freely. Just keep the copyright notice in copies.
