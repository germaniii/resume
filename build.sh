#!/usr/bin/env bash
set -euo pipefail

OS="$(uname -s)"
RESUME_SRC="resume.tex"
RESUME_PDF="resume.pdf"

if [ ! -f "$RESUME_SRC" ]; then
    echo "Error: $RESUME_SRC not found in the current directory." >&2
    exit 1
fi

install_pdflatex() {
    echo "pdflatex not found. Attempting to install..."

    case "$OS" in
        Darwin)
            if ! command -v brew &>/dev/null; then
                echo "Error: Homebrew not found. Install it from https://brew.sh first." >&2
                exit 1
            fi
            echo "Installing MacTeX (no GUI) via Homebrew..."
            brew install --cask mactex-no-gui
            export PATH="/Library/TeX/texbin:$PATH"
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
                    echo "Installing texlive-latex-base via apt..."
                    sudo apt update && sudo apt install -y texlive-latex-base
                    ;;
                fedora|rhel|centos)
                    echo "Installing texlive via dnf..."
                    sudo dnf install -y texlive-latex
                    ;;
                arch|manjaro|endeavouros)
                    echo "Installing texlive-core via pacman..."
                    sudo pacman -S --noconfirm texlive-core
                    ;;
                *)
                    echo "Error: Unsupported distribution: ${ID:-unknown}" >&2
                    exit 1
                    ;;
            esac
            ;;
        *)
            echo "Error: Unsupported OS: $OS" >&2
            exit 1
            ;;
    esac

    if ! command -v pdflatex &>/dev/null; then
        echo "Error: Installation completed but pdflatex is still not found." >&2
        echo "Try restarting your terminal or add it to PATH manually." >&2
        exit 1
    fi
}

if ! command -v pdflatex &>/dev/null; then
    install_pdflatex
fi

echo "Compiling $RESUME_SRC..."
pdflatex -interaction=nonstopmode -halt-on-error "$RESUME_SRC"
pdflatex -interaction=nonstopmode -halt-on-error "$RESUME_SRC"

rm -f resume.aux resume.log resume.out

echo "✔ Built $RESUME_PDF"
