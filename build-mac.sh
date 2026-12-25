#!/usr/bin/env bash
#
# Terminal entry point for the macOS build, like build-linux.sh: asks
# Release or Debug and the release version (unless given), then runs
# scripts/build-mac.sh - see scripts/build-mac.sh --help.
#
#   ./build-mac.sh                       # asks
#   LARPGRAM_BUILD=0.1.3 ./build-mac.sh --release
#
# A live progress page runs on http://<this-mac>:8090 while it builds
# (--no-monitor to skip it).
#
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

CONFIGURATION=""
PASS=()
for arg in "$@"; do
    case "$arg" in
        --debug) CONFIGURATION="Debug" ;;
        --release) CONFIGURATION="Release" ;;
        *) PASS+=("$arg") ;;
    esac
done

if [ -z "$CONFIGURATION" ]; then
    echo "LarpGram Desktop build (macOS)"
    echo "Repo: $ROOT"
    echo ""
    while [ -z "$CONFIGURATION" ]; do
        read -r -p "Build type: [R]elease or [D]ebug [R]: " answer
        case "$(echo "$answer" | tr '[:upper:]' '[:lower:]')" in
            ""|r|release) CONFIGURATION="Release" ;;
            d|debug) CONFIGURATION="Debug" ;;
            *) echo "  Please enter R or D." ;;
        esac
    done
fi

# LARPGRAM_BUILD is the release version this build ships under -- major.minor.patch
# as in tag vMAJOR.MINOR.PATCH. Skip the prompt when it's already in the environment.
if [ -z "${LARPGRAM_BUILD:-}" ]; then
    while :; do
        read -r -p "Release version for this build (major.minor.patch as in tag vMAJOR.MINOR.PATCH; blank = local dev build) [0.0.0]: " answer
        answer="${answer:-0.0.0}"
        if [[ "$answer" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
            LARPGRAM_BUILD="$answer"
            break
        fi
        echo "  Enter major.minor.patch (for example 0.1.3), or leave blank for a local dev build."
    done
fi
export LARPGRAM_BUILD

ARGS=("--$(echo "$CONFIGURATION" | tr '[:upper:]' '[:lower:]')")
exec "$ROOT/scripts/build-mac.sh" "${ARGS[@]}" ${PASS[@]+"${PASS[@]}"}
