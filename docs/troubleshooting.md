# Troubleshooting

Common issues and their solutions.

## Task Sent But Not Executed

### Check 1: Server Accessibility

```bash
# Test SSH connection
ssh -i ~/.ssh/id_ed25519 root@47.116.24.245 "echo 'Connected'"

# Check if inbox exists
ssh -i ~/.ssh/id_ed25519 root@47.116.24.245 "ls -la /root/.openclaw/tasks/inbox/"
```

### Check 2: Task File Exists

```bash
# List inbox contents
ssh -i ~/.ssh/id_ed25519 root@47.116.24.245 "ls -la /root/.openclaw/tasks/inbox/"
```

### Check 3: Worker is Running

```bash
# Check cron
ssh -i ~/.ssh/id_ed25519 root@47.116.24.245 "crontab -l"

# Check systemd service (if using)
ssh -i ~/.ssh/id_ed25519 root@47.116.24.245 "systemctl status openclaw-task-worker"

# Manually run worker
ssh -i ~/.ssh/id_ed25519 root@47.116.24.245 "/root/openclaw-task-queue/scripts/task-worker.sh --once"
```

## SSH Authentication Fails

### Error: "Permission denied (publickey)"

1. Check SSH key is added to GitHub/Server:
```bash
cat ~/.ssh/id_ed25519_github.pub
# Copy and add to GitHub Settings > SSH Keys
```

2. Verify key is being used:
```bash
ssh -v -i ~/.ssh/id_ed25519_github git@github.com
```

3. Check key permissions:
```bash
chmod 600 ~/.ssh/id_ed25519_github
chmod 644 ~/.ssh/id_ed25519_github.pub
```

## Task Times Out

### Increase Timeout

```bash
./send-task.sh root@47.116.24.245 content-gen "Your command" 7200
#                                              ^ timeout in seconds (2 hours)
```

### Check Command Manually

```bash
# SSH to server and run command
ssh -i ~/.ssh/id_ed25519 root@47.116.24.245
# Then run your command manually to see errors
```

## Result File Not Created

### Check 1: Task Completed?

```bash
# See if task file still exists in inbox
ssh -i ~/.ssh/id_ed25519 root@47.116.24.245 "ls /root/.openclaw/tasks/inbox/"
```

### Check 2: Check Logs

```bash
# View worker logs
ssh -i ~/.ssh/id_ed25519 root@47.116.24.245 "tail -50 /root/.openclaw/tasks/logs/worker-$(date +%Y-%m-%d).log"
```

### Check 3: Outbox Exists?

```bash
ssh -i ~/.ssh/id_ed25519 root@47.116.24.245 "ls -la /root/.openclaw/tasks/outbox/"
```

## jq: command not found

### Install jq

```bash
# Debian/Ubuntu
apt-get install jq

# RHEL/CentOS
yum install jq

# macOS
brew install jq
```

## Need Help?

- Check logs in `/root/.openclaw/tasks/logs/`
- Run worker with `--once` for single execution
- Review [docs/](docs/) for more details
