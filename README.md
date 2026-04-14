# OpenClaw Task Queue

A lightweight task queue system for OpenClaw multi-agent deployments. Enables a main agent on one machine to distribute tasks to agent workers on remote servers via SSH.

## 🎯 What It Does

```
Main Agent (Mac)                    Server (Remote)
     │                                    │
     │  send-task.sh ──SSH───────────────►│  inbox/
     │                                    │       │
     │                                    │  task-worker.sh (cron)
     │                                    │       │
     │  check-results.sh ◄──SSH──────────│  outbox/
     │                                    │
```

## ✨ Features

- **Lightweight**: No Docker, no database, just files and SSH
- **Agent Agnostic**: Works with any agent type (content-gen, coder, kb-qa, etc.)
- **Simple**: File-based queue with JSON task definitions
- **Observable**: Task state tracked, logs written to disk
- **Secure**: All communication over SSH with key authentication

## 📋 Requirements

- SSH access to remote server (key-based auth)
- Bash on both machines
- `jq` for JSON parsing (on server)
- `timeout` utility (coreutils)

See [docs/requirements.md](docs/requirements.md) for detailed requirements.

## 🚀 Quick Start

### 1. Server Setup

SSH to your server and run:

```bash
# Create task queue directories
mkdir -p /root/.openclaw/tasks/{inbox,outbox,logs,.state}

# Download scripts (or copy manually)
git clone https://github.com/YOUR_USER/openclaw-task-queue.git
cd openclaw-task-queue/scripts

# Make executable
chmod +x *.sh

# Test setup
./task-worker.sh --once
```

### 2. Configure Cron (Recommended)

```bash
# Edit crontab
crontab -e

# Add this line to poll every minute
* * * * * /path/to/scripts/task-worker.sh --once >> /root/.openclaw/tasks/logs/cron.log 2>&1
```

See [docs/cron-setup.md](docs/cron-setup.md) for systemd service option.

### 3. Send a Task

From your local machine:

```bash
./send-task.sh root@47.116.24.245 content-gen "Generate an article about AI agents"

# Check result
./check-results.sh root@47.116.24.245 task-20260414-143000-12345
```

## 📁 Directory Structure

```
/root/.openclaw/tasks/
├── inbox/           # Tasks to process (created by send-task.sh)
│   └── task-*.json
├── outbox/         # Completed results (created by task-worker.sh)
│   └── task-*-result.json
├── logs/           # Worker logs
│   └── worker-YYYY-MM-DD.log
└── .state/         # State tracking (optional)
```

## 🔧 Configuration

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `SSH_KEY` | `~/.ssh/id_ed25519` | SSH key for connections |
| `QUEUE_DIR` | `/root/.openclaw/tasks` | Queue directory on server |

### Task JSON Format

```json
{
  "task_id": "task-20260414-143000-12345",
  "agent_type": "content-gen",
  "command": "echo 'Hello World'",
  "timeout": 3600,
  "created_at": "2026-04-14T06:30:00Z",
  "created_by": "main-agent"
}
```

## 🤝 Integration with OpenClaw

This system is designed to be called by your main OpenClaw agent. Example integration:

```bash
# In your main agent, when user requests content generation:
ssh -i ~/.ssh/id_ed25519 root@47.116.24.245 \
  "echo '{\"task_id\":\"$TASK_ID\",\"agent_type\":\"content-gen\",\"command\":\"...\",\"timeout\":3600}' > /root/.openclaw/tasks/inbox/$TASK_ID.json"

# Or use the provided helper script:
./send-task.sh root@47.116.24.245 content-gen "Your task here"
```

## 📚 Documentation

- [Quick Start](docs/quick-start.md) - Detailed setup guide
- [Cron Setup](docs/cron-setup.md) - Automating the worker
- [Requirements](docs/requirements.md) - System requirements
- [Troubleshooting](docs/troubleshooting.md) - Common issues

## 🛡️ Security Considerations

1. **SSH Keys**: Use dedicated SSH keys with passphrase
2. **Permissions**: Ensure queue directory is only accessible by the agent user
3. **Commands**: The worker executes arbitrary commands - restrict SSH access appropriately
4. **Timeouts**: Always set appropriate timeouts to prevent runaway tasks

## 📝 License

MIT

## 🤖 For Your Main Agent

Add this to your main agent's AGENTS.md or memory:

```markdown
## Task Distribution

When user requests tasks that need remote execution:
1. Use `send-task.sh` to queue tasks on remote server
2. Poll `check-results.sh` or wait for file notification
3. Parse JSON results from outbox/

Server: root@47.116.24.245
Queue: /root/.openclaw/tasks/
SSH Key: ~/.ssh/id_ed25519
```

## 🙏 Acknowledgments

Built for the OpenClaw community to enable lightweight multi-agent orchestration.
