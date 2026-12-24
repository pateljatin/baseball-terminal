# baseball-terminal ⚾

**Your terminal wears a different uniform every day of the week.**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Works on Windows + Mac](https://img.shields.io/badge/platform-Windows%20%2B%20Mac-informational)](README.md)
[![Powered by Oh My Posh](https://img.shields.io/badge/powered%20by-Oh%20My%20Posh-blueviolet)](https://ohmyposh.dev/)

[![Live Theme Preview](https://img.shields.io/badge/🎨_Live_Preview-blue?style=for-the-badge)](https://pateljatin.github.io/baseball-terminal)

---

## What is this?

Baseball teams wear different uniforms on different days — home whites on Monday, city connect on Friday night, Steelheads throwbacks on Sunday. Your terminal should too. **baseball-terminal** is a set of cross-platform [Oh My Posh](https://ohmyposh.dev/) themes that auto-rotate by day of week, built for [Claude Code](https://claude.ai) users who want their prompt to have some personality.

→ **[Interactive theme preview →](https://pateljatin.github.io/baseball-terminal)**

---

## Theme Preview

Five themes. Five vibes. One for every day of the week.

### 🔵 Classic — Monday + Wednesday

> *Home whites under the lights. Navy and teal, the way Safeco intended.*

![Mariners Classic theme preview](docs/screenshots/mariners-classic.png)

---

### 🟠 Claude Inspired — Tuesday + Saturday

> *Terra cotta warmth on a dark roast background. Claude meets the diamond.*

![Claude Inspired theme preview](docs/screenshots/claude-inspired.png)

---

### 🟢 NW Green — Thursday

> *The rarest jersey in the rotation. Deep teal, earned not given.*

![Mariners NW Green theme preview](docs/screenshots/mariners-nw-green.png)

---

### 🟡 City Connect — Friday

> *Friday night. Rush blue and sundown gold. The trident glows.*

![Mariners City Connect theme preview](docs/screenshots/mariners-city-connect.png)

---

### ⚫ Steelheads — Sunday

> *Honoring the 1946 Seattle Steelheads of the West Coast Negro Baseball League. Black and off-white, history on your prompt.*

![Mariners Steelheads theme preview](docs/screenshots/mariners-steelheads.png)

---

## Quick Start

Keep the folder you clone. Your shell loads the scripts and themes from it, so moving or deleting it breaks your prompt. To update later, run `git pull` inside it.

### **Windows (PowerShell)**

1. Clone the repo:
   ```powershell
   git clone https://github.com/pateljatin/baseball-terminal.git
   cd baseball-terminal
   ```

2. If Windows says running scripts is disabled, allow local scripts for your user:
   ```powershell
   Set-ExecutionPolicy -Scope CurrentUser RemoteSigned
   ```

3. Run the setup script:
   ```powershell
   .\setup\windows-setup.ps1
   ```
   If it says `oh-my-posh` is not recognized, open a new window and run it again.

4. Set your terminal font to **CaskaydiaCove Nerd Font** or **Cascadia Code NF** (Windows Terminal: Settings, your profile, Appearance, Font face).

5. Open a new window.

### **Mac (Zsh)**

1. Install [Homebrew](https://brew.sh/). The setup script stops without it.

2. Clone the repo:
   ```bash
   git clone https://github.com/pateljatin/baseball-terminal.git
   cd baseball-terminal
   ```

3. Run the setup script:
   ```bash
   bash setup/mac-setup.sh
   ```

4. Set your terminal font to **CaskaydiaCove Nerd Font** (Terminal: Settings, Profiles, Text, Font. iTerm2: Settings, Profiles, Text, Font).

5. Open a new window. You should see a `Theme:` line above your prompt.

The setup scripts install Oh My Posh and a Nerd Font if you don't already have them. If icons show as boxes, check the font step.

---

## Theme Commands

Switch themes on the fly or see what's available.

**List all themes:**

```
> List-Themes                              # PowerShell
$ list-themes                              # Zsh / Bash
```

```
  baseball-terminal — seattle-mariners themes
  ─────────────────────────────────────────────────────────────
  Name                               Day       Uniform
  ─────────────────────────────────────────────────────────────
  claude-inspired                    Tue+Sat   Claude collab
  mariners-classic                   Mon+Wed   Home uniform
  mariners-nw-green                  Thu       Alternate uniform
  mariners-city-connect              Fri       City Connect
  mariners-steelheads                Sun       Sunday throwback
  ─────────────────────────────────────────────────────────────
  Today (Friday): mariners-city-connect

  Usage: Set-Theme <name>   e.g. Set-Theme mariners-city-connect
```

**Switch to any theme:**

```
> Set-Theme mariners-city-connect          # PowerShell
$ set-theme mariners-city-connect          # Zsh / Bash
```

Tab completion is built in — press `Tab` after typing the command to cycle through theme names.

---

## Day Schedule

| Day | Theme | Uniform Inspiration | Auto? |
|-----|-------|---------------------|-------|
| Monday | Classic | Home white jersey | Yes |
| Tuesday | Claude Inspired | Claude brand collab | Yes |
| Wednesday | Classic | Home white jersey | Yes |
| Thursday | NW Green | Alternate jersey (rarest) | Yes |
| Friday | City Connect | Friday night special | Yes |
| Saturday | Claude Inspired | Claude brand collab | Yes |
| Sunday | Steelheads | 1946 Seattle Steelheads Negro League throwback | Yes |

Every new terminal session picks the right theme automatically. Override anytime with `Set-Theme` / `set-theme`.

---

## Adding Your Team

1. Create a folder: `teams/<team-slug>/` (e.g. `teams/chicago-cubs/`)
2. Copy `teams/seattle-mariners/` as your starting template
3. Rename the `mariners-` files to your own prefix and recolor those 4 themes with your team's palette. Leave `claude-inspired.omp.json` unchanged
4. Update `teams/<team-slug>/README.md` with team name, colors, and sources
5. Run setup again with your team, then open a new window:
   ```powershell
   .\setup\windows-setup.ps1 -Team chicago-cubs     # Windows
   ```
   ```bash
   bash setup/mac-setup.sh chicago-cubs              # Mac
   ```

Don't modify `scripts/` or `setup/` — they read `TEAM` and find the right theme folder automatically.

See **[CONTRIBUTING.md](CONTRIBUTING.md)** for the full guide, color source links, and PR checklist.

---

## Part of a bigger vision

This is the **Seattle Mariners** reference implementation — the first team in what could be all 30.

The architecture is team-agnostic: same scripts, same day-of-week rotation, same Oh My Posh engine. Only the colors change. Every team folder is self-contained under `teams/`.

**Want to add your team?** PRs are welcome. Pick a team, build the 5 themes, and submit. The [Seattle Mariners folder](teams/seattle-mariners/) is your blueprint.

| Team | Folder | Status |
|------|--------|--------|
| Seattle Mariners | `teams/seattle-mariners/` | Reference implementation |
| *Your team here* | `teams/???/` | [Open a PR](https://github.com/pateljatin/baseball-terminal/pulls) |

---

## Requirements

| Tool | What it does | Installed by setup? |
|------|-------------|---------------------|
| [Oh My Posh](https://ohmyposh.dev/) | Prompt theme engine | Yes |
| [Cascadia Code NF](https://github.com/microsoft/cascadia-code) | Nerd Font for icons | Yes |
| [ccstatusline](https://www.npmjs.com/package/ccstatusline) | Claude Code statusline, run with `npx` (needs [Node.js](https://nodejs.org/)) | Optional |

---

MIT License — see [LICENSE](LICENSE).

Built with [Claude Code](https://claude.ai/claude-code).
