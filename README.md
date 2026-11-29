# Shellbox

Keep personal shell helpers in a clear directory structure: fixed shortcuts
in `aliases`, shell functions in `functions/`, and standalone commands in
`scripts/`. Each command stays easy to inspect, including when an AI agent
writes it.

Keep your helpers in this repository's `domains/` directory.
There is no plugin manager, manifest, shared CLI library, or build step.

## How it works

```text
.zshrc -> setup/init -> domains -> aliases + functions + scripts
```

`setup.sh` adds a small managed block to `.zshrc`. The init script then:

- sources aliases and functions;
- links scripts into `bin/`; and
- adds `bin/` to `PATH`.

`bin/` is one stable PATH entry. Adding or removing domains changes its
generated links when the loader next runs; it does not add domain paths to
`PATH`.

### What Is a Domain

A domain is a directory that groups related aliases, functions, and scripts.

Shellbox has two domain directories:

- `domains/` contains custom helpers and is ignored by Git.
- `example-domains/` contains the helpers I use on my machines.

### List Helpers

Show aliases, functions, and scripts from the currently selected sources,
grouped by domain. Bundled examples are included only in examples mode:

```sh
shellbox-list
```

Example output:

```text
shellbox
└── git
    ├── aliases
    │   ├── alias gdiscard='git restore --worktree --'
    │   ├── alias gp='git push'
    │   ├── alias gpl='git pull --ff-only'
    │   └── alias gs='git status'
    ├── functions
    │   ├── gd
    │   └── gl
    └── scripts
        └── gh-init
```

## Setup

The core currently targets Linux with GNU utilities and Zsh. The installer and
standalone shell scripts use Bash. Sourced helpers retain Bash compatibility
where simple; macOS compatibility is not claimed. Optional examples have their
own requirements. ShellCheck and shfmt are only needed for development checks.

Clone the repository and run setup:

```sh
git clone https://github.com/tridimensionaal/shellbox.git "$HOME/.shellbox"
cd "$HOME/.shellbox"
./setup.sh
```

Setup creates `domains/` in the repository and adds a managed block to
`.zshrc` with the absolute path to the loader:

```zsh
# ---start_of_shellbox_setup---
# managed by Shellbox (do not edit inside this block)
source "/path/to/shellbox/setup/init" --domains-only
# ---end_of_shellbox_setup---
```

Open a new shell after setup.

### Example Domains vs. Custom Domains

The default setup loads only `domains/`. The included
`example-domains/` are the author's own helpers: an optional cookbook, not a
required dependency or a collection manager. Copy selected examples into your
`domains/` and review them before use.

For compatibility, setup can also load the entire bundled collection:

```sh
./setup.sh --with-examples
```

Example domains load first and custom domains load afterward. Running setup
again switches between the two modes without adding another block.

See [example-domains/README.md](./example-domains/README.md) for commands and
requirements. When the whole collection is enabled, core updates also update
those active helpers. Copies in `domains/` remain yours.

### Loading Rules

Within each source, domains and their files load in byte-sorted order. Only
each domain's `aliases` file, `functions/`, and `scripts/` are discovered; names
of unrelated parent directories do not change how a file is handled. Later
definitions or links of the same kind replace earlier ones. Examples load
before personal helpers. Domain names organize files; they do not namespace
commands. Normal shell precedence between aliases, functions, and PATH still
applies; `type -a NAME` shows how the shell resolves a particular name.
Avoid an alias and function with the same name: alias expansion can interfere
with function declarations.

When a sourced file fails, Shellbox reports its path and status, continues
loading the remaining helpers, and returns a nonzero status. A script-link
collision also leaves other helpers available. Errors preparing the core or
`domains/` directory stop initialization.

`shellbox-list` inventories the selected sources, not every definition already
in the running shell. It skips Zsh-only functions in Bash and scripts without
executable permission.

`bin/` is dedicated generated output: startup removes its symlinks and builds
the current set, without deleting their targets. Do not store personal source
files or manually maintained symlinks there. A non-symlink command-name
collision is reported instead of being overwritten.

Open a fresh shell after adding, removing, or renaming domains. Re-sourcing
refreshes links but does not unload previously defined aliases and functions.

### Create a Domain

Create a domain under `domains/` in the repository:

```text
domains/git/
├── aliases
├── functions/
│   └── gd
└── scripts/
    └── gh-init
```

`aliases` contains normal alias definitions:

```zsh
alias gs='git status'
```

Files under `functions/` have a shebang and define a function:

```bash
#!/usr/bin/env bash

gd() {
    command git diff "$@"
}
```

These files are sourced into the calling shell. Define the helper without
invoking it; do not call `exit` or enable global strict mode. Use `return` for
failures. The shebang helps editors identify the
shell syntax, and Shellbox uses it to recognize function files. A `zsh`
shebang also tells Shellbox to skip that file when running under Bash.
Use `if` for optional initialization; a final failing `command -v ... && ...`
also makes a sourced file return a failure status.

Files under `scripts/` are standalone executables with a shebang. Their
filenames become commands on `PATH`; the loader also accepts non-shell
interpreters. See [Write a Helper](#write-a-helper) below to create a Bash
script with the standard format.

No registration is needed. Make scripts executable explicitly, then open a new
shell and the domain is loaded.

An example can be copied into a new domain. If the destination already exists,
review and copy individual files instead of replacing personal helpers:

```sh
cp -R example-domains/git domains/git
```

### Write a Helper

Use an alias for a fixed command shortcut, a function for work that needs the
calling shell (such as `cd` or virtual environment activation), and a script
for independent commands with their own options or multiple steps. Small
argument-forwarding wrappers can also be functions.

Create a standalone Bash command by copying the starter from the repository
root:

```sh
mkdir -p domains/files/scripts
cp templates/script domains/files/scripts/my-command
chmod +x domains/files/scripts/my-command
```

The starter includes strict mode, help handling, and `main()`. Edit its help
and body; it does not depend on a shared library or require a build step.
Only executable scripts are linked; Shellbox does not change their permissions.
The optional `touch-f` example remains available for creating other file types.

Open the repository in your agent or editor. [AGENTS.md](AGENTS.md) defines
the helper choices, script format, and verification commands for this layout.

### Check Shell Files

`check.sh` is a manual development tool. It is not run during installation or
shell startup, and is not required to use Shellbox:

```sh
./check.sh
./check.sh domains/files/scripts/my-command
```

Checking requires Bash, Zsh, Git, awk, ShellCheck, and shfmt. The default scans
tracked and unignored new shell files; pass ignored custom helpers explicitly.
Install ShellCheck and shfmt using your package manager, for example:

```sh
sudo pacman -S shellcheck shfmt  # Arch Linux
```

Verified versions: ShellCheck 0.11.0 and shfmt 3.14.1. Use matching versions
when comparing diagnostics or formatting across machines.

Bash files receive `bash -n`, ShellCheck, and `shfmt -ln bash -i 4 -d`.
Sourced Bash files also receive `zsh -fn`; Zsh-only files receive Zsh syntax
checks. Other interpreters are skipped. The checker also verifies executable
permissions and a few literal structure conventions from [AGENTS.md](AGENTS.md).
It never runs helpers; its text checks do not prove runtime behavior or catch
every way to change shell options. To format a Bash file:

```sh
shfmt -ln bash -i 4 -w path/to/file
```

The existing `./test-setup.sh` is separate: it checks installer changes using
temporary home directories, including startup-file selection, symlinks,
permissions, repeat runs, and quoted paths.

[CI](.github/workflows/ci.yml) runs these two commands on Linux for pull
requests and pushes to `main`, using the tool versions above. It checks shipped
files and installer behavior. It does not execute example commands, provide
loader integration coverage, or inspect private personal helpers.

### Update or Remove Shellbox

Update the installed core manually:

```sh
git -C "$HOME/.shellbox" pull --ff-only
```

`domains/` is ignored by Shellbox's Git repository; keep your own backup or
version history for personal helpers. Open a new shell after updating. There
is no automatic updater.

To remove Shellbox, remove its marked managed block from the startup file you
configured, then remove the installation directory when ready. Preserve or move
your `domains/` directory first. Restart the terminal session to discard loaded
aliases and functions.

### Other Setup Options

```sh
./setup.sh --dry-run
./setup.sh --rc-file "$HOME/.zshrc"
./setup.sh --shell bash
```

If you are unsure how to use `setup.sh`, run `./setup.sh --help` to see the
available options.

Zsh uses `${ZDOTDIR:-$HOME}/.zshrc` by default. Bash support is kept where it
stays simple, but Zsh is the main target.

### Upgrading from the Old Layout

The old version loaded helpers from `modules/`. Run
`./setup.sh --with-examples` to keep loading the included helpers, then move any
personal domains left in `modules/` into `domains/`. Startup no longer adds
executable permissions: make intended commands executable explicitly
with `chmod +x path/to/script` before reloading.

Old generated script links are cleaned the next time Shellbox loads.

## License

[MIT](LICENSE).
