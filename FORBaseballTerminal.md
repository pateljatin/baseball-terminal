# FOR BaseballTerminal

## What This Is

A terminal prompt that dresses like the Seattle Mariners. Open a shell on Friday and you get City Connect colors. Open one on Sunday and you get the Steelheads throwback. It is for people who spend their day in a terminal and want it to have a little ballpark in it.

It is three small things: five Oh My Posh theme files, two scripts that pick one by weekday, and two setup scripts that wire it into your shell.

## The Story

The repo went from empty to public in about a day, starting March 21, 2026. It began with `CLAUDE.md` (the rules) and `KICKOFF.md` (the task list), and then the whole scaffold arrived in one commit.

The first fixes were about color. One segment used a made-up hex value that broke the "team palette only" rule, and the Claude-inspired theme declared a light cream terminal background that was wrong for contrast.

Then came the ambitious part: switching the whole Windows Terminal color scheme, not only the prompt. It took three commits to fight and one to remove (see Things That Broke).

On March 22 the Sunday theme changed from "cream Sunday" to Steelheads to follow the 2026 uniform change.

## How It Works

Your shell profile loads one script every time it starts. The script looks at the day, picks a uniform role, finds the team's file for that role, and hands that file to Oh My Posh, which draws the prompt.

The one variable is `TEAM`. It chooses the folder under `teams/`. It defaults to `seattle-mariners`.

| Day | Theme |
|-----|-------|
| Monday, Wednesday | `mariners-classic` |
| Tuesday, Saturday | `claude-inspired` |
| Thursday | `mariners-nw-green` |
| Friday | `mariners-city-connect` |
| Sunday | `mariners-steelheads` |

## Data Journey

**You run the setup script (once).**
It installs Oh My Posh and the Cascadia Code Nerd Font if they are missing, records your team (a user environment variable on Windows, a line in your shell profile on Mac), adds one line to your profile that loads the auto-theme script from your clone, and copies `claude/settings.json` to `~/.claude/` only if you don't already have one.

**You open a new terminal.**
Profile → `scripts/auto-theme.ps1` or `.sh` → weekday → role → `teams/$TEAM/themes/*-<role>.omp.json` → `oh-my-posh init` → prompt.

**You type `Set-Theme mariners-city-connect`** (`set-theme` on Mac).
The script checks that the file exists in your team folder and runs `oh-my-posh init` again with it. It lasts for that shell only.

**You open a pull request.**
`validate` finds the team folders that changed and checks each: exactly five theme files with the endings the scripts look for, `claude-inspired.omp.json` unchanged from the Mariners copy, valid JSON, uppercase hex, a `_terminal_background` field, and a team README. If no team changed it passes. A second workflow labels team pull requests.

Because your profile points into the clone, a `git pull` is all it takes to get new themes. Moving or deleting the clone breaks your prompt.

## Code Map

| Path | What lives there |
|------|------------------|
| `teams/seattle-mariners/themes/` | The five `.omp.json` themes |
| `teams/seattle-mariners/README.md` | Palette and team install notes |
| `scripts/auto-theme.ps1`, `.sh` | Day-of-week selection, manual override, theme list, tab completion |
| `setup/windows-setup.ps1`, `mac-setup.sh` | One-time bootstrap |
| `claude/settings.json` | Claude Code settings template |
| `index.html` | The GitHub Pages theme preview |
| `docs/screenshots/` | Images used by the README |
| `.github/` | Theme validation, auto-labeling, pull request template |

## Technical Decisions

**Oh My Posh instead of hand-written prompts.** One JSON file works in PowerShell, Zsh and Bash. The cost is a dependency and a Nerd Font for the icons.

**Two scripts instead of one.** PowerShell and Zsh can't share a script, so the schedule is written twice. Any schedule change has to be made in both, plus the hard-coded table in each script's list command.

**The prompt only, not the terminal colors.** Editing Windows Terminal's settings file from a script was fragile. The prompt is the part the project can change safely. `_terminal_background` in each theme records the intended background; it does not set it.

**Folders per team.** Adding a team means adding a folder. The scripts match theme files by how their names end, so each team can use its own prefix.

## Things That Broke

**Full color scheme switching.** `Set-FullTheme` rewrote Windows Terminal's `settings.json`. First the property could not be added without forcing it, then round-tripping through `ConvertTo-Json` corrupted the file and the code moved to editing raw strings. It was removed. The lesson: don't rewrite a config file you don't own.

**A required check that could never report.** `main` required `validate`, but the workflow only ran when `teams/` changed, so documentation pull requests waited forever. Fixing it showed the script would also have failed once it did run: `grep` finding nothing counts as an error under `bash -e`, the shallow checkout lacked the base commit, and two changed teams would have produced a malformed output. The workflow had never run, so nothing had exposed any of it.

**The rename that left a trail.** After Sunday became Steelheads, `KICKOFF.md` kept saying `cream-sunday` for months.

**New teams could not load.** Both scripts had `mariners-` filenames written into them while the contributing guide asked for each team's own prefix. `auto-theme.sh` also located itself through `BASH_SOURCE`, which zsh does not set, so on zsh it looked for themes relative to whatever folder the shell started in.

**Every new Mac window printed an error.** A stock macOS `.zshrc` never loads zsh's completion system, so `compdef` did not exist. Separately, a non-English locale made `date` return day names the schedule did not recognize. Both showed up the first time the setup ran on a real Mac in GitHub Actions.

**Windows setup did not run on the built-in PowerShell.** PowerShell 5.1 reads a file without a byte-order mark in the old Windows code page, where part of a long dash turns into a quotation mark. Keep the `.ps1` files saved as UTF-8 with BOM.

**Fresh machines were never set up.** On Windows, a new empty profile made the "already added?" check answer yes, so setup reported success and added nothing. On Mac, bash users had the line written to `.bashrc`, which a new Terminal window does not read. Both only show on a machine that has never run setup, so CI now runs setup on fresh Windows and Mac machines.

## Technologies Unpacked

- **Oh My Posh:** a prompt engine. A theme is a list of segments (path, git, Node, Python), each with colors and a template. It redraws the prompt; it does not color the rest of the terminal.
- **Nerd Font:** a normal coding font with extra icon glyphs. Without it the arrows and branch symbols show as boxes.
- **Shell profile:** a script your shell runs on every start (`$PROFILE`, `.zshrc`, `.bashrc`). That is the whole "automation".
- **GitHub Actions:** runs the theme checks on pull requests, runs the Mac setup on a macOS machine when scripts, setup or themes change (`tests/mac-smoke.sh`), and loads the PowerShell scripts on Windows.

## Engineering Lessons

1. A check you have never seen run is not a check yet.
2. A required status check must report on every pull request, even if only to say "nothing to do".
3. A rule written in `CONTRIBUTING.md` is only enforced if the workflow actually tests it.
4. Reverting a feature that fights you is a fine outcome.

## Pitfalls

These were found by reading the code and are **not fixed**.

- **`claude-inspired` carries Mariners navy.** Every team ships that file unchanged.
- **The theme is chosen when the shell starts.** A window left open past midnight keeps yesterday's.

## What We'd Do Differently

- Name theme files by role only (`classic.omp.json`) inside each team folder, so no prefix matching is needed.
- Keep the weekday schedule in one data file that both scripts and the list command read.
- Test the "add a team" path with a second team before inviting contributions.
