#!/bin/bash
#===============================================
# OpenClaw Task Queue - Server Setup
# 
# This script creates the task queue directory structure
# on the server. Run this once to set up.
#
# Usage: ./setup-server.sh
#===============================================

set -e

QUEUE_DIR="/root/.openclaw/tasks"

echo "Setting up OpenClaw Task Queue at: $QUEUE_DIR"

# Create directory structure
mkdir -p "$QUEUE_DIR/inbox"
mkdir -p "$QUEUE_DIR/outbox"
mkdir -p "$QUEUE_DIR/logs"
mkdir -p "$QUEUE_DIR/.state"

# Create state file
cat > "$QUEUE_DIR/.state/state.json" << 'EOF'
{
  "last_check": null,
  "running_tasks": [],
  "completed_tasks": [],
  "failed_tasks": []
}
EOF

# Create task result template
cat > "$QUEUE_DIR/.state/task_template.json" << 'EOF'
{
  "task_id": "",
  "status": "pending",
  "created_at": "",
  "started_at": null,
  "completed_at": null,
  "agent_type": "",
  "result": null,
  "error": null
}
EOF

# Make scripts executable
chmod +x "$(dirname "$0")/task-worker.sh"
chmod +x "$(dirname "$0")/send-task.sh"
chmod +x "$(dirname "$0")/check-results.sh"

echo ""
echo "✅ Task queue directory structure created!"
echo ""
echo "Directory structure:"
echo "  $QUEUE_DIR/"
echo "  ├── inbox/          # Tasks to be processed"
echo "  ├── outbox/         # Completed task results"
echo "  ├── logs/           # Execution logs"
echo "  └── .state/         # State tracking"
echo ""
echo "Next steps:"
echo "  1. Add cron job for task-worker.sh (see docs/cron-setup.md)"
echo "  2. Run task-worker.sh manually to test"
