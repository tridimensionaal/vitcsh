# Vitcsh

Vitcsh organizes personal shell helpers in `helpers/`, grouped by purpose:

```text
helpers/
└── git/
    ├── aliases
    ├── functions/
    │   └── gd
    └── scripts/
        └── gh-init
```

Vitcsh sources aliases and functions into your shell and links executable
scripts into `bin/`, which it adds to `PATH`. Edit the files in `helpers/`;
`bin/` is generated.

## Setup

Vitcsh targets Linux with GNU utilities. Zsh is the primary shell; the
installer uses Bash.

```sh
git clone https://github.com/tridimensionaal/vitcsh.git "$HOME/.vitcsh"
cd "$HOME/.vitcsh"
./setup.sh
```

Setup creates `helpers/` and adds the loader to your shell's startup file. Open
a new shell afterward. Use `./setup.sh --shell bash` for Bash, or
`./setup.sh --help` for all options.

## Add helpers

Create a folder under `helpers/` for each group of related helpers. Add only
the files you need. Helper names are global, so keep them unique across folders.

Put fixed command shortcuts in `helpers/git/aliases`:

```sh
alias gs='git status'
```

Use a function when a helper needs the calling shell, such as changing its
directory or environment, or for a tiny argument-forwarding wrapper.
For example, `helpers/git/functions/gd`:

```bash
#!/usr/bin/env bash

gd() {
    command git diff "$@"
}
```

Function files define the function matching their filename without invoking it.
They are sourced: do not call `exit` or enable global strict mode. Use a Zsh
shebang for Zsh-only syntax; those files are skipped in Bash.

Use a standalone script for independent work with its own options or multiple
steps. Start a Bash command by copying the template:

```sh
mkdir -p helpers/files/scripts
cp templates/script helpers/files/scripts/my-command
chmod +x helpers/files/scripts/my-command
```

Edit the copied file's help and body. Its filename becomes the command name;
scripts need a shebang and executable permission.

Open a new shell after adding, removing, or renaming helpers. Re-sourcing
refreshes script links but leaves old aliases and functions defined.
Run `vitcsh-list` to list helpers from the loaded folders.

Use `vitcsh-list --conflicts` to check for name collisions, or
`vitcsh-list --conflicts gd` to check one name. It compares helper files
with the current shell and shows which command is active. Warnings return
status 1. Replacing an example with a personal helper of the same kind
is informational and returns 0 if there are no warnings.

Within each collection, later groups and files in byte order win for the
same kind of helper. An existing alias can prevent a function from loading.
The check recognizes simple `alias name=value` lines and cannot recover
aliases or functions already overwritten.

## Examples

`example-helpers/` contains the author's own helpers. Copy selected files into
`helpers/` and review their requirements in the
[example documentation](example-helpers/README.md).

To load the entire bundled collection alongside your helpers:

```sh
./setup.sh --with-examples
```

Examples load first, followed by your helpers. Run `./setup.sh` again to return
to personal helpers only.

## Check files

`check.sh` checks shell syntax, formatting, and basic file conventions without
executing helpers. It requires Bash, Zsh, Git, awk, ShellCheck, and shfmt:

```sh
./check.sh
./check.sh helpers/files/scripts/my-command
```

The default checks repository files. `helpers/` is Git-ignored, so pass your
helper paths explicitly. [CI](.github/workflows/ci.yml) runs `check.sh` and
the existing installer checks in `test-setup.sh` for shipped files.

## Update or remove

From the repository, update with:

```sh
git pull --ff-only
```

If you still use `domains/`, move its contents into `helpers/`. Open a new shell
after updating. Personal helpers are ignored by Git; keep your own backup or
version history for them.

To uninstall, remove Vitcsh's marked block from your startup file, preserve
your `helpers/` directory, then delete the installation. Restart your shell.

## License

[MIT](LICENSE).
