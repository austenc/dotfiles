# Dotfiles

My dotfiles for macOS

### Installation

1. Clone this repo `git clone git@github.com:austenc/dotfiles.git ~/Code/dotfiles`
2. `cd ~/Code/dotfiles` **these dotfiles assume they're in that folder**
3. Run `./setup.zsh`
4. Restart any terminals, run `p10k configure` and install the suggested font.

Skills and user-level agent rules live in [`agents/`](agents/README.md) and are symlinked by `setup.zsh`.

### Bambu Studio filament import

`bambu-filament-import` (in `bin/`) adapts [callecarl/bambu-filament-import](https://github.com/callecarl/bambu-filament-import) for macOS. It rewrites vendor filament JSON so presets appear in the AMS dropdown.

```zsh
bambu-filament-import --dry-run ~/Downloads/presets/*.json
bambu-filament-import --printer "Bambu Lab P2S 0.4 nozzle" ~/Downloads/presets/*.json
```

Quit Bambu Studio before a real import. `--dry-run` and `--out-dir` are safe for testing.

Enjoy! ✌️
