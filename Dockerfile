# syntax=docker/dockerfile:1-labs

FROM ubuntu:24.04@sha256:d1e2e92c075e5ca139d51a140fff46f84315c0fdce203eab2807c7e495eff4f9
LABEL \
  org.opencontainers.image.description="Generic Dev Sandbox - Docker Development Environment"

# Set UTF-8 locale by default.
ENV LANG=en_US.UTF-8 \
    LANGUAGE=en_US.UTF-8 \
    LC_ALL=en_US.UTF-8 \
    # Claude config folder
    CLAUDE_CONFIG_DIR=/root/.config/claude

# Use bash with pipefail to catch errors in pipes.
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN <<EOF
set -e
export DEBIAN_FRONTEND=noninteractive

# Update packages list
apt-get update

# Install and generate en_US.UTF-8 locale.
apt-get install -y --no-install-recommends locales
locale-gen en_US.UTF-8

###############################################################################
# Install system packages.
apt-get install -y --no-install-recommends \
  ca-certificates \
  curl \
  gnupg \
  lsb-release \
  openssh-client \
  sudo \
  wget

###############################################################################
# Install build tools (needed by most language runtime installs).
apt-get install -y --no-install-recommends \
  build-essential \
  cmake \
  pkg-config

###############################################################################
# Install dev ergonomics packages.
apt-get install -y --no-install-recommends \
  bash-completion \
  git \
  htop \
  jq \
  less \
  nano \
  ripgrep \
  tree \
  unzip \
  zip

###############################################################################
# Turn on git bash-completion.
echo "source /usr/share/bash-completion/completions/git" >> ~/.bashrc

###############################################################################
# Configure SSH: accept host keys on first connection, reject if they change (MITM protection).
# Scoped to github.com only so other hosts are not silently trusted.
mkdir -p ~/.ssh && chmod 700 ~/.ssh
printf 'Host github.com\n  StrictHostKeyChecking accept-new\n' > ~/.ssh/config
chmod 600 ~/.ssh/config

###############################################################################
# Install GitHub CLI
curl --proto "=https" --tlsv1.2 --retry 5 -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | tee /etc/apt/sources.list.d/github-cli.list
apt-get update
apt-get install -y --no-install-recommends gh

###############################################################################
# Install Claude CLI
curl --proto "=https" --tlsv1.2 --retry 5 -fsSL https://claude.ai/install.sh | bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc

###############################################################################
# Cleanup
apt-get clean
rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Create workspace directory.
mkdir /workspace
EOF


COPY scripts /root/initialization_scripts/
WORKDIR /workspace

ENTRYPOINT ["/root/initialization_scripts/entrypoint.sh"]
CMD ["/bin/bash"]
