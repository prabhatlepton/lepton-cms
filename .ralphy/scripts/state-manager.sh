#!/usr/bin/env bash
# Ralph State Manager - Handles state persistence for resumability
# Tracks current ticket, workflow step, and error state

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RALPHY_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PROJECT_ROOT="$(cd "$RALPHY_DIR/.." && pwd)"

# State file location
STATE_FILE="$PROJECT_ROOT/.ralph-state.json"
PROGRESS_FILE="$PROJECT_ROOT/progress.txt"

# Workflow steps in order
WORKFLOW_STEPS=("synced" "branched" "jira_started" "implemented" "tested" "committed" "pushed" "pr_created" "jira_completed" "done")

# Initialize state file if not exists
init_state() {
    if [[ ! -f "$STATE_FILE" ]]; then
        echo '{
  "version": "1.0",
  "currentTicket": null,
  "currentStep": null,
  "startedAt": null,
  "lastUpdated": null,
  "lastError": null,
  "retryCount": 0,
  "completedTickets": [],
  "failedTickets": []
}' > "$STATE_FILE"
    fi
}

# Get current state
get_state() {
    init_state
    cat "$STATE_FILE"
}

# Get specific field from state
get_state_field() {
    local field="$1"
    init_state
    jq -r ".$field // empty" "$STATE_FILE"
}

# Update state with new values
update_state() {
    local updates="$1"
    init_state
    local now=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    jq --arg now "$now" ". + {lastUpdated: \$now} + $updates" "$STATE_FILE" > "$STATE_FILE.tmp" && mv "$STATE_FILE.tmp" "$STATE_FILE"
}

# Start working on a ticket
start_ticket() {
    local ticket_id="$1"
    local now=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

    update_state "{\"currentTicket\": \"$ticket_id\", \"currentStep\": \"started\", \"startedAt\": \"$now\", \"lastError\": null, \"retryCount\": 0}"

    log_progress "Started working on $ticket_id"
}

# Update workflow step
set_step() {
    local step="$1"
    update_state "{\"currentStep\": \"$step\"}"
    log_progress "  [$step] completed"
}

# Record an error
record_error() {
    local error_msg="$1"
    local current_retry=$(get_state_field "retryCount")
    local new_retry=$((current_retry + 1))

    # Escape the error message for JSON
    local escaped_error=$(echo "$error_msg" | jq -Rs '.')

    update_state "{\"lastError\": $escaped_error, \"retryCount\": $new_retry}"

    log_progress "  ERROR: $error_msg (retry $new_retry)"
}

# Complete a ticket successfully
complete_ticket() {
    local ticket_id="$1"
    local pr_url="${2:-}"
    local now=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

    # Add to completed list
    local completed=$(jq -c --arg id "$ticket_id" --arg pr "$pr_url" --arg time "$now" \
        '.completedTickets + [{id: $id, pr: $pr, completedAt: $time}]' "$STATE_FILE")

    update_state "{\"currentTicket\": null, \"currentStep\": null, \"startedAt\": null, \"lastError\": null, \"retryCount\": 0, \"completedTickets\": $completed}"

    log_progress "Completed $ticket_id${pr_url:+ (PR: $pr_url)}"
}

# Mark a ticket as failed (after max retries)
fail_ticket() {
    local ticket_id="$1"
    local error_msg="$2"
    local step=$(get_state_field "currentStep")
    local now=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

    # Escape error for JSON
    local escaped_error=$(echo "$error_msg" | jq -Rs '.')

    # Add to failed list
    local failed=$(jq -c --arg id "$ticket_id" --arg step "$step" --arg error "$error_msg" --arg time "$now" \
        '.failedTickets + [{id: $id, failedAt: $time, step: $step, error: $error}]' "$STATE_FILE")

    update_state "{\"currentTicket\": null, \"currentStep\": null, \"startedAt\": null, \"lastError\": null, \"retryCount\": 0, \"failedTickets\": $failed}"

    log_progress "FAILED $ticket_id at step '$step': $error_msg"
}

# Check if we have a ticket in progress
has_in_progress_ticket() {
    local current=$(get_state_field "currentTicket")
    [[ -n "$current" && "$current" != "null" ]]
}

# Get in-progress ticket details
get_in_progress() {
    if has_in_progress_ticket; then
        jq '{ticket: .currentTicket, step: .currentStep, startedAt: .startedAt, lastError: .lastError, retryCount: .retryCount}' "$STATE_FILE"
    else
        echo "null"
    fi
}

# Check if a ticket was already completed
is_ticket_completed() {
    local ticket_id="$1"
    init_state
    local found=$(jq -r --arg id "$ticket_id" '.completedTickets[] | select(.id == $id) | .id' "$STATE_FILE" 2>/dev/null)
    [[ -n "$found" ]]
}

# Log to progress file
log_progress() {
    local msg="$1"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[$timestamp] $msg" >> "$PROGRESS_FILE"
}

# Show current state summary
show_state() {
    init_state
    echo ""
    echo "Ralph State Summary"
    echo "==================="

    local current=$(get_state_field "currentTicket")
    if [[ -n "$current" && "$current" != "null" ]]; then
        echo "In Progress: $current"
        echo "  Step: $(get_state_field "currentStep")"
        echo "  Started: $(get_state_field "startedAt")"
        local error=$(get_state_field "lastError")
        if [[ -n "$error" && "$error" != "null" ]]; then
            echo "  Last Error: $error"
            echo "  Retry Count: $(get_state_field "retryCount")"
        fi
    else
        echo "In Progress: None"
    fi

    local completed_count=$(jq '.completedTickets | length' "$STATE_FILE")
    local failed_count=$(jq '.failedTickets | length' "$STATE_FILE")

    echo ""
    echo "Completed: $completed_count tickets"
    if [[ "$completed_count" -gt 0 ]]; then
        jq -r '.completedTickets[] | "  - \(.id) (\(.completedAt))"' "$STATE_FILE"
    fi

    echo ""
    echo "Failed: $failed_count tickets"
    if [[ "$failed_count" -gt 0 ]]; then
        jq -r '.failedTickets[] | "  - \(.id) at \(.step): \(.error)"' "$STATE_FILE"
    fi
}

# Reset state (clear everything)
reset_state() {
    rm -f "$STATE_FILE"
    init_state
    echo "# Development Progress" > "$PROGRESS_FILE"
    log_progress "State reset"
}

# Clear only the in-progress ticket (keep history)
clear_in_progress() {
    update_state "{\"currentTicket\": null, \"currentStep\": null, \"startedAt\": null, \"lastError\": null, \"retryCount\": 0}"
}

# Main - only run if executed directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    case "${1:-show}" in
        init)
            init_state
            echo "State initialized"
            ;;
        show|status)
            show_state
            ;;
        reset)
            reset_state
            echo "State reset"
            ;;
        clear)
            clear_in_progress
            echo "In-progress cleared"
            ;;
        *)
            echo "Usage: state-manager.sh [init|show|reset|clear]"
            ;;
    esac
fi
