# Bitwarden SSH agent on Windows, bridged into WSL.
# Bitwarden desktop serves the Windows OpenSSH agent pipe; socat + npiperelay.exe
# expose it as a Unix socket. Needs: apt socat, winget albertony.npiperelay.
if [[ -n "$WSL_DISTRO_NAME" ]] && (( $+commands[socat] && $+commands[npiperelay.exe] )); then
  export SSH_AUTH_SOCK="$HOME/.ssh/bitwarden-agent.sock"
  if ! ss -lx 2>/dev/null | grep -qF "$SSH_AUTH_SOCK"; then
    mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
    rm -f "$SSH_AUTH_SOCK"
    (setsid socat UNIX-LISTEN:"$SSH_AUTH_SOCK",fork \
      EXEC:"npiperelay.exe -ei -s //./pipe/openssh-ssh-agent",nofork >/dev/null 2>&1 &)
  fi
fi
