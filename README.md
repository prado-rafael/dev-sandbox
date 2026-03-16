# Dev Sandbox

A generic, repo-agnostic Docker development environment. Clone any GitHub repo inside and work on it with full SSH agent forwarding, git config, and IDE support.

## Quick Start (macOS)

```bash
# 1. (Optional) Create .env for custom port config
cp .env.example.macos .env

# 2. Build and start
docker compose up -d --wait

# 3. Enter the container
docker compose exec workspace bash

# 4. Clone your repo
cd /workspace
git clone git@github.com:your-org/your-repo.git .
```

## Quick Start (Linux)

```bash
# 1. Create .env (required for SSH agent path)
cp .env.example.linux .env
# Edit .env and set SSH_AUTH_SOCK_HOST to your host's SSH_AUTH_SOCK

# 2. Build and start
docker compose up -d --wait

# 3. Enter the container
docker compose exec workspace bash
```

## IDE Mode (VSCode / Cursor)

Open this folder in your IDE, then:

```
Cmd+Shift+P → "Dev Containers: Reopen in Container"
```

The IDE builds the image, starts the container, and connects automatically. Extensions and settings are configured via `.devcontainer.json`.

## What's Included

The container ships with essential dev tools but **no language runtimes**:

| Category | Tools |
|---|---|
| Build | `build-essential`, `cmake`, `pkg-config` |
| Dev tools | `git`, `gh` (GitHub CLI), `claude` (Claude CLI), `ripgrep`, `jq`, `htop`, `tree` |
| Editors | `nano` |
| Utilities | `curl`, `wget`, `unzip`, `zip`, `less`, `sudo` |

Install language runtimes per-project as needed — see [AGENTS.md](AGENTS.md) for copy-paste install commands for Node, Ruby, Python, Go, and Rust.

## Adding Services

Create a `docker-compose.override.yml` to add databases, caches, or other services alongside the workspace container. See [AGENTS.md](AGENTS.md) for examples.

## Running Multiple Instances

Clone this folder multiple times and set unique `PORT_*` values in each `.env`. Each clone gets its own isolated Docker Compose project with separate volumes and networks.

## Container Lifecycle

| Command | Effect |
|---|---|
| `docker compose stop` / `start` | Preserves everything (installed packages + volumes). Use for daily work. |
| `docker compose down` / `up` | Recreates container. Only volumes survive (`/workspace`, CLI configs). |
| `docker compose down -v` | Full reset — destroys everything including workspace volume. |

## SSH Setup

The host's SSH agent is forwarded into the container via bind mount. Ensure your SSH key is loaded:

```bash
# Verify the agent has a key
ssh-add -l

# If empty, add your key
ssh-add ~/.ssh/id_ed25519
```

**macOS**: Works out of the box with Docker Desktop (uses `/run/host-services/ssh-auth.sock`).

**Linux**: Set `SSH_AUTH_SOCK_HOST` in `.env` to the output of `echo $SSH_AUTH_SOCK` on the host.

## Requirements

- Docker Desktop 4.27+ (or Docker Engine 25.0+ with Compose plugin v2.24+)
- SSH key loaded in the host's SSH agent
