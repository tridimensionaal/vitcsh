# Working on Vitcsh

Vitcsh's main workflow is creating personal shell helpers in `helpers/`.
When asked to write a helper, create ordinary files whose behavior the user can
review directly. Favor small, explicit implementations over new settings,
shared abstractions, or changes to the loader. The README explains using the
project without agent-specific framing; keep authoring instructions here.

`setup.sh` installs a source line; `setup/init` sources aliases/functions and
links scripts into `bin/`. Zsh is the main target; keep Bash support where simple.

- `example-helpers/`: versioned helpers and their documentation.
- `helpers/`: ignored personal helpers in this repository; do not change these
  unless requested. Keep this location fixed rather than adding configuration.
- `setup/`: loader and built-in shell functions. `bin/` is generated.
  Keep startup-only paths local and pass them explicitly between loader functions.
- `templates/`: the standalone Bash starter. This `AGENTS.md` also defines
  personal helper conventions. Keep `_vitcsh_` reserved for loader internals.

Examples load before personal helpers; folders and files load in byte-sorted
order. Later definitions or links of the same kind take precedence. Keep helper
names unique across folders and avoid alias/function name collisions.

## Create or update a helper

1. Look for an existing helper and related examples first. `helpers/` is
   Git-ignored; when it exists, list its files with
   `rg --files --hidden --no-ignore -g '!.git' helpers/`.
2. Choose the form below and read its linked example. For Bash scripts, copy
   [templates/script](templates/script) and adapt it to the requested command.
3. Keep changes scoped to the requested helper and relevant documentation.
4. Check every changed helper by explicit path, for example
   `./check.sh helpers/files/scripts/my-command`. The no-argument check skips
   ignored personal helpers. Report missing tools or partial verification.
5. Read back the changed files; ignored helpers do not appear in `git diff`.
   Summarize their paths, dependencies, side effects, and verification.

## Choose the smallest appropriate helper

- **Alias** (`helpers/GROUP/aliases`): a fixed command shortcut, without argument
  handling or control flow. Example: [Git aliases](example-helpers/git/aliases).
- **Function** (`helpers/GROUP/functions/COMMAND`): must affect the calling shell
  (`cd`, environment activation, jobs), needs unexported shell state such as
  history, or is a tiny argument-forwarding wrapper. The file is sourced and
  defines the function matching its filename. Example:
  [pj](example-helpers/navigation/functions/pj), which changes directory.
- **Script** (`helpers/GROUP/scripts/COMMAND`): independent work, especially
  commands with validation, options, pipelines, or several steps. Example:
  [port-owner](example-helpers/processes/scripts/port-owner).
  Filenames become commands; omit `.sh` here.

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
- Sourced function/alias files must not enable global strict mode, call `exit`,
  or run the helper at load time. Use a Zsh shebang for Zsh-only functions.
  Keep compatible functions usable from both shells. Use `if` for optional
  initialization: sourced-file failures are reported while other files load.

`templates/script` is the core Bash starter. Reuse happens when copying the file,
so each command stays readable on its own, without runtime library lookup or
parser generation. A few explicit lines are preferable to another abstraction.

## Keep changes simple

- Preserve the ordinary-file helper layout and the small loader. Prefer plain
  shell code to frameworks, manifests, generated parsers, or new runtime
  dependencies.
- Update the relevant folder's README when a command or requirement changes.
- Core currently targets Linux/GNU tools with Zsh as the primary shell. Keep
  Bash support where simple; do not imply macOS support from Zsh syntax alone.
- For core shell changes, run `./check.sh`. It performs static checks without
  executing helpers. Use explicit paths for personal helpers as described above.
  After installer changes, run the existing `./test-setup.sh`, which uses
  temporary home directories. The Linux CI workflow runs both commands with
  fixed linter versions; personal helpers are not part of upstream CI.
- Do not add tests, testing frameworks, branches, worktrees, hooks, or CI
  workflows unless explicitly requested. Verify changed behavior with small,
  safe manual commands; do not alter the user's startup files for verification.
