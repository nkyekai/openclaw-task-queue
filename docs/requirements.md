# Requirements

This document lists the requirements for running the OpenClaw Task Queue system.

## Server Requirements

### Minimum

| Component | Requirement |
|-----------|-------------|
| OS | Linux (Ubuntu 20.04+, CentOS 8+, Alibaba Cloud Linux) |
| User | Root or user with write access to `QUEUE_DIR` |
| Bash | Version 4.0+ |
| SSH | OpenSSH client and server |
| Disk | 100MB free space |

### For Best Results

| Component | Recommended |
|-----------|-------------|
| Memory | 512MB+ available |
| CPU | 1 core dedicated to agent tasks |
| SSH | Key-based authentication configured |

### Required Utilities

These should be available by default, but verify:

```bash
# Check availability
which bash jq timeout ssh scp

# Install if missing (Debian/Ubuntu)
apt-get install jq coreutils openssh-client

# Install if missing (RHEL/CentOS/Alibaba Cloud)
yum install jq coreutils openssh-clients
```

## Client (Main Agent) Requirements

| Component | Requirement |
|-----------|-------------|
| OS | macOS, Linux, or Windows (WSL) |
| SSH | OpenSSH client |
| Bash | Version 4.0+ |
| Git | For cloning repository |

## Network Requirements

| Requirement | Details |
|-------------|---------|
| SSH Port | 22 (or custom port) |
| Connectivity | Main agent must reach server via SSH |
| Latency | Lower is better, but async design tolerates high latency |

## Security Requirements

### SSH Key Setup

1. Generate a dedicated SSH key for task distribution:

```bash
ssh-keygen -t ed25519 -f ~/.ssh/openclaw_task_key -N ""
```

2. Add public key to server's `~/.ssh/authorized_keys`:

```bash
cat ~/.ssh/openclaw_task_key.pub | ssh root@SERVER "mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys"
```

3. Use the key in scripts:

```bash
export SSH_KEY="$HOME/.ssh/openclaw_task_key"
```

### File Permissions

```bash
# On server - ensure queue directory is secure
chmod -R 700 /root/.openclaw/tasks
chmod 600 /root/.openclaw/tasks/.state/*

# On client - ensure SSH key is secure
chmod 600 ~/.ssh/openclaw_task_key
```

## Optional: Monitoring

For production, consider adding:

- [ ] Logrotate for worker logs
- [ ] Disk space monitoring
- [ ] SSH connection monitoring
- [ ] Alert on task failures
