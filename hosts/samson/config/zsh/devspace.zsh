# DevSpace's push ignores docker contexts; point it at the godel tunnel
# (godel-docker-tunnel.service) when a godel context is active.
# Sourced from ~/.zshrc.
devspace() {
  if [[ $(docker context show 2>/dev/null) == (godel|godel-tunnel) ]]; then
    local sock=$XDG_RUNTIME_DIR/godel-docker.sock
    [[ -S $sock ]] || { print -u2 "godel tunnel is down: systemctl --user status godel-docker-tunnel"; return 1; }
    DOCKER_HOST=unix://$sock command devspace "$@"
  else
    command devspace "$@"
  fi
}
