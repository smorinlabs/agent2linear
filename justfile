# Project shortcuts for local development.

alias link-local := install-symlink
alias unlink-local := uninstall-symlink

@default:
    just --list --unsorted

build:
    npm run build:task

dev:
    npm run dev:task

typecheck:
    npx tsc --noEmit

lint:
    npx eslint src --ext .ts,.tsx

test:
    npx vitest run

e2e-cli:
    node tests/scripts/run-e2e-cli.mjs

# Run all CI checks locally (typecheck, lint, test, build, e2e-cli)
check: typecheck lint test build e2e-cli

# Run local CI parity checks for the current OS (override via LOCAL_CI_OS_OVERRIDE=Linux|Darwin; pass --dry-run to preview)
[group('workflow')]
[positional-arguments]
ci-local *args:
    #!/usr/bin/env bash
    set -euo pipefail
    dry_run=0
    for arg in "$@"; do
        case "$arg" in
            --dry-run) dry_run=1 ;;
            *) echo "Unknown option for ci-local: $arg (supported: --dry-run)" >&2; exit 2 ;;
        esac
    done
    raw_os="${LOCAL_CI_OS_OVERRIDE:-$(uname -s)}"
    case "$raw_os" in
        Darwin|darwin|macOS|macos) target_os="macos" ;;
        Linux|linux)               target_os="linux" ;;
        *) echo "Unsupported OS for ci-local: ${raw_os}" >&2; exit 1 ;;
    esac
    echo "[ci-local] target_os=${target_os} (portable suite)"
    if [ "$dry_run" -eq 1 ]; then
        echo "[ci-local] dry-run:"
        echo "  - just typecheck"
        echo "  - just lint"
        echo "  - just test"
        echo "  - just build"
        echo "  - just e2e-cli"
        exit 0
    fi
    command -v node >/dev/null 2>&1 || { echo "missing required tool: node (>=22)" >&2; exit 1; }
    command -v npm >/dev/null 2>&1 || { echo "missing required tool: npm" >&2; exit 1; }
    if [ ! -d node_modules ]; then
        echo "missing node_modules — install dependencies with: npm ci --no-audit --no-fund" >&2
        exit 1
    fi
    just check

install-symlink: build
    npm link

uninstall-symlink:
    npm unlink -g agent2linear
