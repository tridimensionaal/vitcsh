# Shellbox

Shellbox organizes personal shell helpers into domains: folders containing
related aliases, functions, and scripts. Keep your helpers in `domains/`:

```text
domains/
└── git/
    ├── aliases
    ├── functions/
    │   └── gd
    └── scripts/
        └── gh-init
```

Shellbox sources aliases and functions into your shell and links executable
scripts into `bin/`, which it adds to `PATH`. Edit the files in `domains/`;
`bin/` is generated.

## Setup

Shellbox targets Linux with GNU utilities. Zsh is the primary shell; the
installer uses Bash.

```sh
git clone https://github.com/tridimensionaal/shellbox.git "$HOME/.shellbox"
cd "$HOME/.shellbox"
./setup.sh
```

Setup creates `domains/` and adds the loader to your shell's startup file. Open
a new shell afterward. Use `./setup.sh --shell bash` for Bash, or
`./setup.sh --help` for all options.

## Add helpers

Create a folder under `domains/` for each group of related helpers. Add only
the files you need. Helper names are global, so keep them unique across domains.

Put fixed command shortcuts in `domains/git/aliases`:

```sh
alias gs='git status'
```

Use a function when a helper needs the calling shell, such as changing its
directory or environment, or for a tiny argument-forwarding wrapper.
For example, `domains/git/functions/gd`:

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
mkdir -p domains/files/scripts
cp templates/script domains/files/scripts/my-command
chmod +x domains/files/scripts/my-command
```

Edit the copied file's help and body. Its filename becomes the command name;
scripts need a shebang and executable permission.

Open a new shell after adding, removing, or renaming helpers. Re-sourcing
refreshes script links but leaves old aliases and functions defined.
Run `shellbox-list` to list helpers from the loaded domains.

## Examples

`example-domains/` contains the author's own helpers. Copy selected files into
`domains/` and review their requirements in the
[example documentation](example-domains/README.md).

To load the entire bundled collection alongside your helpers:

```sh
./setup.sh --with-examples
```

Examples load first, followed by your domains. Run `./setup.sh` again to return
to personal helpers only.

## Check files

`check.sh` checks shell syntax, formatting, and basic file conventions without
executing helpers. It requires Bash, Zsh, Git, awk, ShellCheck, and shfmt:

```sh
./check.sh
./check.sh domains/files/scripts/my-command
```

The default checks repository files. `domains/` is Git-ignored, so pass your
helper paths explicitly. [CI](.github/workflows/ci.yml) runs `check.sh` and
the existing installer checks in `test-setup.sh` for shipped files.

## Update or remove

From the repository, update with:

```sh
git pull --ff-only
```

Open a new shell afterward. Personal helpers in `domains/` are ignored by Git;
keep your own backup or version history for them.

To uninstall, remove Shellbox's marked block from your startup file, preserve
your `domains/` directory, then delete the installation. Restart your shell.

## License

[MIT](LICENSE).
