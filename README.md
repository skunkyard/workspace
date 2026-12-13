# Workspace

One folder, `~/code`, holds every project as an independent git repository.
Open it as a single window in your editor; its source control view lists each
repository on its own. This repository holds only the workspace's own setup: the
shared Claude Code rules, a four-line status line, and the folder layout.

From [Skunk Yard](https://skunkyard.com), an open workshop of experiments and
findings.

## Layout

```
~/code/                 this repository
├── .gitignore          ignores everything except the files below
├── CLAUDE.md           rules for every Claude Code session under ~/code
├── LICENSE
├── README.md
├── repos.example.txt   copy to repos.txt and list your projects
├── statusline.sh       Claude Code status line
├── scratch/            work that isn't a repository yet; only its README is tracked
├── project-a/          independent repository, ignored here
└── project-b/          independent repository, ignored here
```

The `.gitignore` starts with `/*`, which ignores everything, and then un-ignores
only the workspace files. Projects aren't submodules: each keeps its own remote,
history, and visibility, and this repository never sees them.

## Set up

1. Clone this repository as `~/code`:

   ```sh
   git clone git@github.com:skunkyard/workspace.git ~/code
   ```

2. Copy `repos.example.txt` to `repos.txt`, list your projects, and clone any that
   are missing:

   ```sh
   cd ~/code && grep -v '^#' repos.txt | while read -r u; do [ -d "$(basename "$u" .git)" ] || git clone "$u"; done
   ```

3. Ignore Claude Code worktrees in every repository on the machine:

   ```sh
   echo '.claude/worktrees/' >> ~/.config/git/ignore
   ```

4. Point Claude Code at the status line. In `~/.claude/settings.json`:

   ```json
   "statusLine": { "type": "command", "command": "sh ~/code/statusline.sh" }
   ```

   It needs `jq`, and runs on macOS and Linux.

## Which instructions Claude Code reads

Claude Code loads `CLAUDE.md` from the folder you start in and every folder above
it, top first. A `CLAUDE.md` in a folder below loads only once Claude reads or
edits a file there. Project settings, agents, and permissions in
`.claude/` load only from the folder you start in.

| File | Start in `~/code/project-a` | Start in a worktree of `project-a` | Start in `~/code` |
|---|---|---|---|
| `~/.claude/CLAUDE.md` | At launch | At launch | At launch |
| `~/code/CLAUDE.md` | At launch | At launch | At launch |
| `project-a/CLAUDE.md` | At launch | At launch | Only after Claude touches a file in `project-a` |
| `project-a/.claude/` settings and agents | Yes | Yes | No |
| `~/.claude/settings.json` | Yes | Yes | Yes |

So start each session inside the project:

```sh
cd ~/code/project-a && claude
```

For two sessions in one project at the same time, give each its own worktree so
their changes don't collide:

```sh
cd ~/code/project-a && claude -w fix-login
```

Sources: [How CLAUDE.md files load](https://code.claude.com/docs/en/memory#how-claude-md-files-load),
[Settings files](https://code.claude.com/docs/en/settings),
[Worktrees](https://code.claude.com/docs/en/worktrees).

## Status line

```
Opus 5.5 · project-a (dev)
session: fix-login · goal: Fix the login redirect loop
ctx: 34% · tokens: 68.2K in / 12.1K out
5h: 62% left (resets 3:40pm) · week: 80% left (resets wed 7:40pm)
```

- **Session** is the name set with `/rename` or `claude --name`.
- **Goal** is the first line of `~/.claude/session-goals/<session id>`.
  `CLAUDE.md` tells Claude to write it at the start of each session.
- **Usage left** comes from the 5-hour and 7-day limits on Pro, Max, and Ultra
  plans. It appears after the session's first reply.

The fields come from the [status line JSON](https://code.claude.com/docs/en/statusline).

## License

Public domain, under [the Unlicense](LICENSE).
