# Shellbox

A small framework for organizing Zsh aliases, functions, and scripts into
domains.

It uses regular shell files and one small loader, so the whole setup is easy to
inspect.

## How it works

```text
.zshrc -> setup/init -> domains -> aliases + functions + scripts
```

`setup.sh` adds one source line to `.zshrc`. The init script then:

- sources aliases and functions;
- links scripts into `bin/`; and
- adds `bin/` to `PATH`.

That is the whole mechanism. There is no plugin manager or manifest.

### What Is a Domain

A domain is a directory that groups related aliases, functions, and scripts.

Shellbox has two domain directories:

- `domains/` contains custom helpers and is ignored by Git. Set
  `SHELLBOX_DOMAINS_DIR` to use a personal directory elsewhere.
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
    │   └── gd
    └── scripts
        └── gh-init
```

## Setup

```sh
git clone https://github.com/tridimensionaal/shellbox.git "$HOME/.shellbox"
cd "$HOME/.shellbox"
./setup.sh
```

Setup creates `domains/` and adds this block to `.zshrc`:

```zsh
# ---start_of_shellbox_setup---
# managed by Shellbox (do not edit inside this block)
source "/path/to/shellbox/setup/init" --domains-only
# ---end_of_shellbox_setup---
```

Open a new shell after setup.

To keep personal files outside the installation:

```sh
SHELLBOX_DOMAINS_DIR="$HOME/my-shell/domains" ./setup.sh
```

The path must be absolute. Setup creates it and saves the selection in the
managed startup block. Run the command again to change it; existing helpers
are never moved automatically. Without the variable, the existing `domains/`
location remains the default. `bin/` is reserved for generated symlinks;
personal source files belong in the domains directory.

### Example Domains vs. Custom Domains

The default setup loads only custom domains from `domains/`. To also load the
included `example-domains/`:

```sh
./setup.sh --with-examples
```

Example domains load first and custom domains load afterward. Running setup
again switches between the two modes without adding another block.

The included domains cover files, Git, grep, navigation, processes, Python,
and tmux. See [example-domains/README.md](./example-domains/README.md) for their
commands and requirements.

### Create a Domain

Create a directory under `domains/`:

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

These files are sourced, not executed. The shebang helps editors identify the
shell syntax, and Shellbox uses it to recognize function files. A `zsh`
shebang also tells Shellbox to skip that file when running under Bash.

Files under `scripts/` are standalone executables with a shebang. Their
filenames become commands on `PATH`; the loader also accepts non-shell
interpreters. See [Write a Helper](#write-a-helper) below to create a Bash
script with the standard format.

No registration is needed. Open a new shell and the domain is loaded.

An example domain can also be copied as a starting point:

```sh
cp -R example-domains/git domains/git
```

### Write a Helper

Use an alias for a fixed command shortcut, a function for work that needs the
calling shell (such as `cd` or virtual environment activation), and a script
for independent commands with their own options or multiple steps. Small
argument-forwarding wrappers can also be functions.

Create a standalone Bash command by copying the core starter. From the
Shellbox checkout, for an external personal workspace:

```sh
mkdir -p "$HOME/my-shell/domains/files/scripts"
cp templates/script "$HOME/my-shell/domains/files/scripts/my-command"
chmod +x "$HOME/my-shell/domains/files/scripts/my-command"
```

The starter includes strict mode, help handling, and `main()`. Edit its help
and body; it does not depend on a shared library or require a build step.
Only executable scripts are linked; Shellbox does not change their permissions.
The optional `touch-f` example remains available for creating other file types.

For a new personal workspace, copy the authoring guide for your AI agent.
If an `AGENTS.md` already exists there, merge the relevant rules instead:

```sh
cp templates/AGENTS.md.example "$HOME/my-shell/AGENTS.md"
```

Open that workspace in your agent or editor. Its `AGENTS.md` describes helper
authoring; the installation's `AGENTS.md` describes maintaining Shellbox itself.
The personal guide is yours to edit and is never overwritten by updates.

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

### Keep Custom Domains in Git

`domains/` is ignored by the main repo. It can be its own Git repository:

```sh
git -C domains init
git -C domains add .
git -C domains commit -m "Add my shell domains"
```

Since `domains/` is ignored, deleting the Shellbox directory also deletes those
local files unless they are stored somewhere else.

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
personal domains left in `modules/` into `domains/`.

Old generated script links are cleaned the next time Shellbox loads.
