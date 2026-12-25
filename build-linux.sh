#!/usr/bin/env bash
#
# Double-clickable / terminal entry point for the Linux build, mirroring
# build-windows.bat: asks Release or Debug (unless passed explicitly) and
# builds. No menus, no server patching - see docs/building-linux.md for that.
#
# Pass --docker for a portable build (runs on any Linux, not just this
# machine) via the Rocky Linux 8 Docker image - see scripts/build-linux.sh
# --help for details. Without it, builds natively against this machine's
# system libraries (fast, but not portable to other distros).
#
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

CONFIGURATION=""
USE_DOCKER=0
for arg in "$@"; do
    case "$arg" in
        --debug) CONFIGURATION="Debug" ;;
        --release) CONFIGURATION="Release" ;;
        --docker) USE_DOCKER=1 ;;
        --no-monitor) export LARPGRAM_BUILD_MONITOR=0 ;;
    esac
done

if [ -z "$CONFIGURATION" ]; then
    echo "LarpGram Desktop build"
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
# as in tag vMAJOR.MINOR.PATCH, compared against GitHub release tags by the
# client's own updater (see docs/updates.md) and shown in the About box next to
# the version. Skip the prompt when it's already set in the environment, so
# `LARPGRAM_BUILD=0.1.3 ./build-linux.sh` still works untouched for scripted use.
if [ -z "${LARPGRAM_BUILD:-}" ]; then
    while :; do
        read -r -p "Release version for this build (major.minor.patch as in tag vMAJOR.MINOR.PATCH; blank = local dev build, no self-update) [0.0.0]: " answer
        answer="${answer:-0.0.0}"
        if [[ "$answer" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
            LARPGRAM_BUILD="$answer"
            break
        fi
        echo "  Enter major.minor.patch (for example 0.1.3), or leave blank for a local dev build."
    done
fi
export LARPGRAM_BUILD
if [ "$LARPGRAM_BUILD" = "0.0.0" ]; then
    echo "Release version: 0.0.0 (local dev build - self-update stays off)"
else
    echo "Release version: $LARPGRAM_BUILD (must match tag v$LARPGRAM_BUILD once this is published)"
fi

ARGS=("--$(echo "$CONFIGURATION" | tr '[:upper:]' '[:lower:]')")
if [ "$USE_DOCKER" -eq 1 ]; then ARGS+=(--docker); fi

exec "$ROOT/scripts/build-linux.sh" "${ARGS[@]}"
