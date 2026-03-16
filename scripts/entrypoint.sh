#!/bin/bash

set -e

READY_MARKER="/tmp/entrypoint_ready"

# Remove readiness marker from any previous run so that a restarted container
# goes through the full unhealthy → healthy cycle again.
rm -f "$READY_MARKER"

# Copy git config from the host (mounted read-only at /tmp/host-gitconfig).
# Replicates what VSCode Dev Containers does automatically in IDE mode.
# Written to ~/.config/git/config (XDG location, same as VSCode) so that
# any container-local ~/.gitconfig overrides take precedence.
if [[ -f /tmp/host-gitconfig ]]; then
    mkdir -p /root/.config/git
    cp /tmp/host-gitconfig /root/.config/git/config
    # Remove host-specific settings that reference binaries/stores not available in the container.
    git config --file /root/.config/git/config --unset-all credential.helper 2>/dev/null || true
    git config --file /root/.config/git/config --unset gpg.program 2>/dev/null || true
    git config --file /root/.config/git/config --unset gpg.ssh.program 2>/dev/null || true
fi

# Signal that the entrypoint has finished and the container is ready for use.
touch "$READY_MARKER"

# Execute the container's CMD (e.g., /bin/bash).
exec "$@"
