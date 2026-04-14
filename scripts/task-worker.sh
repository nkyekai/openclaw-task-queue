#!/bin/bash
#===============================================
# OpenClaw Task Queue - Worker Agent
#
# This script polls the inbox for new tasks,
# executes them, and writes results to outbox.
#
# Designed to run via cron or as a systemd service.
#
# Usage: ./task-worker.sh [--once]
#===============================================

set -e

QUEUE_DIR="/root/.openclaw/tasks"
INBOX="$QUEUE_DIR/inbox"
OUTBOX="$QUEUE_DIR/outbox"
LOG_DIR="$QUEUE_DIR/logs"
STATE_FILE="$QUEUE_DIR/.state/state.json"

LOG_FILE="$LOG_DIR/worker-$(date +%Y-%m-%d).log"

#===============================================
# Helper Functions
#===============================================

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" | tee -a "$LOG_FILE"
}

log_error() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ERROR: $*" | tee -a "$LOG_FILE" >&2
}

get_task_id() {
    basename "$1" .json
}

update_state() {
    local task_id="$1"
    local status="$2"
    local error="$3"
    
    # Simple state update - in production, use jq for JSON manipulation
    local timestamp=$(date -u +%Y-%m-%dT%H:%M:%SZ)
    
    if [ "$status" = "running" ]; then
        log "State: Task $task_id is now RUNNING"
    elif [ "$status" = "completed" ]; then
        log "State: Task $task_id COMPLETED successfully"
    elif [ "$status" = "failed" ]; then
        log_error "State: Task $task_id FAILED - $error"
    fi
}

#===============================================
# Task Execution
#===============================================

execute_task() {
    local task_file="$1"
    local task_id=$(get_task_id "$task_file")
    
    log "=========================================="
    log "Processing task: $task_id"
    
    # Read task details
    if [ ! -f "$task_file" ]; then
        log_error "Task file not found: $task_file"
        return 1
    fi
    
    # Extract task info (basic parsing - in production use jq)
    local agent_type=$(grep '"agent_type"' "$task_file" 2>/dev/null | cut -d'"' -f4 || echo "unknown")
    local command=$(grep '"command"' "$task_file" 2>/dev/null | cut -d'"' -f4 || echo "")
    local timeout=$(grep '"timeout"' "$task_file" 2>/dev/null | grep -o '[0-9]*' || echo "3600")
    
    log "Agent type: $agent_type"
    log "Timeout: ${timeout}s"
    
    # Update state to running
    update_state "$task_id" "running"
    
    # Create result file
    local result_file="$OUTBOX/$task_id-result.json"
    local start_time=$(date -u +%Y-%m-%dT%H:%M:%SZ)
    
    # Execute the command with timeout
    local output=""
    local exit_code=0
    
    if [ -n "$command" ]; then
        log "Executing command..."
        output=$(timeout "$timeout" bash -c "$command" 2>&1) || exit_code=$?
    else
        # If no command, just mark as completed (for testing)
        output="Task received and acknowledged"
    fi
    
    local end_time=$(date -u +%Y-%m-%dT%H:%M:%SZ)
    
    # Write result
    cat > "$result_file" << EOF
{
  "task_id": "$task_id",
  "status": $([ $exit_code -eq 0 ] && echo '"completed"' || echo '"failed"'),
  "agent_type": "$agent_type",
  "started_at": "$start_time",
  "completed_at": "$end_time",
  "exit_code": $exit_code,
  "output": $(echo "$output" | head -100 | jq -Rs . 2>/dev/null || echo "\"$output\""),
  "error": $([ $exit_code -ne 0 ] && echo "\"Exit code: $exit_code\"" || echo "null")
}
EOF
    
    # Update state
    if [ $exit_code -eq 0 ]; then
        update_state "$task_id" "completed"
    else
        update_state "$task_id" "failed" "Exit code: $exit_code"
    fi
    
    # Remove task file from inbox
    rm "$task_file"
    
    log "Result written to: $result_file"
    log "=========================================="
    
    return $exit_code
}

#===============================================
# Main Loop
#===============================================

main() {
    # Ensure log directory exists
    mkdir -p "$LOG_DIR"
    
    log "----------------------------------------"
    log "Task Worker started"
    log "Queue directory: $QUEUE_DIR"
    log "----------------------------------------"
    
    # Check if inbox has tasks
    local task_count=$(ls -1 "$INBOX"/*.json 2>/dev/null | wc -l | tr -d ' ')
    
    if [ "$task_count" -eq 0 ]; then
        log "No tasks in inbox, exiting"
        exit 0
    fi
    
    log "Found $task_count task(s) in inbox"
    
    # Process each task
    for task_file in "$INBOX"/*.json; do
        if [ -f "$task_file" ]; then
            execute_task "$task_file" || true
        fi
    done
    
    log "All tasks processed"
}

#===============================================
# Continuous Mode (for systemd service)
#===============================================

continuous_mode() {
    mkdir -p "$LOG_DIR"
    log "----------------------------------------"
    log "Task Worker started in continuous mode"
    log "Polling interval: 30 seconds"
    log "----------------------------------------"
    
    while true; do
        task_count=$(ls -1 "$INBOX"/*.json 2>/dev/null | wc -l | tr -d ' ')
        
        if [ "$task_count" -gt 0 ]; then
            log "Found $task_count task(s)"
            for task_file in "$INBOX"/*.json; do
                if [ -f "$task_file" ]; then
                    execute_task "$task_file" || true
                fi
            done
        fi
        
        sleep 30
    done
}

#===============================================
# Entry Point
#===============================================

if [ "$1" = "--once" ]; then
    main
elif [ "$1" = "--continuous" ]; then
    continuous_mode
else
    echo "Usage: $0 [--once|--continuous]"
    echo "  --once       Process all tasks in inbox once and exit"
    echo "  --continuous Run continuously, polling every 30 seconds"
    exit 1
fi
