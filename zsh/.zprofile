# ~/.zprofile — login shells. Every Ghostty/Terminal window on macOS is a
# login shell, and this runs after /etc/zprofile's path_helper, so PATH set
# here keeps its order.

typeset -U path  # dedupe

# Homebrew (Apple Silicon) or Linuxbrew, whichever exists
for _brew in /opt/homebrew/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
  [[ -x $_brew ]] && { eval "$($_brew shellenv)"; break }
done
unset _brew

[[ -r $HOME/.cargo/env ]] && . "$HOME/.cargo/env"

# Ghostty CLI (ghostty +list-themes, +show-config, ...)
[[ -d /Applications/Ghostty.app/Contents/MacOS ]] &&
  path+=(/Applications/Ghostty.app/Contents/MacOS)

# Rex CLI. Rex terminals put it on PATH themselves; this covers ssh logins
# and other terminals, which talk to the same per-user server socket.
_rex='/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS'
[[ -x $_rex/rex ]] && path+=("$_rex")
unset _rex

path=($HOME/.local/bin $path)
export PATH
