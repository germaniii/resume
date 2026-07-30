#!/usr/bin/env bash
set -euo pipefail

OS=$(uname -s)
RESUME_SRC="resume.tex"
RESUME_PDF="resume.pdf"
ENGINE="xelatex"

TEX_PATHS=(
    "/Library/TeX/texbin/xelatex"
    "/usr/local/texlive/*/bin/*/xelatex"
)

find_engine() {
    if command -v "$ENGINE" &>/dev/null; then
        return 0
    fi
    for p in "${TEX_PATHS[@]}"; do
        for f in $p; do
            if [ -x "$f" ]; then
                export PATH="$(dirname "$f"):$PATH"
                return 0
            fi
        done
    done
    return 1
}

if [ ! -f "$RESUME_SRC" ]; then
    echo "Error: $RESUME_SRC not found in the current directory." >&2
    exit 1
fi

if ! find_engine; then
    echo "$ENGINE is not installed."

    case "$OS" in
        Darwin)
            echo "Install MacTeX (~2GB) with:  brew install --cask mactex-no-gui"
            echo "Or install it manually from: https://tug.org/mactex/"
            echo ""
            if command -v brew &>/dev/null; then
                read -p "Install via Homebrew now? (y/N) " -r
                if [[ $REPLY =~ ^[Yy]$ ]]; then
                    echo "Installing MacTeX (no GUI) via Homebrew..."
                    brew install --cask mactex-no-gui
                    export PATH="/Library/TeX/texbin:$PATH"
                else
                    exit 1
                fi
            else
                exit 1
            fi
            ;;
        Linux)
            if [ -f /etc/os-release ]; then
                . /etc/os-release
            else
                echo "Error: Cannot detect Linux distribution." >&2
                exit 1
            fi
            case "${ID:-}" in
                debian|ubuntu|pop|mint|elementary|kali)
                    INSTALL_CMD="sudo apt install -y texlive-xetex"
                    ;;
                fedora|rhel|centos)
                    INSTALL_CMD="sudo dnf install -y texlive-xetex"
                    ;;
                arch|manjaro|endeavouros)
                    INSTALL_CMD="sudo pacman -S --noconfirm texlive-core"
                    ;;
                *)
                    echo "Error: Unsupported distribution ${ID:-unknown}." >&2
                    exit 1
                    ;;
            esac
            echo "Install with:  $INSTALL_CMD"
            read -p "Run this command now? (y/N) " -r
            if [[ $REPLY =~ ^[Yy]$ ]]; then
                eval "$INSTALL_CMD"
            else
                exit 1
            fi
            ;;
        *)
            echo "Error: Unsupported OS: $OS" >&2
            exit 1
            ;;
    esac

    if ! find_engine; then
        echo "Error: $ENGINE still not available after installation." >&2
        echo "Try restarting your terminal or add it to PATH manually." >&2
        exit 1
    fi
fi

# Check if Inter font is available
if command -v fc-list &>/dev/null; then
    if ! fc-list | grep -qi inter; then
        echo "Inter font not found."
        if [ "$OS" = "Darwin" ] && command -v brew &>/dev/null; then
            read -p "Install Inter via Homebrew? (y/N) " -r
            if [[ $REPLY =~ ^[Yy]$ ]]; then
                echo "Installing font-inter..."
                brew install font-inter
            fi
        fi
    fi
fi

echo "Compiling $RESUME_SRC..."
"$ENGINE" -interaction=nonstopmode -halt-on-error "$RESUME_SRC"
"$ENGINE" -interaction=nonstopmode -halt-on-error "$RESUME_SRC"

rm -f resume.aux resume.log resume.out resume.xdv

echo "✔ Built $RESUME_PDF"
