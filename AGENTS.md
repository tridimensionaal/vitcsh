# Working on Shellbox

Shellbox organizes personal shell helpers into domains. `setup.sh` installs a
source line; `setup/init` sources aliases/functions and links scripts into
`bin/`. Zsh is the main target; keep Bash support where it stays simple.

- `example-domains/`: versioned helpers and domain documentation.
- `domains/`: ignored personal helpers; do not change these unless requested.
- `SHELLBOX_DOMAINS_DIR`: optional absolute personal-root override. Keep setup,
  loading, and listing consistent with it; never migrate personal files silently.
  Preserve the configured value; keep resolved paths and defaults internal.
- `setup/`: loader and built-in shell functions. `bin/` is generated.
- `templates/`: the standalone Bash starter and a copyable personal-workspace
  `AGENTS.md`. Keep the loader's `_shellbox_` prefix reserved for internals.

## Choose the smallest appropriate helper

- **Alias** (`DOMAIN/aliases`): a fixed command shortcut, without argument
  handling or control flow. Example: `alias gs='git status'`.
- **Function** (`DOMAIN/functions/NAME`): must affect the calling shell
  (`cd`, environment activation, jobs), needs unexported shell state such as
  history, or is a tiny argument-forwarding wrapper. Examples: `pj`, `vrun`,
  `gl`. The file is sourced and defines the function matching its filename.
- **Script** (`DOMAIN/scripts/NAME`): independent work, especially commands
  with validation, options, pipelines, or several steps. Examples:
  `port-owner`, `mv-lst-file`. Filenames become commands; omit `.sh` here.

## Script format

- For standalone shell scripts, use `#!/usr/bin/env bash`, then
  `set -euo pipefail`. Scripts using other interpreters remain ordinary
  executables; these shell conventions do not lint their contents.
- Use four spaces and `name() {` function declarations. Keep declarations
  together; put work in `main()` and finish with `main "$@"`.
- `print_usage()` prints help to stdout. Handle `-h` and `--help` before
  dependencies or side effects. Errors go to stderr: status 2 for invalid
  arguments, 1 for runtime failures, 127 for missing commands; preserve a
  subprocess's failure status when passing it through.
- Keep argument parsing as an explicit `case` in `main`, or in `parse_args`
  when it improves readability. Check values before reading `$2` or shifting.
- Add helpers such as `die` only when they remove real repetition. A script
  does not need a logging layer, a separate parser, or an error wrapper.
- Use `local` for function variables, quote expansions, use arrays for command
  arguments, and check expected failures explicitly. Do not use `eval`.
- Scripts run directly and through symlinks in `bin/`. Keep them standalone;
  do not make ordinary commands depend on the loader or a shared CLI library.
- Set executable permissions at creation time. Startup must not change them.
  `bin/` is reserved for generated symlinks, never personal source files.
- Domain function/alias files must not enable global strict mode, call `exit`,
  or run the helper at load time. Use a Zsh shebang for Zsh-only functions.
  Keep compatible functions usable from both shells. Use `if` for optional
  initialization: sourced-file failures are reported while other files load.

`templates/script` is the core Bash starter. Reuse happens when copying the file,
so each command stays readable on its own, without runtime library lookup or
parser generation. A few explicit lines are preferable to another abstraction.

References: [Google's shell guide](https://google.github.io/styleguide/shellguide.html)
for the function layout, [bash3boilerplate](https://github.com/kvz/bash3boilerplate)
for copyable templates, and [sub](https://github.com/qrush/sub) for ordinary
executables discovered by location. [Argbash](https://argbash.dev/) was considered;
small handwritten `case` statements suit this project better.

## Keep changes simple

- Preserve the ordinary-file domain layout and the small loader. Prefer plain
  shell code to frameworks, manifests, generated parsers, or new runtime
  dependencies.
- Update the relevant domain README when a command or requirement changes.
- Core currently targets Linux/GNU tools with Zsh as the primary shell. Keep
  Bash support where simple; do not imply macOS support from Zsh syntax alone.
- For shell changes, run `./check.sh`; pass file paths to include ignored custom
  helpers. It performs static checks and never executes the checked scripts.
  After installer changes, run the existing `./test-setup.sh`, which uses
  temporary home directories. The Linux CI workflow runs both commands with
  fixed linter versions; personal helpers are not part of upstream CI.
- Do not add tests, testing frameworks, branches, worktrees, hooks, or CI
  workflows unless explicitly requested. Verify changed behavior with small,
  safe manual commands; do not alter the user's startup files for verification.
