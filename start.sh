#!/usr/bin/env bash
set -e

# ═══════════════════════════════════════════════════════════════════════
#  Affinity — Installation Script
#  Installs affinity-code-viewer via pip (PyPI or local source)
# ═══════════════════════════════════════════════════════════════════════

print_affinity_banner() {
    cat <<'BANNER'
╭────────────────────────────────────────────────────────────────────╮
│  █████╗  ███████╗ ███████╗ ██╗ ███╗   ██╗ ██╗ ████████╗ ██╗   ██╗  │
│ ██╔══██╗ ██╔════╝ ██╔════╝ ██║ ████╗  ██║ ██║ ╚══██╔══╝ ╚██╗ ██╔╝  │
│ ███████║ █████╗   █████╗   ██║ ██╔██╗ ██║ ██║    ██║     ╚████╔╝   │
│ ██╔══██║ ██╔══╝   ██╔══╝   ██║ ██║╚██╗██║ ██║    ██║      ╚██╔╝    │
│ ██║  ██║ ██║      ██║      ██║ ██║ ╚████║ ██║    ██║       ██║     │
│ ╚═╝  ╚═╝ ╚═╝      ╚═╝      ╚═╝ ╚═╝  ╚═══╝ ╚═╝    ╚═╝       ╚═╝     │
╰────────────────────────────────────────────────────────────────────╯
BANNER
    printf "\n"
    printf "                    Affinity CLI\n"
    printf "           Premium Terminal Code Viewer\n\n"
}

print_affinity_banner

# ─── Detect Python ────────────────────────────────────────────────────
PYTHON="${PYTHON:-python3}"
if ! command -v "$PYTHON" &>/dev/null; then
    PYTHON="python"
    if ! command -v "$PYTHON" &>/dev/null; then
        echo "✗ Python 3 is required but not found."
        echo "  Install it from https://python.org and re-run this script."
        exit 1
    fi
fi

PY_VERSION=$("$PYTHON" -c 'import sys; print(f"{sys.version_info[0]}.{sys.version_info[1]}")')
echo "✓ Found Python $PY_VERSION"

# ─── Decide: PyPI or local source ─────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -f "$SCRIPT_DIR/pyproject.toml" ]; then
    INSTALL_MODE="local"
    echo "✓ Detected local source at: $SCRIPT_DIR"
else
    INSTALL_MODE="pypi"
    echo "✓ Will install from PyPI"
fi

# ─── Detect pip extras ────────────────────────────────────────────────
PIP_EXTRA_ARGS=""
# Some systems (Debian 12+, Ubuntu 23.04+) require --break-system-packages
# We detect this by checking if the flag is accepted by pip
if "$PYTHON" -m pip install --help 2>/dev/null | grep -q -- '--break-system-packages'; then
    PIP_EXTRA_ARGS="--break-system-packages"
    echo "✓ Using --break-system-packages (system pip detected)"
fi

# ─── Upgrade pip ──────────────────────────────────────────────────────
if "$PYTHON" -m pip --version &>/dev/null; then
    echo ""
    echo "▸ Upgrading pip..."
    "$PYTHON" -m pip install --upgrade pip --user $PIP_EXTRA_ARGS --quiet || true
else
    echo "✗ pip is not installed for $PYTHON."
    echo "  On Debian/Ubuntu: sudo apt install python3-pip"
    echo "  On Fedora:        sudo dnf install python3-pip"
    echo "  On Arch:          sudo pacman -S python-pip"
    exit 1
fi

# ─── Install Affinity ─────────────────────────────────────────────────
echo ""
if [ "$INSTALL_MODE" = "local" ]; then
    echo "▸ Installing Affinity from local source..."
    "$PYTHON" -m pip install --upgrade "$SCRIPT_DIR" --user $PIP_EXTRA_ARGS
else
    echo "▸ Installing Affinity from PyPI..."
    "$PYTHON" -m pip install --upgrade affinity-code-viewer --user $PIP_EXTRA_ARGS
fi

# ─── Ensure ~/.local/bin is in PATH ───────────────────────────────────
LOCAL_BIN="$HOME/.local/bin"
PATH_UPDATED=false

case ":$PATH:" in
    *":$LOCAL_BIN:") ;;
    *)
        echo ""
        echo "⚠  $LOCAL_BIN is not in your PATH."
        echo "   Adding it to your shell profile..."

        for RC in "$HOME/.bashrc" "$HOME/.zshrc" "$HOME/.profile"; do
            if [ -f "$RC" ]; then
                if ! grep -q "$LOCAL_BIN" "$RC" 2>/dev/null; then
                    echo "export PATH=\"$LOCAL_BIN:\$PATH\"" >> "$RC"
                    echo "   ✓ Updated $RC"
                fi
            fi
        done

        export PATH="$LOCAL_BIN:$PATH"
        PATH_UPDATED=true
        ;;
esac

# ─── Verify installation ──────────────────────────────────────────────
echo ""
echo "▸ Verifying installation..."
if command -v affinity &>/dev/null; then
    AFFINITY_VER=$(affinity --version 2>/dev/null || echo "unknown")
    echo "   ✓ affinity $AFFINITY_VER installed"
else
    echo "   ⚠  'affinity' command not found in PATH yet."
    if [ "$PATH_UPDATED" = true ]; then
        echo "      Run: source ~/.bashrc   (or restart your terminal)"
    fi
fi

# ─── Done ─────────────────────────────────────────────────────────────
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  ✓  Installation complete!"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "Quick start:"
echo "    affinity main.py                     # View a file"
echo "    affinity src/                        # Browse a directory"
echo "    affinity main.py --theme dracula     # Use Dracula theme"
echo "    affinity --help                      # Show all options"
echo ""
echo "Built with ❤ for developers everywhere."
echo ""
