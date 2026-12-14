# ds-mba — sourced from ~/.zshrc when this is the host (see zsh/hosts/README.md).

# In a plain ssh session, `code [dir]` prints a link; Cmd-click it in Ghostty to
# open the folder in the local VS Code over Remote-SSH. Inside VS Code's own
# terminal ($TERM_PROGRAM=vscode) the real `code` CLI already does this.
if [[ -n $SSH_CONNECTION && $TERM_PROGRAM != vscode ]]; then
  code() {
    local dir=${${1:-.}:A}  # absolute path
    local url="vscode://vscode-remote/ssh-remote+ds-mba${dir// /%20}"
    printf '\e]8;;%s\e\\Open %s in VS Code\e]8;;\e\\\n' "$url" "$dir"
  }
fi
