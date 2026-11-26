# Shell conventions: choices and references

Shellbox should stay understandable by opening a file. The loader discovers
ordinary aliases, functions, and scripts; creating a helper should not require
registration, a build step, or knowledge of a shell framework.

## What other projects do

| Reference | Useful idea | Shellbox's choice |
| --- | --- | --- |
| [Google Shell Style Guide](https://google.github.io/styleguide/shellguide.html) | Group function declarations, use a final `main "$@"`, and send errors to stderr. | Keep that shape, with the repo's existing four-space indentation. |
| [bash3boilerplate](https://github.com/kvz/bash3boilerplate) | Start from a standalone template and delete unused parts. | Provide a much smaller starter through the existing `touch-f` command. |
| [sub](https://github.com/qrush/sub) | Commands are ordinary executables discovered by their location and names; help can be extracted from comments. | Keep discovery by layout. Use a visible help function instead of parsing a script's own comments. |
| [Argbash](https://argbash.dev/) | Generate self-contained Bash argument parsers. | Keep small `case` statements handwritten; a generator and its input format would add more than they save here. |
| [ShellCheck](https://github.com/koalaman/shellcheck) and [shfmt](https://github.com/mvdan/sh) | Use established shell analysis and formatting tools. | Combine them with native syntax checks and a small set of repository-specific structure checks. |
| [AGENTS.md](https://agents.md/) and [Claude Code's instruction docs](https://code.claude.com/docs/en/memory#share-one-file-with-other-coding-tools) | Keep project instructions in a predictable Markdown file; Claude supports importing shared instructions. | One `AGENTS.md`, with a one-line `CLAUDE.md` import for compatibility. |

These are design references, not dependencies or copied implementations.

## Reduce boilerplate at creation time

Three approaches fit Bash: copy a template, source shared functions at runtime,
or generate a parser. A shared library saves repeated text but gives every
command a runtime dependency, path resolution through symlinks, and another
file to inspect. A parser generator adds a second language and regeneration.

The chosen approach is a small standalone template in `touch-f`. There is no
new generator command, library, or template lookup path. New scripts contain
their complete implementation and can be copied or run outside Shellbox.

```sh
touch-f domains/files/scripts/my-command
# Without the example domains loaded:
./example-domains/files/scripts/touch-f domains/files/scripts/my-command
```

Create the parent directory first. The starter has strict mode,
`print_usage()`, an explicit option `case`, and `main "$@"`. Edit its description
and body. Add options and positional arguments only as needed. `touch-f` also
uses the starter for `.sh` files, preserving its Python/Markdown/empty-file
behavior for other extensions.

`print_usage()` only prints help; the caller controls redirection and status.
This removes the repeated optional-message, grouping, and output-fd logic.
Use an inline `printf ... >&2` for a one-off error. Add `die`, `usage_error`, or
`parse_args` only when a command has enough repetition to justify it. Bash
cannot eliminate all repetition without moving behavior elsewhere; a few
obvious lines are a good trade here.

## Check the conventions

Install development tools using your package manager, for example:

```sh
sudo pacman -S shellcheck shfmt  # Arch Linux; Bash, Zsh, Git, and awk also required
./check.sh
./check.sh domains/files/scripts/my-command
```

Reference versions: ShellCheck 0.11.0 and shfmt 3.14.1. Use the same versions
when comparing diagnostics or formatting across machines. They are development
tools; loading Shellbox and running helpers does not require them.

The checker reads tracked files and unignored new files through Git. It includes
extensionless helpers, skips ignored personal domains and generated `bin/`,
and accepts explicit file paths to check personal helpers. It fails if a
required tool is missing. It never runs or sources a helper, including for
`--help`.

- Bash files: `bash -n`, ShellCheck, and `shfmt -ln bash -i 4 -d`.
- Sourced Bash files: also `zsh -n`. Zsh-only functions: `zsh -n`, without
  pretending ShellCheck supports Zsh.
- Standalone commands: Bash shebang, executable permission, strict mode,
  `print_usage()`, `main()`, and the final `main "$@"` call.
- Function files: a function matching the filename. Sourced files: no global
  `set -euo pipefail`. Alias files may omit the shebang.

Structure checks look for these literal conventions, not arbitrary equivalent
Bash syntax. They are a guard against format drift, not a Bash parser or proof
of behavior. Parser ordering, exit statuses, quoting semantics, and whether a
helper belongs in an alias, function, or script still need human review.
`test-setup.sh` is an existing verification utility: it gets syntax, lint, and
format checks, without imposing a user-facing CLI on it. No tests, hooks, or
CI workflows are added by this setup.

To format a Bash file after a reported difference:

```sh
shfmt -ln bash -i 4 -w path/to/file
```
