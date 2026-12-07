# Skills

Personal skills and user-level agent rules live here.

## Layout

```
agents/
├── skills/
├── rules/
├── AGENTS.md
├── mcp.json.example
└── link.zsh
```

Edit skills in `skills/<name>/SKILL.md` and rules in `rules/<name>.mdc`.
`AGENTS.md` loads the rule files.

## Setup

`./setup.zsh` sources `agents/link.zsh`. You can also run it on its own:

```zsh
~/Code/dotfiles/agents/link.zsh
```

| Source | Symlink destinations |
| --- | --- |
| `skills/` | `~/.cursor/skills`, `~/.agents/skills` (Codex and Amp) |
| `rules/` | `~/.cursor/rules` |
| `AGENTS.md` | `${CODEX_HOME:-~/.codex}/AGENTS.md`, `~/.config/amp/AGENTS.md` |

Amp loads the rule files through an `@~/Code/dotfiles/agents/rules/*.mdc`
mention in `AGENTS.md`. Run `amp skills list` to confirm Amp sees the skills.
These links apply to the Amp CLI and editor extensions on this Mac. Amp orb
threads, the web and mobile apps, and Puck run elsewhere and cannot read them;
they load your Amp personal skills instead. `link.zsh` runs
`sync-amp-skills.zsh`, which mirrors `skills/` into that repository and pushes
when something changed. Rerun it after editing a skill:

```zsh
~/Code/dotfiles/agents/sync-amp-skills.zsh
```

This repo is the source of truth: a skill created only in Amp settings is
removed on the next sync. Use the Global AGENTS.md in Amp settings for rules.

Re-running is safe. Existing files, directories, or unexpected symlinks are
moved to a unique directory under `~/.agents/dotfiles-backup/` before linking.
Set `AGENTS_DOTFILES_BACKUP` to override that location. Backup contents are
not merged automatically; move anything you want to keep into this repo.

Start a new task to load global instructions. Restart the app if a new skill
does not appear. An `AGENTS.override.md` beside the linked `AGENTS.md` takes
precedence over it.

Editor settings, credentials, built-in skills, and session state stay outside
this repo. Copy `mcp.json.example` to `~/.cursor/mcp.json` when needed and fill
in secrets there; do not symlink live MCP configuration. For Amp, put the same
server entries (without the `mcpServers` wrapper) under `amp.mcpServers` in
`~/.config/amp/settings.json`, or add them with `amp mcp add`.

## Small mobile game skills

| Skill | Use for |
| --- | --- |
| `game-invent` | Explore 3–5 distinct mechanics and choose a small prototype |
| `game-evaluate` | Score concepts or prototypes and choose the next evidence-gathering test |
| `game-feel` | Tune control, timing, and feedback for the core action |
| `game-art-director` | Define a reusable visual bible and asset brief |

These skills are plain `SKILL.md` files with no agent-specific tools or runtime
requirements. Keep `agents/skills/` as the canonical source in this dotfiles
repo: the existing links already expose it to Codex, Cursor, and Amp. To use the
skills in a separate game repo, copy the desired skill folders into that
project's `.agents/skills/`. Copy the game philosophy from the root
[`AGENTS.md`](../AGENTS.md) into the game's own instructions as appropriate.

Discovery locations: [Codex skills](https://developers.openai.com/codex/skills/),
[Cursor skills](https://cursor.com/docs/skills), and
[Amp skills](https://ampcode.com/docs/customize/skills).

### Focused compendium

Each game skill links to its own `references/compendium.md`, containing source
pointers, consultation triggers, studio application notes, and small experiments.
Load it when the task has a relevant uncertainty, then select one or two entries.
Keep the entire skill folder when copying skills into a game repository so
relative reference links continue to work. No external reading is required for
the basic workflow; books and videos deepen a specific decision when available.

The compendium covers mechanic invention, evaluation, feel, art, and handheld
usability. Broader reading lists and Reddit discovery threads are excluded.
When adding a source, record author, URL, format/access, when to consult it,
a practical application, and an experiment. Distinguish our adaptations from
source claims and reviewed content from pointers awaiting inspection.

All game skill names start with `game-`: `game-invent`, `game-evaluate`,
`game-feel`, and `game-art-director`. Select the desired skill by name in your
agent; these are skill folders, not executable `./game-*` commands.
