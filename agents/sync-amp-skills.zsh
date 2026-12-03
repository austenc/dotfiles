#!/bin/zsh

# Publish agents/skills to your Amp Personal Skills repository so Amp threads
# that cannot read this Mac (orbs, the web and mobile apps, Puck) load them.
# This repo is the source of truth: the Amp repository is mirrored to match it,
# so a skill created only in Amp settings is removed on the next sync.
# Safe to re-run; it pushes only when something changed.

DOTFILES="${DOTFILES:-$HOME/Code/dotfiles}"
SRC="$DOTFILES/agents/skills"
REPO="${AMP_USER_SKILLS_CHECKOUT:-$HOME/.cache/amp/repositories/ampcode.com-user-skills}"

if ! command -v amp >/dev/null 2>&1; then
    echo "\033[1;33m⚠️   amp not installed, skipped Amp skills sync\033[0m"
    exit 0
fi

sync_amp_skills() {
    local url
    url="$(amp skills repositories 2>/dev/null | awk '/^User Skills/ { getline; print $1; exit }')"
    if [ -z "$url" ]; then
        echo "\033[1;31m❌  Could not find your Amp User Skills repository. Run 'amp login' first.\033[0m"
        return 1
    fi

    if [ -d "$REPO/.git" ]; then
        git -C "$REPO" fetch -q origin 2>/dev/null &&
            git -C "$REPO" reset -q --hard origin/main 2>/dev/null
    elif ! amp clone user-skills "$REPO" >/dev/null 2>&1; then
        # The repository does not exist until the first push.
        mkdir -p "$REPO" &&
            git -C "$REPO" init -q -b main &&
            git -C "$REPO" config credential.helper '!amp git-credential-helper' &&
            git -C "$REPO" remote add origin "$url" || return 1
    fi

    rsync -a --delete --exclude .git --exclude .DS_Store "$SRC/" "$REPO/" || return 1
    git -C "$REPO" add -A || return 1

    if git -C "$REPO" diff --cached --quiet 2>/dev/null && git -C "$REPO" rev-parse -q --verify HEAD >/dev/null; then
        echo "\033[1;32m🔗  Amp personal skills already match $SRC\033[0m"
        return 0
    fi

    local rev
    rev="$(git -C "$DOTFILES" rev-parse --short HEAD 2>/dev/null)"
    git -C "$REPO" commit -q -m "Sync skills from dotfiles${rev:+ $rev}" || return 1
    git -C "$REPO" push -q -u origin HEAD:main || return 1
    echo "\033[1;32m☁️   Pushed $SRC to Amp personal skills\033[0m"
}

sync_amp_skills || exit 1
