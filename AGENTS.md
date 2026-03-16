# AGENTS.md

This file provides guidance to AI agents when working inside this container.

## What This Is

A **generic Docker dev sandbox** — a repo-agnostic development environment. The container has essential dev tools (git, gh, claude, ripgrep, jq, htop, tree) but **no language runtimes** (no Ruby, Node, Python, etc.). Install what you need per-project.

The application source is NOT pre-cloned. You clone whatever repo you need into `/workspace`.

## Container Layout

| Path | Purpose |
|---|---|
| `/workspace` | Persistent working directory (Docker volume). Clone your repo here. |
| `/root/.config/gh` | GitHub CLI config (Docker volume, persists across restarts). |
| `/root/.config/claude` | Claude CLI config (Docker volume, persists across restarts). |
| `/ssh-agent` | SSH agent socket (forwarded from host). |

## How to Start

### Terminal mode

```bash
# Start the container and wait for readiness (<5s)
docker compose up -d --wait

# Open an interactive shell
docker compose exec workspace bash
```

### IDE mode (VSCode / Cursor)

```
Cmd+Shift+P → "Dev Containers: Reopen in Container"
```

## Cloning a Repo

Inside the container:

```bash
cd /workspace
git clone git@github.com:org/repo.git .
```

If `/workspace` is non-empty, code is already there from a previous session — no need to clone again.

## Installing Language Runtimes

The image ships with `build-essential`, `cmake`, and `pkg-config`, so most runtime installs work out of the box.

### Node.js (via nodesource)

```bash
export NODE_MAJOR=24
curl -fsSL https://deb.nodesource.com/setup_${NODE_MAJOR}.x | bash -
apt-get install -y nodejs
```

### Ruby (via rbenv)

```bash
git clone https://github.com/rbenv/rbenv.git /usr/local/rbenv
git clone https://github.com/rbenv/ruby-build.git /usr/local/rbenv/plugins/ruby-build
export PATH="/usr/local/rbenv/bin:$PATH"
eval "$(rbenv init -)"
rbenv install 3.4.5
rbenv global 3.4.5
```

### Python (via uv)

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
source ~/.bashrc
uv python install 3.13
```


## Adding Services

Create a `docker-compose.override.yml` to add databases or other services:

```yaml
services:
  postgresql:
    image: postgres:15
    environment:
      POSTGRES_USER: dev
      POSTGRES_PASSWORD: dev
    volumes:
      - postgres-data:/var/lib/postgresql/data

  redis:
    image: redis:7

volumes:
  postgres-data:
```

Then restart: `docker compose up -d --wait`.

## Persistent State

- `docker compose stop` / `start` — preserves everything (installed packages + volumes).
- `docker compose down` / `up` — recreates container. Only volume-backed paths (`/workspace`, `/root/.config/gh`, `/root/.config/claude`) survive. Packages installed via `apt-get` are lost.
- `docker compose down -v` — destroys everything including volumes.

**Recommendation:** Use `stop/start` for daily use. Only `down/up` when the image changes.

## Multiple Instances

Clone this folder multiple times. Each clone gets its own Docker Compose project with separate volumes, networks, and containers.

## SSH Setup

The host's SSH agent is forwarded into the container — no keys are copied.

### Verify it works

```bash
ssh-add -l          # Should list your key
ssh -T git@github.com  # Should succeed
```

### Troubleshooting

```bash
# Check the agent is reachable inside the container
docker compose exec workspace ssh-add -l

# Test GitHub SSH connectivity
docker compose exec workspace ssh -T git@github.com
```
