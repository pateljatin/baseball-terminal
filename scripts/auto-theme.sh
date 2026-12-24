#!/usr/bin/env bash
# auto-theme.sh — Day-of-week Oh My Posh theme switcher (Mac/Linux Zsh/Bash)
# Reads $TEAM to locate the correct teams/ subfolder.
# Source this in your .zshrc or .bashrc to auto-switch on every new shell.

# Default team if not set
TEAM="${TEAM:-seattle-mariners}"

# Resolve themes directory (relative to this script's location)
# zsh leaves BASH_SOURCE unset; there $0 is the sourced file
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
THEME_DIR="$SCRIPT_DIR/../teams/$TEAM/themes"

# Find the team's theme for a role. Files are <prefix>-<role>, except claude-inspired
_theme_name() {
  if [ "$1" = "claude-inspired" ]; then
    echo "$1"
    return
  fi
  local file
  file=$(command ls -1 "$THEME_DIR" 2>/dev/null | command grep -- "-$1\.omp\.json\$" | command head -n 1)
  if [ -n "$file" ]; then
    echo "${file%.omp.json}"
  else
    echo "*-$1"
  fi
}

# Day-of-week schedule (matches real uniform rotation)
# LC_ALL=C keeps day names in English, which the list below expects
DAY=$(LC_ALL=C date +%A)
case "$DAY" in
  Monday)    THEME_ROLE="classic" ;;
  Tuesday)   THEME_ROLE="claude-inspired" ;;
  Wednesday) THEME_ROLE="classic" ;;
  Thursday)  THEME_ROLE="nw-green" ;;
  Friday)    THEME_ROLE="city-connect" ;;
  Saturday)  THEME_ROLE="claude-inspired" ;;
  Sunday)    THEME_ROLE="steelheads" ;;
esac
THEME_NAME=$(_theme_name "$THEME_ROLE")

# Apply the theme
THEME_PATH="$THEME_DIR/$THEME_NAME.omp.json"
if [ -f "$THEME_PATH" ]; then
  eval "$(oh-my-posh init "$(basename "$SHELL")" --config "$THEME_PATH")"
  echo "Theme: $THEME_NAME ($DAY)"
else
  echo "Warning: Theme not found: $THEME_PATH" >&2
fi

# Manual override function
set-theme() {
  local name="$1"
  local override="$THEME_DIR/$name.omp.json"
  if [ -f "$override" ]; then
    eval "$(oh-my-posh init "$(basename "$SHELL")" --config "$override")"
    echo "Theme switched to: $name"
  else
    echo "No theme named '$name' in $THEME_DIR" >&2
  fi
}

# List all available themes with formatted table
list-themes() {
  echo ""
  echo "  baseball-terminal — $TEAM themes"
  echo "  ─────────────────────────────────────────────────────────────"
  echo "  Name                               Day       Uniform"
  echo "  ─────────────────────────────────────────────────────────────"
  printf '  %-34s %-9s %s\n' \
    "$(_theme_name claude-inspired)" "Tue+Sat" "Claude collab" \
    "$(_theme_name classic)" "Mon+Wed" "Home uniform" \
    "$(_theme_name nw-green)" "Thu" "Alternate uniform" \
    "$(_theme_name city-connect)" "Fri" "City Connect" \
    "$(_theme_name steelheads)" "Sun" "Sunday throwback"
  echo "  ─────────────────────────────────────────────────────────────"
  echo "  Today ($DAY): $THEME_NAME"
  echo ""
  echo "  Usage: set-theme <name>   e.g. set-theme $(_theme_name city-connect)"
  echo ""
}

# Tab-completion for set-theme — works in both Zsh and Bash
if [ -n "$ZSH_VERSION" ]; then
  _set_theme_completions() {
    compadd $(command ls "$THEME_DIR"/*.omp.json 2>/dev/null | xargs -n1 basename | sed 's/\.omp\.json$//')
  }
  # A stock macOS .zshrc has not loaded the completion system, so compdef is missing
  if ! command -v compdef >/dev/null 2>&1; then
    autoload -Uz compinit && compinit -i
  fi
  compdef _set_theme_completions set-theme
elif [ -n "$BASH_VERSION" ]; then
  _set_theme_completions() {
    local names
    names=$(ls "$THEME_DIR"/*.omp.json 2>/dev/null | xargs -n1 basename | sed 's/\.omp\.json$//')
    COMPREPLY=( $(compgen -W "$names" -- "${COMP_WORDS[COMP_CWORD]}") )
  }
  complete -F _set_theme_completions set-theme
fi
