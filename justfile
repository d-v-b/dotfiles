# `just` with no arguments lists the recipes
default:
    @just --list

# symlink dotfiles into $HOME (idempotent, backs up replaced files)
link:
    #!/bin/sh
    set -eu
    repo={{quote(justfile_directory())}}
    link() {
      src="$repo/$1" dst="$2"
      mkdir -p "$(dirname "$dst")"
      if [ -L "$dst" ]; then
        [ "$(readlink "$dst")" = "$src" ] && { echo "ok      $dst"; return; }
        rm "$dst"
      elif [ -e "$dst" ]; then
        mv "$dst" "$dst.pre-dotfiles"
        echo "backup  $dst -> $dst.pre-dotfiles"
      fi
      ln -s "$src" "$dst"
      echo "linked  $dst -> $src"
    }
    # one instruction file for every agent harness
    link agents/AGENTS.md       "$HOME/.claude/CLAUDE.md"
    link agents/AGENTS.md       "$HOME/.codex/AGENTS.md"
    link zsh/.zshenv            "$HOME/.zshenv"
    link zsh/.zprofile          "$HOME/.zprofile"
    link zsh/.zshrc             "$HOME/.zshrc"
    link git/.gitconfig         "$HOME/.gitconfig"
    link git/ignore             "$HOME/.config/git/ignore"
    link starship/starship.toml "$HOME/.config/starship.toml"
    link ghostty/config         "$HOME/.config/ghostty/config"
    # init.el resolves its own symlink and loads init-osx.el / init-linux.el
    # from the repo, so only these two need linking.
    link emacs/init.el          "$HOME/.emacs.d/init.el"
    link emacs/early-init.el    "$HOME/.emacs.d/early-init.el"

# install the tools the zsh config expects
[macos]
deps:
    brew install starship zsh-autosuggestions zsh-syntax-highlighting zsh-completions fzf atuin just gh git-lfs

# install the tools the zsh config expects
[linux]
deps:
    sudo apt-get install -y zsh-autosuggestions zsh-syntax-highlighting fzf git-lfs
    # gh is only in apt from Ubuntu 22.04; older releases need https://cli.github.com
    if apt-cache show gh >/dev/null 2>&1; then sudo apt-get install -y gh; else echo "(gh not in apt here; see https://cli.github.com)"; fi
    command -v starship >/dev/null || curl -sS https://starship.rs/install.sh | sh
    command -v atuin >/dev/null || curl --proto '=https' --tlsv1.2 -LsSf https://setup.atuin.sh | sh

# syntax-check the zsh files and validate the ghostty config
check:
    for f in zsh/.zshenv zsh/.zprofile zsh/.zshrc zsh/hosts/*.zsh; do zsh -n "$f"; done
    command -v ghostty >/dev/null && ghostty +validate-config || echo "(ghostty not on PATH, skipped)"
    @echo all good

# install Rex's terminfo entry and ssh TERM guard, if Rex.app is installed (macOS)
rex:
    #!/bin/sh
    # the app's own CLI only: on Linux `rex` on PATH may be the unrelated Perl tool
    rex="/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex"
    if [ -x "$rex" ]; then
      "$rex" --autostart=false terminfo setup || echo "(rex terminfo setup failed; see above)"
    else
      echo "(Rex.app not installed, skipped)"
    fi

# everything a new machine needs: deps, then link, then Rex's terminfo
setup: deps link rex
