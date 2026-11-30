#!/usr/bin/env bash
# Install (or remove) a user-level application launcher for a Vizdial build.
# This lets a local `build/vizdial` binary be started from the app menu / an
# icon, with no sudo and no need for the binary to be on PATH.
set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
ROOT_DIR=$(cd -- "${SCRIPT_DIR}/.." && pwd)

BINARY="${ROOT_DIR}/build/vizdial"
MODE=install
DESKTOP_ICON=0

usage() {
    cat <<'EOF'
Usage: install-launcher.sh [options]

Installs a launcher for Vizdial into ~/.local/share (XDG_DATA_HOME is honored),
pointing at a locally built binary. No root privileges required.

Options:
  --binary PATH     Binary to launch (default: ./build/vizdial)
  --desktop-icon    Also place a clickable launcher on ~/Desktop
  --uninstall       Remove the launcher, icons and optional desktop icon
  -h, --help        Show this help

After installing, if the icon does not show up immediately, log out and back in
or restart your application launcher.
EOF
}

while (($#)); do
    case "$1" in
        --binary)
            (($# >= 2)) || { echo "install-launcher.sh: --binary needs a path" >&2; exit 2; }
            BINARY=$2
            shift 2
            ;;
        --desktop-icon)
            DESKTOP_ICON=1
            shift
            ;;
        --uninstall)
            MODE=uninstall
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "install-launcher.sh: unknown option: $1" >&2
            usage >&2
            exit 2
            ;;
    esac
done

DATA_HOME=${XDG_DATA_HOME:-${HOME}/.local/share}
APPS_DIR="${DATA_HOME}/applications"
ICON_ROOT="${DATA_HOME}/icons/hicolor"
DESKTOP_FILE="${APPS_DIR}/vizdial.desktop"
SVG_ICON="${ICON_ROOT}/scalable/apps/vizdial.svg"
PNG_ICON="${ICON_ROOT}/256x256/apps/vizdial.png"
DESKTOP_ICON_FILE="${HOME}/Desktop/vizdial.desktop"

refresh_caches() {
    if command -v update-desktop-database >/dev/null 2>&1; then
        update-desktop-database "${APPS_DIR}" >/dev/null 2>&1 || true
    fi
    if command -v gtk-update-icon-cache >/dev/null 2>&1; then
        gtk-update-icon-cache -f -t "${ICON_ROOT}" >/dev/null 2>&1 || true
    fi
}

# Desktop Entry Exec values need backslashes and quotes escaped, plus surrounding quotes.
quote_exec() {
    local escaped
    escaped=$(printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g')
    printf '"%s"' "${escaped}"
}

if [[ ${MODE} == uninstall ]]; then
    rm -f "${DESKTOP_FILE}" "${SVG_ICON}" "${PNG_ICON}" "${DESKTOP_ICON_FILE}"
    refresh_caches
    echo "Removed Vizdial launcher and icons from ${DATA_HOME}"
    exit 0
fi

if [[ ! -x ${BINARY} ]]; then
    echo "install-launcher.sh: binary not found or not executable: ${BINARY}" >&2
    echo "Build it first, e.g.: cmake -B build && cmake --build build -j\$(nproc)" >&2
    exit 1
fi

for resource in "${ROOT_DIR}/data/vizdial.svg" "${ROOT_DIR}/data/vizdial.png"; do
    if [[ ! -f ${resource} ]]; then
        echo "install-launcher.sh: missing resource: ${resource}" >&2
        exit 1
    fi
done

BINARY_DIR=$(cd -- "$(dirname -- "${BINARY}")" && pwd -P)
BINARY="${BINARY_DIR}/$(basename -- "${BINARY}")"
BIN_EXEC=$(quote_exec "${BINARY}")

mkdir -p "${APPS_DIR}" "${ICON_ROOT}/scalable/apps" "${ICON_ROOT}/256x256/apps"
cp -f "${ROOT_DIR}/data/vizdial.svg" "${SVG_ICON}"
cp -f "${ROOT_DIR}/data/vizdial.png" "${PNG_ICON}"

cat > "${DESKTOP_FILE}" <<EOF
[Desktop Entry]
Type=Application
Version=1.0
Name=Vizdial
GenericName=Audio Visualizer
Comment=Frosted radial 5-zone OpenGL audio visualizer (local build)
Exec=${BIN_EXEC}
# TryExec is a raw executable path (not shell-quoted like Exec) per Desktop Entry spec.
TryExec=${BINARY}
Icon=vizdial
Terminal=false
Categories=AudioVideo;Audio;Qt;
Keywords=audio;visualizer;spectrum;fft;pipewire;radial;
StartupNotify=true
StartupWMClass=vizdial
Actions=demo;fullscreen;

[Desktop Action demo]
Name=Launch Demo Spectrum
Exec=${BIN_EXEC} --demo

[Desktop Action fullscreen]
Name=Launch Fullscreen
Exec=${BIN_EXEC} --full
EOF
chmod 644 "${DESKTOP_FILE}"

if ((DESKTOP_ICON)); then
    if [[ -d ${HOME}/Desktop ]]; then
        cp -f "${DESKTOP_FILE}" "${DESKTOP_ICON_FILE}"
        chmod 755 "${DESKTOP_ICON_FILE}"
        echo "Desktop icon: ${DESKTOP_ICON_FILE}"
    else
        echo "install-launcher.sh: no ~/Desktop directory; skipped desktop icon" >&2
    fi
fi

refresh_caches

echo "Installed Vizdial launcher: ${DESKTOP_FILE}"
echo "  Exec: ${BINARY}"
echo "If the icon does not appear yet, restart your launcher or log out and back in."
