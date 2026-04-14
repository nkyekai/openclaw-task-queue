# Cron Setup Guide

This guide shows how to set up the task worker to run automatically.

## Option 1: Cron (Recommended for Simple Setup)

### Step 1: Edit Crontab

```bash
crontab -e
```

### Step 2: Add Entry

Add this line to run the worker every minute:

```cron
* * * * * /root/openclaw-task-queue/scripts/task-worker.sh --once >> /root/.openclaw/tasks/logs/cron.log 2>&1
```

### Step 3: Verify

Check that cron is running:

```bash
# On Debian/Ubuntu
service cron status

# On RHEL/CentOS
systemctl status crond
```

### Log Rotation

Add to `/etc/logrotate.d/openclaw-task-queue`:

```
/root/.openclaw/tasks/logs/*.log {
    daily
    rotate 7
    compress
    delaycompress
    missingok
    notifempty
    create 0644 root root
}
```

## Option 2: Systemd Service (Recommended for Production)

### Service File

Create `/etc/systemd/system/openclaw-task-worker.service`:

```ini
[Unit]
Description=OpenClaw Task Queue Worker
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=/root/openclaw-task-queue/scripts
ExecStart=/root/openclaw-task-queue/scripts/task-worker.sh --continuous
Restart=always
RestartSec=10
StandardOutput=append:/root/.openclaw/tasks/logs/service.log
StandardError=append:/root/.openclaw/tasks/logs/service.log

[Install]
WantedBy=multi-user.target
```

### Enable and Start

```bash
# Reload systemd
systemctl daemon-reload

# Enable on boot
systemctl enable openclaw-task-worker

# Start now
systemctl start openclaw-task-worker

# Check status
systemctl status openclaw-task-worker
```

## Option 3: Watch Mode (For Development)

Run the worker continuously with 30-second polling:

```bash
./task-worker.sh --continuous
```

## Verifying Setup

### Test Cron

```bash
# Check if cron is running
ps aux | grep crond

# Manually trigger cron
run-parts /etc/cron.minutely/

# Check logs
tail -f /root/.openclaw/tasks/logs/cron.log
```

### Test Service

```bash
# Check status
systemctl status openclaw-task-worker

# View logs
journalctl -u openclaw-task-worker -f

# Restart
systemctl restart openclaw-task-worker
```

## Troubleshooting

### Cron Not Running?

```bash
# Start cron
service cron start  # Debian/Ubuntu
systemctl start crond  # RHEL/CentOS
```

### Service Won't Start?

```bash
# Check syntax
systemctl cat openclaw-task-worker

# View detailed logs
journalctl -xe -u openclaw-task-worker
```
