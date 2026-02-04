#!/usr/bin/env bash
# Ralph with Jira Integration - Autonomous Development Loop
# Supports: Backend (Spring Boot) and Frontend (React)

set -e

# Ensure bash 4+ for lowercase conversion
if ((BASH_VERSINFO[0] < 4)); then
    if [[ -x /opt/homebrew/bin/bash ]]; then
        exec /opt/homebrew/bin/bash "$0" "$@"
    elif [[ -x /usr/local/bin/bash ]]; then
        exec /usr/local/bin/bash "$0" "$@"
    else
        echo "Error: This script requires bash 4+. Install with: brew install bash"
        exit 1
    fi
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RALPHY_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PROJECT_ROOT="$(cd "$RALPHY_DIR/.." && pwd)"

# Source user's shell environment for JAVA_HOME and PATH
# This ensures proper Java configuration for Lombok/Maven
if [[ -f "$HOME/.bashrc" ]]; then
    source "$HOME/.bashrc" 2>/dev/null || true
elif [[ -f "$HOME/.zshrc" ]]; then
    source "$HOME/.zshrc" 2>/dev/null || true
fi

# Source the jira-sync functions
source "$SCRIPT_DIR/jira-sync.sh" 2>/dev/null || true

# Source preflight checks and auto-fix functions
source "$SCRIPT_DIR/preflight.sh" 2>/dev/null || true

# Source state manager for resumability
source "$SCRIPT_DIR/state-manager.sh" 2>/dev/null || true

# Default configuration
MAX_ITERATIONS=50  # High enough to complete most sprints
PRD_FILE="prd.json"
PROGRESS_FILE="progress.txt"
STATE_FILE=".ralph-state.json"
AUTO_PUSH=true
AUTO_TRANSITION=true
AUTO_FIX=true
DRY_RUN=false
SKIP_PREFLIGHT=false
INCLUDE_EPICS="${INCLUDE_EPICS:-false}"  # Can be set via env var or --include-epics flag

# Project type detection
PROJECT_TYPE=""  # backend, frontend, or fullstack

# Jira filters
JIRA_ASSIGNEE_FILTER="${JIRA_ASSIGNEE:-}"
JIRA_SPRINT_FILTER="${JIRA_SPRINT:-}"

# Retry configuration
MAX_RETRIES=3
RETRY_DELAY=10
RETRY_BACKOFF=2

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

print_header() {
    echo ""
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${NC}  🤖 ${BLUE}Ralph${NC} - Autonomous Development Agent                      ${CYAN}║${NC}"
    echo -e "${CYAN}║${NC}     Jira → Implement → Test → Push → PR → QA                 ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════╝${NC}"

    if [[ -n "${JIRA_ASSIGNEE_FILTER:-}" ]] || [[ -n "${JIRA_SPRINT_FILTER:-}" ]]; then
        echo ""
        echo -e "${BLUE}🔍 Active Filters:${NC}"
        [[ -n "${JIRA_ASSIGNEE_FILTER:-}" ]] && echo -e "   ${GREEN}👤${NC} Assignee: ${JIRA_ASSIGNEE_FILTER}"
        [[ -n "${JIRA_SPRINT_FILTER:-}" ]] && echo -e "   ${GREEN}🏃${NC} Sprint: ${JIRA_SPRINT_FILTER}"
    fi
    echo ""
}

# ═══════════════════════════════════════════════════════════════════════════════
# RETRY MECHANISM
# ═══════════════════════════════════════════════════════════════════════════════

retry_with_backoff() {
    local description="$1"
    shift
    local cmd=("$@")
    local attempt=1
    local delay=$RETRY_DELAY

    while [[ $attempt -le $MAX_RETRIES ]]; do
        echo -e "${BLUE}   [Attempt $attempt/$MAX_RETRIES] $description${NC}"
        if "${cmd[@]}"; then
            return 0
        fi
        local exit_code=$?
        if [[ $attempt -lt $MAX_RETRIES ]]; then
            echo -e "${YELLOW}   ⚠️  Failed (exit code: $exit_code). Retrying in ${delay}s...${NC}"
            sleep $delay
            delay=$((delay * RETRY_BACKOFF))
            ((attempt++))
        else
            echo -e "${RED}   ❌ Failed after $MAX_RETRIES attempts${NC}"
            return 1
        fi
    done
    return 1
}

git_push_with_retry() {
    local branch="$1"
    retry_with_backoff "Pushing to origin/$branch" git push -u origin "$branch"
}

create_pr_with_retry() {
    local title="$1"
    local body="$2"
    local base="${3:-main}"
    local pr_url=""
    local attempt=1
    local delay=$RETRY_DELAY

    while [[ $attempt -le $MAX_RETRIES ]]; do
        echo -e "${BLUE}   [Attempt $attempt/$MAX_RETRIES] Creating Pull Request${NC}" >&2
        local output=$(gh pr create --title "$title" --body "$body" --base "$base" 2>&1)
        local exit_code=$?

        # Extract URL from output (it might be mixed with other text)
        pr_url=$(echo "$output" | grep -oE 'https://github\.com/[^[:space:]]+/pull/[0-9]+' | head -1)

        if [[ $exit_code -eq 0 ]] && [[ -n "$pr_url" ]]; then
            echo "$pr_url"
            return 0
        fi

        # Check if PR already exists
        if echo "$output" | grep -qi "already exists"; then
            pr_url=$(gh pr view --json url -q '.url' 2>/dev/null || echo "")
            if [[ -n "$pr_url" ]]; then
                echo "$pr_url"
                return 0
            fi
        fi

        if [[ $attempt -lt $MAX_RETRIES ]]; then
            echo -e "${YELLOW}   ⚠️  PR creation failed. Retrying in ${delay}s...${NC}" >&2
            sleep $delay
            delay=$((delay * RETRY_BACKOFF))
            ((attempt++))
        else
            echo -e "${RED}   ❌ PR creation failed after $MAX_RETRIES attempts${NC}" >&2
            return 1
        fi
    done
    return 1
}

jira_api_with_retry() {
    local method="$1"
    local endpoint="$2"
    local data="${3:-}"
    local attempt=1
    local delay=$RETRY_DELAY
    local auth=$(echo -n "$JIRA_EMAIL:$JIRA_API_TOKEN" | base64)
    local url="$JIRA_BASE_URL/rest/api/3$endpoint"

    while [[ $attempt -le $MAX_RETRIES ]]; do
        local response
        if [[ -n "$data" ]]; then
            response=$(curl -s -w "\n%{http_code}" -X "$method" "$url" \
                -H "Authorization: Basic $auth" \
                -H "Content-Type: application/json" \
                -d "$data" 2>&1)
        else
            response=$(curl -s -w "\n%{http_code}" -X "$method" "$url" \
                -H "Authorization: Basic $auth" \
                -H "Content-Type: application/json" 2>&1)
        fi

        local http_code=$(echo "$response" | tail -1)
        local body=$(echo "$response" | sed '$d')

        if [[ "$http_code" =~ ^2[0-9][0-9]$ ]]; then
            echo "$body"
            return 0
        fi

        if [[ "$http_code" == "401" ]] || [[ "$http_code" == "403" ]]; then
            echo -e "${RED}   ❌ Authentication error (HTTP $http_code)${NC}" >&2
            echo "$body"
            return 1
        fi

        if [[ $attempt -lt $MAX_RETRIES ]]; then
            echo -e "${YELLOW}   ⚠️  Jira API error (HTTP $http_code). Retrying in ${delay}s...${NC}" >&2
            sleep $delay
            delay=$((delay * RETRY_BACKOFF))
            ((attempt++))
        else
            echo -e "${RED}   ❌ Jira API failed after $MAX_RETRIES attempts${NC}" >&2
            echo "$body"
            return 1
        fi
    done
    return 1
}

# ═══════════════════════════════════════════════════════════════════════════════
# PROJECT TYPE DETECTION
# ═══════════════════════════════════════════════════════════════════════════════

detect_project_type() {
    local has_backend=false
    local has_frontend=false

    # Check for backend
    if [[ -f "$PROJECT_ROOT/backend/pom.xml" ]] || [[ -f "$PROJECT_ROOT/pom.xml" ]]; then
        has_backend=true
    fi

    # Check for frontend
    if [[ -f "$PROJECT_ROOT/frontend/package.json" ]] || [[ -f "$PROJECT_ROOT/package.json" ]]; then
        has_frontend=true
    fi

    if [[ "$has_backend" == "true" ]] && [[ "$has_frontend" == "true" ]]; then
        PROJECT_TYPE="fullstack"
    elif [[ "$has_backend" == "true" ]]; then
        PROJECT_TYPE="backend"
    elif [[ "$has_frontend" == "true" ]]; then
        PROJECT_TYPE="frontend"
    else
        PROJECT_TYPE="unknown"
    fi

    echo "$PROJECT_TYPE"
}

get_backend_dir() {
    if [[ -f "$PROJECT_ROOT/backend/pom.xml" ]]; then
        echo "$PROJECT_ROOT/backend"
    elif [[ -f "$PROJECT_ROOT/pom.xml" ]]; then
        echo "$PROJECT_ROOT"
    fi
}

get_frontend_dir() {
    if [[ -f "$PROJECT_ROOT/frontend/package.json" ]]; then
        echo "$PROJECT_ROOT/frontend"
    elif [[ -f "$PROJECT_ROOT/package.json" ]]; then
        echo "$PROJECT_ROOT"
    fi
}

# ═══════════════════════════════════════════════════════════════════════════════
# BOOTSTRAP PROJECT
# ═══════════════════════════════════════════════════════════════════════════════

bootstrap_project() {
    local templates_dir="$RALPHY_DIR/templates"

    if [[ ! -d "$templates_dir" ]]; then
        echo -e "${YELLOW}⚠️  No templates directory found${NC}"
        return 0
    fi

    local bootstrapped=false

    # Bootstrap backend if not exists
    if [[ ! -f "$PROJECT_ROOT/backend/pom.xml" ]] && [[ ! -f "$PROJECT_ROOT/pom.xml" ]]; then
        if [[ -d "$templates_dir/backend" ]]; then
            echo -e "${BLUE}📦 Bootstrapping backend...${NC}"
            cp -r "$templates_dir/backend" "$PROJECT_ROOT/"

            # Replace placeholders
            local app_name="${APP_NAME:-myapp}"
            local group="${GROUP:-example}"
            local package="${PACKAGE:-app}"

            find "$PROJECT_ROOT/backend" -type f \( -name "*.xml" -o -name "*.yml" -o -name "*.java" \) | while read file; do
                sed -i '' \
                    -e "s/__APP_NAME__/$app_name/g" \
                    -e "s/__APP_TITLE__/${app_name^}/g" \
                    -e "s/__GROUP__/$group/g" \
                    -e "s/__PACKAGE__/$package/g" \
                    -e "s/__DB_NAME__/${app_name}_db/g" \
                    -e "s/__APP_DESCRIPTION__/Backend API/g" \
                    "$file" 2>/dev/null || true
            done

            # Rename directories
            if [[ -d "$PROJECT_ROOT/backend/src/main/java/com/__GROUP__" ]]; then
                mv "$PROJECT_ROOT/backend/src/main/java/com/__GROUP__" "$PROJECT_ROOT/backend/src/main/java/com/$group"
            fi
            if [[ -d "$PROJECT_ROOT/backend/src/main/java/com/$group/__PACKAGE__" ]]; then
                mv "$PROJECT_ROOT/backend/src/main/java/com/$group/__PACKAGE__" "$PROJECT_ROOT/backend/src/main/java/com/$group/$package"
            fi
            if [[ -d "$PROJECT_ROOT/backend/src/test/java/com/__GROUP__" ]]; then
                mv "$PROJECT_ROOT/backend/src/test/java/com/__GROUP__" "$PROJECT_ROOT/backend/src/test/java/com/$group"
            fi
            if [[ -d "$PROJECT_ROOT/backend/src/test/java/com/$group/__PACKAGE__" ]]; then
                mv "$PROJECT_ROOT/backend/src/test/java/com/$group/__PACKAGE__" "$PROJECT_ROOT/backend/src/test/java/com/$group/$package"
            fi

            echo -e "${GREEN}   ✅ Created backend/${NC}"
            bootstrapped=true
        fi
    fi

    # Bootstrap frontend if not exists
    if [[ ! -f "$PROJECT_ROOT/frontend/package.json" ]] && [[ ! -f "$PROJECT_ROOT/package.json" ]]; then
        if [[ -d "$templates_dir/frontend" ]]; then
            echo -e "${BLUE}📦 Bootstrapping frontend...${NC}"
            cp -r "$templates_dir/frontend" "$PROJECT_ROOT/"

            local app_name="${APP_NAME:-myapp}"

            find "$PROJECT_ROOT/frontend" -type f \( -name "*.json" -o -name "*.tsx" -o -name "*.ts" \) | while read file; do
                sed -i '' \
                    -e "s/__APP_NAME__/$app_name/g" \
                    -e "s/__APP_TITLE__/${app_name^}/g" \
                    "$file" 2>/dev/null || true
            done

            echo -e "${GREEN}   ✅ Created frontend/${NC}"

            # Install npm dependencies
            echo -e "${BLUE}📦 Installing frontend dependencies...${NC}"
            (cd "$PROJECT_ROOT/frontend" && npm install --silent) || {
                echo -e "${YELLOW}⚠️  npm install failed, continuing anyway${NC}"
            }
            echo -e "${GREEN}   ✅ Frontend dependencies installed${NC}"

            bootstrapped=true
        fi
    fi

    if [[ "$bootstrapped" == "true" ]]; then
        echo ""
        echo -e "${GREEN}╔═══════════════════════════════════════════════════════════════╗${NC}"
        echo -e "${GREEN}║  ✅ Project structure bootstrapped!                           ║${NC}"
        echo -e "${GREEN}╚═══════════════════════════════════════════════════════════════╝${NC}"
        echo ""
    fi

    return 0
}

# ═══════════════════════════════════════════════════════════════════════════════
# PARSE ARGUMENTS
# ═══════════════════════════════════════════════════════════════════════════════

while [[ $# -gt 0 ]]; do
    case $1 in
        --project|-p)
            JIRA_PROJECT_KEY="$2"
            shift 2
            ;;
        --assignee|-a)
            JIRA_ASSIGNEE_FILTER="$2"
            shift 2
            ;;
        --sprint)
            JIRA_SPRINT_FILTER="$2"
            shift 2
            ;;
        --my-tickets)
            JIRA_ASSIGNEE_FILTER="me"
            shift
            ;;
        --active-sprint)
            JIRA_SPRINT_FILTER="active"
            shift
            ;;
        --max|-m)
            MAX_ITERATIONS="$2"
            shift 2
            ;;
        --no-push)
            AUTO_PUSH=false
            shift
            ;;
        --no-transition)
            AUTO_TRANSITION=false
            shift
            ;;
        --sync-only)
            SYNC_ONLY=true
            shift
            ;;
        --retries)
            MAX_RETRIES="$2"
            shift 2
            ;;
        --retry-delay)
            RETRY_DELAY="$2"
            shift 2
            ;;
        --backend-only)
            PROJECT_TYPE="backend"
            shift
            ;;
        --frontend-only)
            PROJECT_TYPE="frontend"
            shift
            ;;
        --dry-run)
            DRY_RUN=true
            shift
            ;;
        --no-auto-fix)
            AUTO_FIX=false
            shift
            ;;
        --skip-preflight)
            SKIP_PREFLIGHT=true
            shift
            ;;
        --show-state|--status)
            source "$SCRIPT_DIR/state-manager.sh" 2>/dev/null
            show_state
            exit 0
            ;;
        --reset-state)
            source "$SCRIPT_DIR/state-manager.sh" 2>/dev/null
            reset_state
            echo -e "${GREEN}✅ State reset${NC}"
            exit 0
            ;;
        --clear-in-progress)
            source "$SCRIPT_DIR/state-manager.sh" 2>/dev/null
            clear_in_progress
            echo -e "${GREEN}✅ Cleared in-progress ticket${NC}"
            exit 0
            ;;
        --include-epics)
            INCLUDE_EPICS=true
            export INCLUDE_EPICS
            shift
            ;;
        -h|--help)
            echo "Ralph - Autonomous Development Agent"
            echo ""
            echo "Usage: ralph-jira.sh [OPTIONS]"
            echo ""
            echo "Ticket Filters:"
            echo "  -a, --assignee <user>  Filter by assignee (email, 'me')"
            echo "  --sprint <name>        Filter by sprint ('active', 'future', or name)"
            echo "  --my-tickets           Shorthand for --assignee me"
            echo "  --active-sprint        Shorthand for --sprint active"
            echo "  --include-epics        Include Epic issue types (excluded by default)"
            echo ""
            echo "Project Options:"
            echo "  --backend-only         Only work on backend code"
            echo "  --frontend-only        Only work on frontend code"
            echo ""
            echo "Retry Options:"
            echo "  --retries <n>          Max retry attempts (default: 3)"
            echo "  --retry-delay <sec>    Initial delay between retries (default: 10)"
            echo ""
            echo "Safety Options:"
            echo "  --dry-run              Validate everything without making changes"
            echo "  --no-auto-fix          Don't auto-fix detected issues"
            echo "  --skip-preflight       Skip pre-flight checks"
            echo ""
            echo "State Management:"
            echo "  --show-state           Show current state (in-progress, completed, failed)"
            echo "  --reset-state          Reset all state (clear history)"
            echo "  --clear-in-progress    Clear only the in-progress ticket (keep history)"
            echo ""
            echo "Other Options:"
            echo "  -p, --project <key>    Jira project key"
            echo "  -m, --max <n>          Maximum iterations (default: 10)"
            echo "  --no-push              Don't push to GitHub"
            echo "  --sync-only            Only sync, don't implement"
            echo ""
            echo "Retry Behavior:"
            echo "  Ralph automatically retries on transient failures:"
            echo "  - Git push (network/SSH issues)"
            echo "  - GitHub PR creation (API errors)"
            echo "  - Jira API (rate limits, timeouts)"
            echo "  Uses exponential backoff: delay doubles after each retry"
            echo ""
            echo "Examples:"
            echo "  # Your tickets from active sprint"
            echo "  ./ralph-jira.sh --my-tickets --active-sprint"
            echo ""
            echo "  # Specific developer and sprint"
            echo "  ./ralph-jira.sh --assignee john@company.com --sprint \"Sprint 5\""
            echo ""
            echo "  # Backend only with filters"
            echo "  ./ralph-jira.sh --backend-only --my-tickets --active-sprint"
            echo ""
            echo "  # Custom retry for overnight runs"
            echo "  ./ralph-jira.sh --my-tickets --active-sprint --retries 5 --retry-delay 15"
            echo ""
            echo "  # Include Epic issue types"
            echo "  ./ralph-jira.sh --assignee me --sprint active --include-epics"
            echo ""
            echo "  # Or set INCLUDE_EPICS in your environment:"
            echo "  export INCLUDE_EPICS=true"
            echo "  ./ralph-jira.sh --my-tickets --active-sprint"
            exit 0
            ;;
        *)
            shift
            ;;
    esac
done

# ═══════════════════════════════════════════════════════════════════════════════
# PREREQUISITES
# ═══════════════════════════════════════════════════════════════════════════════

check_jira_environment() {
    local missing=()
    [[ -z "$JIRA_BASE_URL" ]] && missing+=("JIRA_BASE_URL")
    [[ -z "$JIRA_EMAIL" ]] && missing+=("JIRA_EMAIL")
    [[ -z "$JIRA_API_TOKEN" ]] && missing+=("JIRA_API_TOKEN")

    if [[ ${#missing[@]} -gt 0 ]]; then
        echo -e "${RED}Missing Jira environment variables:${NC}"
        for var in "${missing[@]}"; do
            echo -e "  ${RED}•${NC} $var"
        done
        exit 1
    fi
    echo -e "${GREEN}✅ Jira credentials configured${NC}"
}

check_prerequisites() {
    echo -e "${BLUE}🔍 Checking prerequisites...${NC}"
    local missing=()

    command -v jq &> /dev/null || missing+=("jq")
    command -v git &> /dev/null || missing+=("git")
    command -v claude &> /dev/null || missing+=("claude")

    if [[ ${#missing[@]} -gt 0 ]]; then
        echo -e "${RED}Missing prerequisites: ${missing[*]}${NC}"
        exit 1
    fi
    echo -e "${GREEN}✅ All prerequisites met${NC}"
}

# ═══════════════════════════════════════════════════════════════════════════════
# SYNC FROM JIRA
# ═══════════════════════════════════════════════════════════════════════════════

sync_from_jira() {
    local project_key="${JIRA_PROJECT_KEY:-LM}"
    local assignee="${JIRA_ASSIGNEE_FILTER:-}"
    local sprint="${JIRA_SPRINT_FILTER:-}"

    echo ""
    echo -e "${BLUE}📥 Syncing tickets from Jira ($project_key)...${NC}"

    if [[ -n "$assignee" ]] || [[ -n "$sprint" ]] || [[ "$INCLUDE_EPICS" == "true" ]]; then
        echo -e "${BLUE}📋 Filters:${NC}"
        [[ -n "$assignee" ]] && echo -e "   ${GREEN}•${NC} Assignee: $assignee"
        [[ -n "$sprint" ]] && echo -e "   ${GREEN}•${NC} Sprint: $sprint"
        [[ "$INCLUDE_EPICS" == "true" ]] && echo -e "   ${GREEN}•${NC} Including Epics"
    fi
    echo ""

    # Export INCLUDE_EPICS for jira-sync.sh
    export INCLUDE_EPICS
    "$SCRIPT_DIR/jira-sync.sh" sync "$project_key" "$assignee" "$sprint"
}

# Sync from Jira while preserving local completion state
sync_from_jira_with_state() {
    # Save current completed tickets from prd.json before sync
    local completed_ids=""
    if [[ -f "$PRD_FILE" ]]; then
        completed_ids=$(jq -r '[.userStories[] | select(.passes == true) | .id] | join(",")' "$PRD_FILE" 2>/dev/null || echo "")
    fi

    # Also get completed tickets from state file
    local state_completed=""
    if type get_state &>/dev/null && [[ -f "$STATE_FILE" ]]; then
        state_completed=$(jq -r '[.completedTickets[].id] | join(",")' "$STATE_FILE" 2>/dev/null || echo "")
    fi

    # Combine both sources
    local all_completed="$completed_ids,$state_completed"

    # Run the sync
    sync_from_jira

    # Restore completion state for locally completed tickets
    if [[ -n "$all_completed" && -f "$PRD_FILE" ]]; then
        echo -e "${BLUE}📋 Preserving local completion state...${NC}"
        IFS=',' read -ra IDS <<< "$all_completed"
        for id in "${IDS[@]}"; do
            if [[ -n "$id" ]]; then
                jq --arg id "$id" '.userStories = [.userStories[] | if .id == $id then .passes = true else . end]' "$PRD_FILE" > tmp.json && mv tmp.json "$PRD_FILE"
            fi
        done
        local preserved_count=$(echo "$all_completed" | tr ',' '\n' | grep -v '^$' | sort -u | wc -l | tr -d ' ')
        if [[ "$preserved_count" -gt 0 ]]; then
            echo -e "${GREEN}   ✅ Preserved $preserved_count completed ticket(s)${NC}"
        fi
    fi
}

# ═══════════════════════════════════════════════════════════════════════════════
# STORY MANAGEMENT
# ═══════════════════════════════════════════════════════════════════════════════

get_next_story() {
    jq -r '[.userStories[] | select(.passes == false)] | sort_by(.priority) | .[0] | .id // empty' "$PRD_FILE"
}

get_story_details() {
    local story_id="$1"
    jq -r ".userStories[] | select(.id == \"$story_id\") | \"\(.id): \(.title)\"" "$PRD_FILE"
}

all_stories_complete() {
    local incomplete=$(jq -r '[.userStories[] | select(.passes == false)] | length' "$PRD_FILE")
    [[ "$incomplete" -eq 0 ]]
}

count_stories() {
    local total=$(jq -r '.userStories | length' "$PRD_FILE")
    local complete=$(jq -r '[.userStories[] | select(.passes == true)] | length' "$PRD_FILE")
    echo "$complete/$total"
}

# ═══════════════════════════════════════════════════════════════════════════════
# JIRA TRANSITIONS
# ═══════════════════════════════════════════════════════════════════════════════

# Check and display available transitions for a ticket
check_jira_workflow() {
    local ticket_id="$1"
    echo -e "${BLUE}📋 Checking Jira workflow for $ticket_id...${NC}"

    # Get current status
    local issue=$(jira_api_with_retry GET "/issue/$ticket_id?fields=status")
    if [[ -n "$issue" ]]; then
        local current_status=$(echo "$issue" | jq -r '.fields.status.name // "Unknown"')
        echo -e "${CYAN}   Current status: $current_status${NC}"
    fi

    # Get available transitions
    local transitions=$(jira_api_with_retry GET "/issue/$ticket_id/transitions")
    if [[ -n "$transitions" ]]; then
        echo -e "${CYAN}   Available transitions:${NC}"
        echo "$transitions" | jq -r '.transitions[] | "     \(.id): \(.name)"' 2>/dev/null
    else
        echo -e "${YELLOW}   Could not fetch transitions${NC}"
    fi
    echo ""
}

start_jira_ticket() {
    local ticket_id="$1"
    echo -e "${BLUE}Moving $ticket_id to In Progress...${NC}"

    local transitions=$(jira_api_with_retry GET "/issue/$ticket_id/transitions")
    if [[ -z "$transitions" ]]; then
        echo -e "${YELLOW}⚠️  Could not fetch transitions${NC}"
        return 0
    fi

    # Show available transitions for debugging
    local available=$(echo "$transitions" | jq -r '.transitions[] | "\(.id): \(.name)"' 2>/dev/null)

    local progress_id=$(echo "$transitions" | jq -r '.transitions[] | select(.name | test("Progress|Start|Development|Doing"; "i")) | .id' | head -1)
    if [[ -n "$progress_id" ]]; then
        local result=$(jira_api_with_retry POST "/issue/$ticket_id/transitions" "{\"transition\": {\"id\": \"$progress_id\"}}")
        local exit_code=$?
        if [[ $exit_code -eq 0 ]]; then
            echo -e "${GREEN}✅ Ticket moved to In Progress${NC}"
        else
            echo -e "${RED}❌ Failed to move ticket to In Progress${NC}"
            echo -e "${YELLOW}   Response: $result${NC}"
        fi
    else
        echo -e "${YELLOW}⚠️  No 'In Progress' transition found${NC}"
        echo -e "${YELLOW}   Available transitions:${NC}"
        echo "$available" | while read line; do echo -e "${YELLOW}     - $line${NC}"; done
    fi
}

transition_to_qa() {
    local ticket_id="$1"
    local pr_url="${2:-}"

    if [[ "$AUTO_TRANSITION" != "true" ]]; then
        return 0
    fi

    echo ""
    echo -e "${BLUE}🔄 Transitioning $ticket_id to QA...${NC}"

    local transitions=$(jira_api_with_retry GET "/issue/$ticket_id/transitions")
    if [[ -z "$transitions" ]]; then
        echo -e "${YELLOW}⚠️  Could not fetch transitions${NC}"
    else
        # Show available transitions for debugging
        local available=$(echo "$transitions" | jq -r '.transitions[] | "\(.id): \(.name)"' 2>/dev/null)

        # Try multiple patterns: QA, Review, Testing, Done, Complete, Ready
        local qa_id=$(echo "$transitions" | jq -r '.transitions[] | select(.name | test("QA|Review|Testing|Done|Complete|Ready|Resolved"; "i")) | .id' | head -1)
        if [[ -n "$qa_id" ]]; then
            local qa_name=$(echo "$transitions" | jq -r --arg id "$qa_id" '.transitions[] | select(.id == $id) | .name')
            local result=$(jira_api_with_retry POST "/issue/$ticket_id/transitions" "{\"transition\": {\"id\": \"$qa_id\"}}")
            local exit_code=$?
            if [[ $exit_code -eq 0 ]]; then
                echo -e "${GREEN}✅ Ticket moved to '$qa_name'${NC}"
            else
                echo -e "${RED}❌ Failed to transition ticket${NC}"
                echo -e "${YELLOW}   Response: $result${NC}"
            fi
        else
            echo -e "${YELLOW}⚠️  No matching QA/Done transition found${NC}"
            echo -e "${YELLOW}   Available transitions:${NC}"
            echo "$available" | while read line; do echo -e "${YELLOW}     - $line${NC}"; done
        fi
    fi

    # Add PR comment
    if [[ -n "$pr_url" ]]; then
        echo -e "${BLUE}📎 Adding PR link to Jira...${NC}"
        local comment="🤖 Implementation completed by Ralph

📌 Pull Request: $pr_url
📅 Completed: $(date '+%Y-%m-%d %H:%M')

Ready for QA testing."

        local adf_comment=$(jq -n --arg text "$comment" '{
            body: {
                type: "doc",
                version: 1,
                content: [{
                    type: "paragraph",
                    content: [{type: "text", text: $text}]
                }]
            }
        }')
        jira_api_with_retry POST "/issue/$ticket_id/comment" "$adf_comment" > /dev/null
        echo -e "${GREEN}✅ Comment added${NC}"
    fi
}

# ═══════════════════════════════════════════════════════════════════════════════
# RUN TESTS
# ═══════════════════════════════════════════════════════════════════════════════

run_tests() {
    echo ""
    echo -e "${BLUE}🧪 Running tests...${NC}"

    local project_type=$(detect_project_type)
    local all_passed=true

    # Ensure JAVA_HOME is set for Lombok/Maven compatibility
    if [[ -z "$JAVA_HOME" ]] && command -v /usr/libexec/java_home &>/dev/null; then
        export JAVA_HOME=$(/usr/libexec/java_home -v 21 2>/dev/null || /usr/libexec/java_home)
    fi

    # Backend tests
    if [[ "$project_type" == "backend" ]] || [[ "$project_type" == "fullstack" ]]; then
        local backend_dir=$(get_backend_dir)
        if [[ -n "$backend_dir" ]]; then
            echo -e "${BLUE}   Testing backend...${NC}"
            if (cd "$backend_dir" && JAVA_HOME="${JAVA_HOME:-$(/usr/libexec/java_home -v 21 2>/dev/null)}" mvn test -q 2>&1); then
                echo -e "${GREEN}   ✅ Backend tests passed${NC}"
            else
                echo -e "${RED}   ❌ Backend tests failed${NC}"
                all_passed=false
            fi
        fi
    fi

    # Frontend tests
    if [[ "$project_type" == "frontend" ]] || [[ "$project_type" == "fullstack" ]]; then
        local frontend_dir=$(get_frontend_dir)
        if [[ -n "$frontend_dir" ]]; then
            echo -e "${BLUE}   Testing frontend...${NC}"
            if (cd "$frontend_dir" && npm test 2>&1); then
                echo -e "${GREEN}   ✅ Frontend tests passed${NC}"
            else
                echo -e "${RED}   ❌ Frontend tests failed${NC}"
                all_passed=false
            fi
        fi
    fi

    if [[ "$all_passed" == "true" ]]; then
        echo -e "${GREEN}✅ All tests passed${NC}"
        return 0
    else
        return 1
    fi
}

# ═══════════════════════════════════════════════════════════════════════════════
# CREATE PROMPT
# ═══════════════════════════════════════════════════════════════════════════════

create_prompt() {
    local story_id="$1"
    local story_json=$(jq ".userStories[] | select(.id == \"$story_id\")" "$PRD_FILE")
    local project_type=$(detect_project_type)

    cat << PROMPT
You are Ralph, an autonomous development agent.

## Task
Implement Jira ticket: $story_id

## Ticket Details
$(echo "$story_json" | jq -r '"Title: \(.title)\nDescription: \(.description)\n\nAcceptance Criteria:\n" + (.acceptanceCriteria | map("- " + .) | join("\n"))')

## Project Structure
Project Type: $project_type

$(if [[ "$project_type" == "backend" ]] || [[ "$project_type" == "fullstack" ]]; then
cat << 'BACKEND'
### Backend (Spring Boot - Monolithic)
```
backend/
├── pom.xml
└── src/main/java/com/<group>/<package>/
    ├── Application.java
    ├── <feature>/
    │   ├── <Entity>.java           # JPA Entity
    │   ├── <Entity>Repository.java # Spring Data JPA
    │   ├── <Entity>Service.java    # Business logic
    │   └── <Entity>Controller.java # REST API
    └── ...
```

**Conventions:**
- UUID primary keys
- Instant for timestamps
- @RequiredArgsConstructor (no @Autowired)
- Java records for DTOs (nested in Service)
- /v1/ API paths
- Schema: app
- Flyway migrations in src/main/resources/db/migration/
BACKEND
fi)

$(if [[ "$project_type" == "frontend" ]] || [[ "$project_type" == "fullstack" ]]; then
cat << 'FRONTEND'
### Frontend (React + TypeScript)
```
frontend/
├── package.json
└── src/
    ├── components/     # Reusable UI components
    ├── pages/          # Page components
    ├── services/       # API calls
    ├── hooks/          # Custom hooks
    └── types/          # TypeScript types
```

**Conventions:**
- Functional components with hooks
- TypeScript for all files
- TanStack Query for data fetching
- Tailwind CSS for styling
FRONTEND
fi)

## Instructions

1. Read existing code to understand patterns
2. Implement the feature following existing conventions
3. Create necessary files (entity, service, controller, etc.)
4. Add Flyway migration if database changes needed
5. Ensure code compiles: \`mvn compile\` or \`npm run build\`

## Completion

When done, respond with:
\`\`\`
<promise>COMPLETE</promise>
\`\`\`

Do NOT commit changes. Ralph handles git operations.
PROMPT
}

# ═══════════════════════════════════════════════════════════════════════════════
# RUN CLAUDE
# ═══════════════════════════════════════════════════════════════════════════════

run_claude() {
    local prompt="$1"
    local output
    local exit_code

    # Run Claude Code and capture output
    output=$(claude -p "$prompt" --dangerously-skip-permissions 2>&1)
    exit_code=$?

    # Check for explicit completion marker
    if echo "$output" | grep -qE "<promise>COMPLETE</promise>|COMPLETE|Implementation complete|Done"; then
        echo "<promise>COMPLETE</promise>"
        return 0
    fi

    # If Claude exited successfully and made changes, consider it complete
    if [[ $exit_code -eq 0 ]]; then
        local changes=$(git status --porcelain 2>/dev/null | wc -l)
        if [[ $changes -gt 0 ]]; then
            echo -e "${GREEN}   Claude made $changes file change(s)${NC}" >&2
            echo "<promise>COMPLETE</promise>"
            return 0
        fi
    fi

    # Output the actual response for debugging
    echo "$output"
    return 1
}

# ═══════════════════════════════════════════════════════════════════════════════
# COMPLETE TICKET WORKFLOW
# ═══════════════════════════════════════════════════════════════════════════════

create_feature_branch() {
    local ticket_id="$1"
    local branch_name="feature/${ticket_id,,}"

    echo ""
    echo -e "${BLUE}🌿 Creating branch: $branch_name${NC}"

    if git show-ref --verify --quiet "refs/heads/$branch_name"; then
        git checkout "$branch_name"
    else
        git checkout -b "$branch_name"
    fi
    echo -e "${GREEN}✅ On branch: $branch_name${NC}"
}

complete_ticket_workflow() {
    local ticket_id="$1"

    echo ""
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${CYAN}  🚀 Completing $ticket_id${NC}"
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

    # Step 1: Tests
    echo ""
    echo -e "${BLUE}[Step 1/5] Running tests...${NC}"
    if ! run_tests; then
        echo -e "${RED}[Step 1/5] ❌ Tests failed${NC}"
        type record_error &>/dev/null && record_error "Tests failed"
        return 1
    fi
    echo -e "${GREEN}[Step 1/5] ✅ Tests passed${NC}"
    type set_step &>/dev/null && set_step "tested"

    # Step 2: Commit
    echo ""
    echo -e "${BLUE}[Step 2/5] Committing...${NC}"
    if [[ -z $(git status --porcelain) ]]; then
        echo -e "${YELLOW}[Step 2/5] ⚠️  No changes to commit${NC}"
    else
        git add -A
        local title=$(jq -r ".userStories[] | select(.id == \"$ticket_id\") | .title" "$PRD_FILE")
        git commit -m "feat: [$ticket_id] $title"
        echo -e "${GREEN}[Step 2/5] ✅ Committed${NC}"
    fi
    type set_step &>/dev/null && set_step "committed"

    # Step 3: Push
    echo ""
    echo -e "${BLUE}[Step 3/5] Pushing...${NC}"
    if [[ "$AUTO_PUSH" == "true" ]]; then
        local branch=$(git branch --show-current)
        if ! git_push_with_retry "$branch"; then
            echo -e "${RED}[Step 3/5] ❌ Push failed${NC}"
            type record_error &>/dev/null && record_error "Git push failed"
            return 1
        fi
        echo -e "${GREEN}[Step 3/5] ✅ Pushed${NC}"
    fi
    type set_step &>/dev/null && set_step "pushed"

    # Step 4: PR
    echo ""
    echo -e "${BLUE}[Step 4/5] Creating PR...${NC}"
    PR_URL=""
    if [[ "$AUTO_PUSH" == "true" ]] && command -v gh &> /dev/null; then
        local existing_pr=$(gh pr view --json url -q '.url' 2>/dev/null || echo "")
        if [[ -n "$existing_pr" ]]; then
            PR_URL="$existing_pr"
            echo -e "${GREEN}[Step 4/5] ✅ PR exists: $PR_URL${NC}"
        else
            local title=$(jq -r ".userStories[] | select(.id == \"$ticket_id\") | \"$ticket_id: \" + .title" "$PRD_FILE")
            local body="## Summary
Implements [$ticket_id]($JIRA_BASE_URL/browse/$ticket_id)

---
🤖 Generated by Ralph"

            PR_URL=$(create_pr_with_retry "$title" "$body" "main")
            if [[ $? -eq 0 ]] && [[ -n "$PR_URL" ]]; then
                echo -e "${GREEN}[Step 4/5] ✅ PR created: $PR_URL${NC}"
            else
                echo -e "${RED}[Step 4/5] ❌ PR creation failed${NC}"
                type record_error &>/dev/null && record_error "PR creation failed"
                return 1
            fi
        fi
    fi
    type set_step &>/dev/null && set_step "pr_created"

    # Step 5: Update tracking
    echo ""
    echo -e "${BLUE}[Step 5/5] Updating tracking...${NC}"
    jq --arg id "$ticket_id" '.userStories = [.userStories[] | if .id == $id then .passes = true else . end]' "$PRD_FILE" > tmp.json && mv tmp.json "$PRD_FILE"
    transition_to_qa "$ticket_id" "${PR_URL:-}"
    type set_step &>/dev/null && set_step "jira_completed"

    # Mark ticket as complete in state
    type complete_ticket &>/dev/null && complete_ticket "$ticket_id" "${PR_URL:-}"

    echo ""
    echo -e "${GREEN}╔═══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║  ✅ $ticket_id COMPLETED                                      ${NC}"
    [[ -n "${PR_URL:-}" ]] && echo -e "${GREEN}║  📎 PR: $PR_URL${NC}"
    echo -e "${GREEN}╚═══════════════════════════════════════════════════════════════╝${NC}"

    return 0
}

# ═══════════════════════════════════════════════════════════════════════════════
# MAIN
# ═══════════════════════════════════════════════════════════════════════════════

main() {
    print_header

    cd "$PROJECT_ROOT"

    # Handle dry-run mode
    if [[ "$DRY_RUN" == "true" ]]; then
        echo -e "${CYAN}🧪 DRY RUN MODE - Validating configuration...${NC}"
        check_jira_environment
        check_prerequisites
        if type run_dry_run &>/dev/null; then
            run_dry_run
            exit $?
        else
            echo -e "${YELLOW}⚠️  Preflight module not available${NC}"
            exit 0
        fi
    fi

    check_jira_environment
    check_prerequisites

    # Run pre-flight checks (with auto-fix if enabled)
    if [[ "$SKIP_PREFLIGHT" != "true" ]] && type run_preflight_checks &>/dev/null; then
        if ! run_preflight_checks "$AUTO_FIX"; then
            if [[ "$AUTO_FIX" == "true" ]]; then
                echo -e "${RED}❌ Pre-flight checks failed even after auto-fix attempts${NC}"
                echo -e "${YELLOW}   Run with --skip-preflight to bypass (not recommended)${NC}"
                exit 1
            else
                echo -e "${YELLOW}⚠️  Pre-flight issues detected. Run without --no-auto-fix to attempt fixes.${NC}"
            fi
        fi
    fi

    # Bootstrap if needed
    bootstrap_project

    # Detect project type
    if [[ -z "$PROJECT_TYPE" ]]; then
        PROJECT_TYPE=$(detect_project_type)
    fi
    echo -e "${BLUE}📦 Project type: ${GREEN}$PROJECT_TYPE${NC}"

    # Initialize files
    [[ ! -f "$PROGRESS_FILE" ]] && echo "# Development Progress" > "$PROGRESS_FILE"

    # Initialize state manager
    type init_state &>/dev/null && init_state

    # Check for in-progress ticket from previous run
    if type has_in_progress_ticket &>/dev/null && has_in_progress_ticket; then
        local in_progress=$(get_state_field "currentTicket")
        local last_step=$(get_state_field "currentStep")
        local last_error=$(get_state_field "lastError")
        echo ""
        echo -e "${YELLOW}╔═══════════════════════════════════════════════════════════════╗${NC}"
        echo -e "${YELLOW}║  ⚠️  Found in-progress ticket from previous run               ║${NC}"
        echo -e "${YELLOW}╚═══════════════════════════════════════════════════════════════╝${NC}"
        echo -e "${BLUE}   Ticket: $in_progress${NC}"
        echo -e "${BLUE}   Last Step: $last_step${NC}"
        [[ -n "$last_error" && "$last_error" != "null" ]] && echo -e "${RED}   Last Error: $last_error${NC}"
        echo ""
        echo -e "${CYAN}   Resuming from this ticket...${NC}"
        echo ""
    fi

    # Sync from Jira (preserving local completion state)
    sync_from_jira_with_state

    if [[ "${SYNC_ONLY:-false}" == "true" ]]; then
        echo -e "${GREEN}✅ Sync complete${NC}"
        exit 0
    fi

    echo ""
    echo -e "${BLUE}📊 Stories: $(count_stories) complete${NC}"
    echo -e "${BLUE}🔄 Max iterations: $MAX_ITERATIONS${NC}"

    local iteration=1

    while [[ $iteration -le $MAX_ITERATIONS ]]; do
        echo ""
        echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        echo -e "${YELLOW}  📋 Iteration $iteration of $MAX_ITERATIONS${NC}"
        echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

        if all_stories_complete; then
            echo ""
            echo -e "${GREEN}╔═══════════════════════════════════════════════════════════════╗${NC}"
            echo -e "${GREEN}║  🎉 All tickets complete!                                     ║${NC}"
            echo -e "${GREEN}╚═══════════════════════════════════════════════════════════════╝${NC}"
            exit 0
        fi

        local next_story=$(get_next_story)
        if [[ -z "$next_story" ]]; then
            echo -e "${GREEN}✅ No more tickets${NC}"
            exit 0
        fi

        echo ""
        echo -e "${BLUE}🎯 Working on: $(get_story_details "$next_story")${NC}"

        # Track state: starting ticket
        type start_ticket &>/dev/null && start_ticket "$next_story"

        create_feature_branch "$next_story"
        type set_step &>/dev/null && set_step "branched"

        start_jira_ticket "$next_story"
        type set_step &>/dev/null && set_step "jira_started"

        echo ""
        echo -e "${CYAN}🤖 Running Claude Code...${NC}"
        local prompt=$(create_prompt "$next_story")
        local output=$(run_claude "$prompt")

        if echo "$output" | grep -q "<promise>COMPLETE</promise>"; then
            echo -e "${GREEN}✅ Implementation complete${NC}"
            type set_step &>/dev/null && set_step "implemented"

            if complete_ticket_workflow "$next_story"; then
                echo -e "${BLUE}📊 Progress: $(count_stories) complete${NC}"
                ((iteration++))

                if [[ $iteration -le $MAX_ITERATIONS ]] && ! all_stories_complete; then
                    echo -e "${CYAN}⏳ Next ticket in 3s...${NC}"
                    sleep 3
                fi
            else
                echo -e "${RED}❌ Workflow failed for $next_story${NC}"
                echo -e "${YELLOW}   State saved. Run Ralph again to retry.${NC}"
                exit 1
            fi
        else
            echo -e "${YELLOW}⚠️  Claude did not complete $next_story${NC}"
            type record_error &>/dev/null && record_error "Claude implementation incomplete"
            echo -e "${YELLOW}   State saved. Run Ralph again to retry.${NC}"
            exit 1
        fi
    done

    echo -e "${YELLOW}⚠️  Max iterations reached${NC}"
}

main "$@"
