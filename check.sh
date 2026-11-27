#!/usr/bin/env bash

set -euo pipefail

print_usage() {
    cat <<'EOF'
usage: check.sh [--] [FILE ...]

Check shell syntax, formatting, lint, and Shellbox file structure.
With no files, check tracked and unignored new shell files in this repository.
Pass paths explicitly to check ignored personal helpers in domains/.
Scripts using other interpreters are skipped.

Requires Git, Bash, Zsh, awk, ShellCheck, and shfmt. Does not execute helpers.
EOF
}

check_structure() {
    local file=$1 role=$2

    awk -v role="$role" -v name="${file##*/}" '
        function report(message) {
            printf "%s: %s\n", FILENAME, message > "/dev/stderr"
            failed = 1
        }
        $0 == "set -euo pipefail" { strict = 1 }
        $0 == "print_usage() {" { usage = 1 }
        $0 == "main() {" { entry = 1 }
        $0 == name "() {" { named_function = 1 }
        /[^[:space:]]/ && !/^[[:space:]]*#/ { last = $0 }
        END {
            if (role == "script") {
                if (!strict) report("missing set -euo pipefail")
                if (!usage) report("missing print_usage()")
                if (!entry) report("missing main()")
                if (last != "main \"$@\"") report("last code line must be main \"$@\"")
            } else if (role == "function") {
                if (!named_function) report("expected function " name "()")
            }
            if (role != "script" && strict) report("do not set global strict mode in sourced files")
            exit failed
        }
    ' "$file"
}

check_file() {
    local file=$1 first='' role=script language=bash result=0
    local repo_root=$2 directory layout_path
    local shell_shebang='^#!.*[/[:space:]](sh|bash|zsh|dash|ksh|mksh|fish)([[:space:]]|$)'

    directory=$(cd -- "$(dirname -- "$file")" && pwd -P) || return 1
    layout_path="$directory/${file##*/}"
    if [[ "$layout_path" == "$repo_root/"* ]]; then
        layout_path="/${layout_path#"$repo_root/"}"
    else
        # Outside the repo, only the immediate parent supplies a helper role.
        layout_path="/${directory##*/}/${file##*/}"
    fi

    IFS= read -r first <"$file" || true
    case "$layout_path" in
    */functions/*) role=function ;;
    */aliases) role=aliases ;;
    /setup/init) role=sourced ;;
    # The existing setup verification script is not a user-facing command.
    /test-setup.sh) role=legacy ;;
    */scripts/* | *.sh) ;;
    *)
        [[ "$first" =~ $shell_shebang ]] || return 0
        ;;
    esac

    # The loader also accepts Python and other non-shell executables.
    if [[ "$role" == script && "$first" == '#!'* && ! "$first" =~ $shell_shebang ]]; then
        return 0
    fi

    case "$first" in
    '#!/usr/bin/env bash') ;;
    '#!/usr/bin/env zsh') language=zsh ;;
    *)
        if [[ "$role" != aliases || "$first" == '#!'* ]]; then
            printf '%s: expected #!/usr/bin/env bash (or zsh for sourced files)\n' "$file" >&2
            return 1
        fi
        ;;
    esac

    if [[ "$role" == script && ("$language" != bash || ! -x "$file") ]]; then
        printf '%s: scripts must be executable Bash files\n' "$file" >&2
        result=1
    fi
    if [[ "$role" != legacy ]]; then
        check_structure "$file" "$role" || result=1
    fi

    if [[ "$language" == bash ]]; then
        bash -n -- "$file" || result=1
        SHELLCHECK_OPTS='' shellcheck --norc --shell=bash "$file" || result=1
        shfmt -ln bash -i 4 -d "$file" || result=1
    fi
    # Bash-shebang sourced helpers must also parse in the primary shell, Zsh.
    if [[ "$language" == zsh || "$role" == function || "$role" == aliases || "$role" == sourced ]]; then
        zsh -fn -- "$file" || result=1
    fi
    return "$result"
}

main() {
    local tool file repo_root result=0
    local -a files=("$@")

    case "${1:-}" in
    -h | --help)
        print_usage
        return 0
        ;;
    --)
        shift
        files=("$@")
        ;;
    -*)
        printf 'check.sh: unknown option: %s\n' "$1" >&2
        return 2
        ;;
    esac

    for tool in git bash zsh awk shellcheck shfmt; do
        if ! command -v "$tool" >/dev/null 2>&1; then
            printf 'check.sh: %s not found in PATH\n' "$tool" >&2
            result=127
        fi
    done
    ((result == 0)) || return "$result"
    export LC_ALL=C NO_COLOR=1

    repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
    if (($# == 0)); then
        cd -- "$repo_root"
        git rev-parse --is-inside-work-tree >/dev/null
        mapfile -d '' -t files < <(git ls-files --cached --others --exclude-standard -z)
        # Propagate a failure in the Git process substitution as well.
        wait "$!"
    fi

    for file in "${files[@]}"; do
        [[ "$file" != -* ]] || file="./$file"
        # Deleted tracked files can still appear in git ls-files.
        if [[ ! -f "$file" ]]; then
            if (($# > 0)); then
                printf 'check.sh: file not found: %s\n' "$file" >&2
                result=1
            fi
            continue
        fi
        check_file "$file" "$repo_root" || result=1
    done
    if ((result == 0)); then
        printf 'Shell checks passed.\n'
    fi
    return "$result"
}

main "$@"
