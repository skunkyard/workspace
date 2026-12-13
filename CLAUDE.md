# Workspace rules

These rules apply to every Claude Code session started anywhere under `~/code`.
Each project's own `CLAUDE.md` loads after this file, so where the two differ, the
project's rules win.

## Layout

- `~/code` is the workspace repository. It tracks only the files its `.gitignore`
  un-ignores: this file, `.gitignore`, `README.md`, `LICENSE`, `repos.example.txt`, `statusline.sh`, and
  `scratch/README.md`.
- Every other folder in `~/code` is an independent git repository with its own
  remote, rules, and visibility. None is a submodule.
- `scratch/` holds work that isn't a repository yet. Nothing in it is published.
- `repos.txt` lists the clone URL of every project. It stays local because it can
  name private repositories.

## Sessions

- At the start of every session, write a one-line goal for the session to
  `~/.claude/session-goals/$CLAUDE_CODE_SESSION_ID`, creating the folder if it's
  missing. The status line shows it. Rewrite the line when the goal changes.
- Work in one project per session. Start the session inside that project, not in
  `~/code`, so its `CLAUDE.md`, `.claude/settings.json`, and agents load.
- For parallel work in one project, start each session in its own worktree with
  `claude -w <task>`. Worktrees live in `<project>/.claude/worktrees/`.
- Don't edit, commit in, or run git commands against a project other than the
  session's own unless the user asks.

## Projects

- To add a project, clone it into `~/code/<name>/` and add its URL to `repos.txt`.
- To promote a scratch folder, move it to `~/code/<name>/`, run `git init`, and
  add its URL to `repos.txt` once it has a remote.
- Never add a project's files to the workspace repository. Before a commit in
  `~/code`, run `git status --ignored` and check that only workspace files are
  staged.
