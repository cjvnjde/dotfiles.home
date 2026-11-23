## Zsh configuration

`~/.zshrc` is a symlink to this repository's `.zshrc`. The shell uses plain Zsh, Starship, zsh-autosuggestions, and zsh-syntax-highlighting. Oh My Zsh is no longer loaded or required.

### Install

macOS (Homebrew):

```bash
brew install starship zsh-autosuggestions zsh-syntax-highlighting
```

For Docker completion, use your Docker installation's completion directory in `fpath`, or generate the completion once:

```zsh
mkdir -p ~/.local/share/zsh/completions
docker completion zsh > ~/.local/share/zsh/completions/_docker
```

Arch Linux:

```bash
sudo pacman -S zsh starship zsh-autosuggestions zsh-syntax-highlighting
```

Alternatively, clone the typing plugins into `~/.local/share/zsh/plugins`:

```bash
mkdir -p ~/.local/share/zsh/plugins
git clone https://github.com/zsh-users/zsh-autosuggestions ~/.local/share/zsh/plugins/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-syntax-highlighting ~/.local/share/zsh/plugins/zsh-syntax-highlighting
```

Enable the existing `zshrc` module in `.modules` and run `bash setup.sh`. Its symlink also makes the companion `zsh/` files and `starship.toml` available; no separate prompt installation or config symlink is necessary.

### Shared settings

- `starship.toml` recreates bira's two-line prompt: green user/host, blue full directory, yellow Git branch, a colored status dot beside the branch, virtual environment, and a right-side failure code. Only the listed modules run. `zsh/git-status.zsh` refreshes the dot in a background worker; Starship reads the result from an environment variable and never runs `git status`. The last result remains visible while refreshing, and the first visit to a directory shows the dot once the scan finishes. Workers are canceled before commands, directory changes, and shell exit. The scan includes untracked files and skips modified and untracked files inside submodules; changed submodule commits still show. Enter a submodule to see its file changes, or run `git status` for the full report. Set `STARSHIP_CONFIG` locally to use a different config.
- `zsh/history.zsh` configures persistent shared history in the existing `~/.zsh_history` before the first prompt. `zsh/interactive.zsh` provides completion with a dump in the XDG cache directory, Emacs keybindings and arrow history search. Right arrow accepts a ghost suggestion; Ctrl-R and arrow bindings can be overridden by Atuin.
- `zsh/aliases.zsh` loads the complete former Git and Docker shortcut sets, including `gpsup`, `gpsupf`, `ggpush`, `ggpull`, branch helpers, and completion mappings. It also restores core directory/history/grep/sudo shortcuts and the colored-man-pages helpers (`man`, `dman`, `debman`, `colored`). The MIT-licensed definitions live in `zsh/vendor/oh-my-zsh` with source attribution. The Oh My Zsh framework, updater, and old prompt are not loaded; an installed Oh My Zsh checkout is unnecessary. Add personal shortcuts in `zsh/aliases.zsh` or locally.
- Existing fzf, bat, eza, fd, and zoxide settings live in `zsh/integrations.zsh`.

Typing plugins are loaded directly from Homebrew, standard Linux package locations, or `~/.local/share/zsh/plugins`. For other installation layouts, define `ZSH_PLUGIN_DIRS=(/path/to/plugin-parent)` in `~/.zshrc.local`. Each parent should contain `zsh-autosuggestions/zsh-autosuggestions.zsh` and/or `zsh-syntax-highlighting/zsh-syntax-highlighting.zsh`. Highlighting loads last, after local widget integrations.

### Machine-specific settings

`~/.zshrc.local` is the optional machine-specific shell file; it is not stored in the repository. The shared `.zshrc` loads it directly from `$HOME`, independently of where the checkout lives. Put machine-specific PATH entries (such as Homebrew, Cargo or Bun), SDK paths and private environment variables here.

The shared file loads `~/.zshrc.local` first, then adds the common user directories (`~/.local/scripts`, `~/.local/bin`) to PATH and activates mise if it is installed. Shared integrations load next: completion, aliases, Starship, autosuggestions, an optional `zshrc_local_after_init` function for local overrides, Atuin (only when the `atuin key` hash matches the expected one), and syntax highlighting last.

Do not add machine-specific absolute installation paths or pinned mise version directories to the shared `.zshrc`.

On each new machine, create `~/.zshrc.local` with its actual installation locations. For example, on an Apple Silicon Mac:

```zsh
# ~/.zshrc.local — customize for this machine
export XDG_CONFIG_HOME="$HOME/.config"
export PATH="/opt/homebrew/bin:$PATH"

zshrc_local_after_init() {
  alias work-project='cd ~/projects/work'
}
```

Apply shell changes by opening a new terminal or running `exec zsh -l`. Existing running shells keep their current configuration until restarted.

## Git configuration

The `git` module links `home/git/` to `$XDG_CONFIG_HOME/git/`, defaulting to
`~/.config/git/` when the variable is unset or empty. Shared settings live in
`git/config`, which includes `git/config.local` last. Copy
`git/config.local.example` to `git/config.local` for machine-specific identity,
signing, SSH, pager, and other settings. The local file is gitignored.

For a separate work identity, add an `includeIf` section to `git/config.local`
pointing to `work.local` beside it. Files matching `git/*.local` are gitignored.
Enable `git` in `.modules` and run the global `bash setup.sh`; no separate Git
setup command is needed. Setup does not migrate private configuration files.
Setup removes only a `~/.gitconfig` symlink managed by this checkout. An unrelated
`~/.gitconfig` file is preserved; Git reads it after the XDG configuration, so it
can override your new settings.

For private edits, use `git config --file "${XDG_CONFIG_HOME:-$HOME/.config}/git/config.local"`.
To inspect effective global settings and include origins, use
`git config --global --includes --show-origin --list`.
