# per-host zsh config

`~/.zshrc` sources `<host>.zsh` from this directory, where `<host>` is
`$DOTFILES_HOST` if set, otherwise the lowercased short hostname (`${HOST%%.*}`).
On macOS, give the machine a stable name with
`sudo scutil --set HostName <name>`; otherwise `$HOST` comes from the
LocalHostName, which macOS renames on conflicts (`...-2`).

Put tracked, non-secret, host-only settings here. Secrets stay in the untracked
`~/.zshrc.local`, which is sourced afterwards and so can override these.
