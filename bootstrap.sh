#!/bin/zsh
# First step of setting up one of my Macs: Homebrew, the GitHub CLI and a
# GitHub sign-in, then the private dotfiles repository and its guided setup
# (initial.sh). It holds no secrets and installs nothing else by itself.
#
# Run it in Terminal on a new Mac (Apple silicon):
#   zsh -c "$(curl -fsSL https://kni927.github.io/bootstrap.sh)"
# Running it again is safe: each part is skipped when it is already there.

set -euo pipefail

REPO=kni927/dotfiles
DEST="$HOME/Projects/GitHub/dotfiles"

if [[ $(uname -s) != Darwin || $(uname -m) != arm64 ]]; then
    print -u2 "This bootstrap is for Apple silicon Macs."
    exit 1
fi

if [[ ! -x /opt/homebrew/bin/brew ]]; then
    print "==> Installing Homebrew (it asks for your password)..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"

if ! command -v gh >/dev/null 2>&1; then
    print "==> Installing the GitHub CLI..."
    brew install gh
fi

if ! gh auth status --hostname github.com >/dev/null 2>&1; then
    print "==> Signing in to GitHub (a browser opens; enter the code it shows)..."
    gh auth login --hostname github.com --git-protocol https --web
fi
# Only when Git does not use gh yet: setup-git rewrites ~/.gitconfig, which
# dotfiles manages once it has been applied.
if [[ "$(git config --global --get-all credential.https://github.com.helper 2>/dev/null || true)" != *"gh auth git-credential"* ]]; then
    gh auth setup-git --hostname github.com
fi

if [[ -d $DEST/.git ]]; then
    print "==> Updating $DEST..."
    git -C "$DEST" pull --ff-only
else
    print "==> Cloning $REPO into $DEST..."
    mkdir -p "${DEST:h}"
    gh repo clone "$REPO" "$DEST"
fi

print "==> Continuing with the guided setup (initial.sh)..."
exec zsh "$DEST/initial.sh"
