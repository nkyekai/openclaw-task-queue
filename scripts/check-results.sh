#!/bin/bash
#===============================================
# OpenClaw Task Queue - Result Checker
#
# This script checks for task results in the
# server's outbox queue via SSH.
#
# Usage: ./check-results.sh <server> [task_id]
#
# Examples:
#   ./check-results.sh root@47.116.24.245
#   ./check-results.sh root@47.116.24.245 task-20260414-143000-12345
#
#===============================================

set -e

SERVER="$1"
TASK_ID="$2"
SSH_KEY="${SSH_KEY:-$HOME/.ssh/id_ed25519}"
QUEUE_DIR="/root/.openclaw/tasks"

if [ -z "$SERVER" ]; then
    echo "Usage: $0 <server> [task_id]"
    echo ""
    echo "Arguments:"
    echo "  server   SSH connection string"
    echo "  task_id  Optional specific task ID to check"
    exit 1
fi

echo "Checking results on $SERVER..."
echo ""

if [ -n "$TASK_ID" ]; then
    # Check specific task
    RESULT_FILE="$QUEUE_DIR/outbox/$TASK_ID-result.json"
    
    echo "Fetching result for task: $TASK_ID"
    ssh -i "$SSH_KEY" "$SERVER" "cat $RESULT_FILE 2>/dev/null" | jq '.' || {
        echo "Task not found or result not ready"
        exit 1
    }
else
    # List all results
    echo "Recent completed tasks:"
    echo ""
    ssh -i "$SSH_KEY" "$SERVER" "ls -lt $QUEUE_DIR/outbox/*.json 2>/dev/null | head -10" | while read -r line; do
        echo "  $line"
    done
fi
