#!/usr/bin/env bash
# mac-smoke.sh — run after setup/mac-setup.sh: opens shells the way a new terminal would

REPO="$(cd "$(dirname "$0")/.." && pwd)"
status=0

# check <label> <required text> <command...>
check() {
  local label="$1" want="$2" out
  shift 2
  out=$("$@" 2>&1 </dev/null)
  if echo "$out" | grep -q -- "$want" &&
    ! echo "$out" | grep -q -E 'command not found|no such file|Warning:|No theme named|parse error'; then
    echo "PASS  $label"
  else
    echo "FAIL  $label"
    echo "$out" | sed 's/^/      /'
    status=1
  fi
}

cd "$HOME" || exit 1
export TERM=xterm-256color

# A second team whose files use its own prefix
rm -rf "$REPO/teams/test-team"
cp -r "$REPO/teams/seattle-mariners" "$REPO/teams/test-team"
for f in "$REPO"/teams/test-team/themes/mariners-*; do
  mv "$f" "${f/mariners-/test-team-}"
done

check "zsh: new window loads a theme" '^Theme: ' zsh -ic 'true'
check "zsh: theme list" 'mariners-steelheads' zsh -ic 'list-themes'
check "zsh: manual switch" 'Theme switched to: mariners-steelheads' zsh -ic 'set-theme mariners-steelheads'
check "zsh: tab completion registered" 'COMPLETION=_set_theme_completions' zsh -ic 'print "COMPLETION=${_comps[set-theme]}"'
check "zsh: non-English locale" '^Theme: ' env LC_ALL=es_ES.UTF-8 zsh -ic 'true'
check "zsh: second team" '^Theme: ' env TEAM=test-team zsh -fc "source '$REPO/scripts/auto-theme.sh'"
check "bash: loads a theme" '^Theme: ' bash -c "source '$REPO/scripts/auto-theme.sh'"

# Re-running setup with another team must switch to it
bash "$REPO/setup/mac-setup.sh" test-team >/dev/null 2>&1
check "setup rerun switches team" '^Theme: ' zsh -ic 'true'
check "setup rerun uses the new team" 'test-team-steelheads' zsh -ic 'list-themes'
bash "$REPO/setup/mac-setup.sh" seattle-mariners >/dev/null 2>&1

# A bash user's new Terminal window is a login shell
BASH_HOME="$(mktemp -d)"
echo 'export FROM_PROFILE=kept' > "$BASH_HOME/.profile"
env HOME="$BASH_HOME" SHELL=/bin/bash bash "$REPO/setup/mac-setup.sh" >/dev/null 2>&1
check "bash login shell loads a theme" '^Theme: ' env HOME="$BASH_HOME" SHELL=/bin/bash bash -lic 'true'
check "bash keeps .profile" 'kept' env HOME="$BASH_HOME" SHELL=/bin/bash bash -lic 'echo "$FROM_PROFILE"'
rm -rf "$BASH_HOME"

BASH_HOME="$(mktemp -d)"
echo 'export FROM_LOGIN=kept' > "$BASH_HOME/.bash_login"
env HOME="$BASH_HOME" SHELL=/bin/bash bash "$REPO/setup/mac-setup.sh" >/dev/null 2>&1
check "bash .bash_login loads a theme" '^Theme: ' env HOME="$BASH_HOME" SHELL=/bin/bash bash -lic 'true'
check "bash keeps .bash_login" 'kept' env HOME="$BASH_HOME" SHELL=/bin/bash bash -lic 'echo "$FROM_LOGIN"'
rm -rf "$BASH_HOME"

# Every theme must render a prompt
for f in "$REPO"/teams/seattle-mariners/themes/*.omp.json; do
  check "renders $(basename "$f")" '.' oh-my-posh print primary --config "$f"
done

rm -rf "$REPO/teams/test-team"
exit $status
