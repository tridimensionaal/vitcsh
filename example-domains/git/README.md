# Git domain

Short helpers for common Git commands.

## Functions

### gd

Show a diff using Git's normal pager behavior, or print it directly when
`--no-pager` is the first argument. Other diff arguments are passed through.

```sh
gd
gd --staged
gd --no-pager
gd --no-pager --staged
```

### gl

Show a compact commit graph with abbreviated hashes, author dates and times in
the local timezone, commit titles, and branch or tag names. Uses Git's normal
pager behavior and defaults to the current branch's history. Additional
`git log` arguments are passed through.

```sh
gl                   # Current branch's history
gl -20               # Latest 20 commits
gl --all             # History across all branches
gl origin/main..HEAD # Commits ahead of origin/main
gl '@{u}..HEAD'       # Commits ahead of this branch's upstream
```

The `@{u}` form requires a configured upstream. Remote-tracking references
reflect the last fetch or other local update; this helper does not fetch.

## Aliases

- `gs` — Show the working tree status.
- `gp` — Push the current branch, or pass a remote and branch explicitly.
- `gpl` — Pull only when Git can fast-forward without creating a merge commit.
- `gdiscard` — Discard unstaged changes in one or more tracked files.

```sh
gs
gp
gp origin main
gpl
gpl origin main
gdiscard README.md
```
