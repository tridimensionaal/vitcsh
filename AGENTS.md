# Working on Vitcsh

Vitcsh's main workflow is creating personal shell helpers in `domains/`.
When asked to write a helper, create ordinary files whose behavior the user can
review directly. Favor small, explicit implementations over new settings,
shared abstractions, or changes to the loader. The README explains using the
project without agent-specific framing; keep authoring instructions here.

`setup.sh` installs a source line; `setup/init` sources aliases/functions and
links scripts into `bin/`. Zsh is the main target; keep Bash support where simple.

- `example-domains/`: versioned helpers and domain documentation.
- `domains/`: ignored personal helpers in this repository; do not change these
  unless requested. Keep this location fixed rather than adding configuration.
- `setup/`: loader and built-in shell functions. `bin/` is generated.
  Keep startup-only paths local and pass them explicitly between loader functions.
- `templates/`: the standalone Bash starter. This `AGENTS.md` also defines
  personal helper conventions. Keep `_vitcsh_` reserved for loader internals.

Examples load before personal domains; domains and files load in byte-sorted
order. Later definitions or links of the same kind take precedence. Keep helper
names unique across domains and avoid alias/function name collisions.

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
- When handing over a helper, summarize its file paths, dependencies, side
  effects, and verification so the user can review the change.
- Do not add tests, testing frameworks, branches, worktrees, hooks, or CI
  workflows unless explicitly requested. Verify changed behavior with small,
  safe manual commands; do not alter the user's startup files for verification.
