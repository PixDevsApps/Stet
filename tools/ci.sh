#!/usr/bin/env bash
# Usage: tools/ci.sh [--ui]. --ui adds a headless smoke run of the app and the self-test
# scripts in tests/selftest/ (except preview* and perf-*), on Broadway display
# $STET_CI_DISPLAY (default 9).
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

ui=false
for arg in "$@"; do
    case $arg in
        --ui) ui=true ;;
        *)
            echo "usage: tools/ci.sh [--ui]" >&2
            exit 2
            ;;
    esac
done
display=${STET_CI_DISPLAY:-9}

cargo fmt --all --check
# The Flatpak's crate list must match Cargo.lock (ADR-019).
python3 -I tools/flatpak-cargo-sources.py --check
# Every relative link in the Markdown files resolves.
python3 -I tools/check-links.py
# The bundled language definitions follow GtkSourceView's schema (both tools come with it on Arch).
schema=/usr/share/gtksourceview-5/language-specs/language2.rng
if command -v xmllint >/dev/null && [[ -f $schema ]]; then
    xmllint --noout --relaxng "$schema" app/resources/language-specs/*.lang
fi
cargo clippy --workspace --all-targets --locked -- -D warnings
# Without the self-test harness (ADR-020), as the packages build it: nothing else may need it.
cargo clippy -p stet --no-default-features --all-targets --locked -- -D warnings
cargo test --workspace --locked
cargo test -p stet --no-default-features --locked
RUSTDOCFLAGS='-D warnings' cargo doc --workspace --no-deps --locked --quiet
# The dependency policy in deny.toml (licenses, RustSec advisories, sources), when cargo-deny is
# installed; the CI workflow always runs it.
if command -v cargo-deny >/dev/null; then
    cargo deny --locked check
fi
cargo build --workspace --locked

if $ui; then
    mkdir -p .local
    log=.local/ci-smoke.log
    # Scratch state and cache, so the smoke run never reads or writes the user's session.
    smoke=$(mktemp -d)
    trap 'rm -rf -- "$smoke"' EXIT
    tools/headless.sh "$display" env STET_EXIT_AFTER_MS=1500 XDG_STATE_HOME="$smoke/state" \
        XDG_CACHE_HOME="$smoke/cache" target/debug/stet 2>&1 | tee "$log"
    if ! grep -q 'first-frame' "$log"; then
        echo "smoke test: the app never logged first-frame; see $log" >&2
        exit 1
    fi
    for script in tests/selftest/*.stet-test; do
        name=$(basename -- "$script" .stet-test)
        # The preview scripts need Omarchy's themes and write screenshots. The perf-* scripts
        # need large fixtures or ~/Projects and take minutes, and perf-typing-control is meant
        # to fail (it shows the stall ADR-014 avoids); run them by hand.
        [[ $name == preview* || $name == perf-* ]] && continue
        log=.local/selftest-$name.log
        # Twice headless.sh's limit: large.stet-test takes over four minutes on a busy machine.
        if ! STET_HEADLESS_TIMEOUT=${STET_HEADLESS_TIMEOUT:-600} \
            tools/headless.sh "$display" target/debug/stet --self-test "$script" >"$log" 2>&1; then
            grep -v '^ok ' "$log" >&2 || true
            echo "self-test $name failed; see $log" >&2
            exit 1
        fi
        echo "self-test $name: $(tail -n 1 "$log")"
    done
fi
