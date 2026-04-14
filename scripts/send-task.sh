#!/bin/bash
#===============================================
# OpenClaw Task Queue - Task Sender
#
# This script sends a task to the server's
# inbox queue via SSH.
#
# Usage: ./send-task.sh <server> <agent_type> <command> [timeout]
#
# Examples:
#   ./send-task.sh root@47.116.24.245 content-gen "generate article about X"
#   ./send-task.sh root@47.116.24.245 coder "deploy docker container"
#
#===============================================

set -e

usage() {
    echo "Usage: $0 <server> <agent_type> <command> [timeout]"
    echo ""
    echo "Arguments:"
    echo "  server      SSH connection string (e.g., root@47.116.24.245)"
    echo "  agent_type  Type of agent (content-gen, coder, kb-qa, etc.)"
    echo "  command     Command or task description to execute"
    echo "  timeout     Optional timeout in seconds (default: 3600)"
    exit 1
}

if [ $# -lt 3 ]; then
    usage
fi

SERVER="$1"
AGENT_TYPE="$2"
COMMAND="$3"
TIMEOUT="${4:-3600}"

SSH_KEY="${SSH_KEY:-$HOME/.ssh/id_ed25519}"
QUEUE_DIR="/root/.openclaw/tasks"

# Generate unique task ID
TASK_ID="task-$(date +%Y%m%d-%H%M%S)-$$"

# Create temporary task file
TASK_JSON=$(mktemp)
cat > "$TASK_JSON" << EOF
{
  "task_id": "$TASK_ID",
  "agent_type": "$AGENT_TYPE",
  "command": "$COMMAND",
  "timeout": $TIMEOUT,
  "created_at": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "created_by": "main-agent"
}
EOF

echo "Sending task: $TASK_ID"
echo "Agent type: $AGENT_TYPE"
echo "Command: $COMMAND"
echo "Timeout: ${TIMEOUT}s"
echo ""

# Copy task to server inbox
scp -i "$SSH_KEY" "$TASK_JSON" "$SERVER:$QUEUE_DIR/inbox/$TASK_ID.json"

# Clean up
rm -f "$TASK_JSON"

echo "✅ Task $TASK_ID sent successfully!"
echo ""
echo "To check results:"
echo "  ./check-results.sh $SERVER $TASK_ID"
