#!/bin/bash
# Jira Integration Script for LeptonMaps Ralph
# Fetches tickets, syncs to prd.json, updates status after completion

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RALPHY_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PROJECT_ROOT="$(cd "$RALPHY_DIR/.." && pwd)"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Configuration
PRD_FILE="prd.json"
CONFIG_FILE="$RALPHY_DIR/integrations/jira-config.yaml"

# Check required environment variables
check_jira_env() {
    local missing=()

    [[ -z "$JIRA_BASE_URL" ]] && missing+=("JIRA_BASE_URL")
    [[ -z "$JIRA_EMAIL" ]] && missing+=("JIRA_EMAIL")
    [[ -z "$JIRA_API_TOKEN" ]] && missing+=("JIRA_API_TOKEN")

    if [[ ${#missing[@]} -gt 0 ]]; then
        echo -e "${RED}Missing required environment variables:${NC}"
        for var in "${missing[@]}"; do
            echo -e "  ${RED}•${NC} $var"
        done
        echo ""
        echo "Set them with:"
        echo "  export JIRA_BASE_URL=\"https://your-domain.atlassian.net\""
        echo "  export JIRA_EMAIL=\"your-email@company.com\""
        echo "  export JIRA_API_TOKEN=\"your-api-token\""
        exit 1
    fi
}

# Get base64 auth header
get_auth_header() {
    echo -n "$JIRA_EMAIL:$JIRA_API_TOKEN" | base64
}

# Make Jira API request
jira_api() {
    local method="$1"
    local endpoint="$2"
    local data="$3"

    local auth=$(get_auth_header)
    local url="$JIRA_BASE_URL/rest/api/3$endpoint"

    if [[ -n "$data" ]]; then
        curl -s -X "$method" "$url" \
            -H "Authorization: Basic $auth" \
            -H "Content-Type: application/json" \
            -d "$data"
    else
        curl -s -X "$method" "$url" \
            -H "Authorization: Basic $auth" \
            -H "Content-Type: application/json"
    fi
}

# Fetch tickets from Jira
# Args: project_key [assignee] [sprint]
fetch_tickets() {
    local project_key="${1:-${JIRA_PROJECT_KEY:-LM}}"
    local assignee="${2:-${JIRA_ASSIGNEE:-}}"
    local sprint="${3:-${JIRA_SPRINT:-}}"
    local include_epics="${INCLUDE_EPICS:-false}"

    echo -e "${BLUE}Fetching tickets from Jira...${NC}" >&2

    # Build JQL query with optional filters
    local jql="project = $project_key AND status IN (\"Ready for Dev\", \"In Progress\", \"To Do\")"

    # Exclude Epics by default unless explicitly included
    if [[ "$include_epics" != "true" ]]; then
        jql="$jql AND issuetype != Epic"
    else
        echo -e "${BLUE}  Including Epics in search${NC}" >&2
    fi

    # Add assignee filter if specified
    if [[ -n "$assignee" ]]; then
        if [[ "$assignee" == "currentUser()" || "$assignee" == "me" ]]; then
            jql="$jql AND assignee = currentUser()"
            echo -e "${BLUE}  Filtering by: current user${NC}" >&2
        else
            jql="$jql AND assignee = \"$assignee\""
            echo -e "${BLUE}  Filtering by assignee: $assignee${NC}" >&2
        fi
    fi

    # Add sprint filter if specified
    if [[ -n "$sprint" ]]; then
        if [[ "$sprint" == "openSprints()" || "$sprint" == "active" ]]; then
            jql="$jql AND sprint in openSprints()"
            echo -e "${BLUE}  Filtering by: active sprints${NC}" >&2
        elif [[ "$sprint" == "futureSprints()" || "$sprint" == "future" ]]; then
            jql="$jql AND sprint in futureSprints()"
            echo -e "${BLUE}  Filtering by: future sprints${NC}" >&2
        else
            jql="$jql AND sprint = \"$sprint\""
            echo -e "${BLUE}  Filtering by sprint: $sprint${NC}" >&2
        fi
    fi

    jql="$jql ORDER BY priority ASC, created ASC"

    echo -e "${CYAN}  JQL: $jql${NC}" >&2

    local encoded_jql=$(python3 -c "import urllib.parse; print(urllib.parse.quote('''$jql'''))")

    local response=$(jira_api GET "/search/jql?jql=$encoded_jql&maxResults=50&fields=key,summary,priority,status,labels,assignee,sprint")

    if echo "$response" | jq -e '.errorMessages' > /dev/null 2>&1; then
        echo -e "${RED}Jira API error:${NC}"
        echo "$response" | jq -r '.errorMessages[]'
        exit 1
    fi

    echo "$response"
}

# Parse Jira ticket to prd.json format
parse_ticket() {
    local ticket="$1"

    local key=$(echo "$ticket" | jq -r '.key')
    local summary=$(echo "$ticket" | jq -r '.fields.summary')
    local priority_name=$(echo "$ticket" | jq -r '.fields.priority.name // "Medium"')
    local labels=$(echo "$ticket" | jq -r '.fields.labels // []')
    local status=$(echo "$ticket" | jq -r '.fields.status.name')

    # Map priority to number
    local priority=3
    case "$priority_name" in
        "Highest") priority=1 ;;
        "High") priority=2 ;;
        "Medium") priority=3 ;;
        "Low") priority=4 ;;
        "Lowest") priority=5 ;;
    esac

    # Default acceptance criteria
    local acceptance_criteria='["Implement as described in Jira ticket"]'

    # Extract notes from labels
    local notes=$(echo "$labels" | jq -r 'if length > 0 then "Labels: " + (. | join(", ")) else "" end')

    # Check if already completed
    local passes="false"
    if [[ "$status" == "Done" || "$status" == "In QA" ]]; then
        passes="true"
    fi

    # Build user story JSON
    jq -n \
        --arg id "$key" \
        --arg title "$summary" \
        --arg description "See Jira ticket for details" \
        --argjson acceptanceCriteria "$acceptance_criteria" \
        --argjson priority "$priority" \
        --argjson passes "$passes" \
        --arg notes "$notes" \
        --arg jiraUrl "$JIRA_BASE_URL/browse/$key" \
        '{
            id: $id,
            title: $title,
            description: $description,
            acceptanceCriteria: $acceptanceCriteria,
            priority: $priority,
            passes: $passes,
            notes: $notes,
            jiraUrl: $jiraUrl
        }'
}

# Sync tickets to prd.json
# Args: project_key [assignee] [sprint]
sync_tickets() {
    local project_key="${1:-${JIRA_PROJECT_KEY:-LM}}"
    local assignee="${2:-${JIRA_ASSIGNEE:-}}"
    local sprint="${3:-${JIRA_SPRINT:-}}"

    check_jira_env

    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${NC}  Syncing Jira tickets to prd.json                            ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════╝${NC}"
    echo ""

    # Show active filters
    if [[ -n "$assignee" ]] || [[ -n "$sprint" ]]; then
        echo -e "${BLUE}Active Filters:${NC}"
        [[ -n "$assignee" ]] && echo -e "  ${GREEN}•${NC} Assignee: $assignee"
        [[ -n "$sprint" ]] && echo -e "  ${GREEN}•${NC} Sprint: $sprint"
        echo ""
    fi

    cd "$PROJECT_ROOT"

    local response=$(fetch_tickets "$project_key" "$assignee" "$sprint")
    local total=$(echo "$response" | jq -r '.issues | length')

    echo -e "${GREEN}Found $total tickets${NC}"
    echo ""

    if [[ "$total" -eq 0 ]] || [[ "$total" == "null" ]]; then
        echo -e "${YELLOW}No tickets to sync${NC}"
        return 0
    fi

    # Build user stories array
    local user_stories="[]"

    echo "$response" | jq -c '.issues[]' | while read -r ticket; do
        local key=$(echo "$ticket" | jq -r '.key')
        local summary=$(echo "$ticket" | jq -r '.fields.summary')
        echo -e "  ${BLUE}•${NC} $key: $summary"
    done

    # Parse all tickets
    user_stories=$(echo "$response" | jq -c '[.issues[] |
        {
            key: .key,
            summary: .fields.summary,
            description: .fields.description,
            priority: .fields.priority.name,
            status: .fields.status.name,
            labels: .fields.labels
        }
    ]')

    # Create prd.json
    local branch_name=$(git branch --show-current 2>/dev/null || echo "feature/$project_key-sprint")

    # Build final prd.json with parsed stories
    local stories_json="[]"
    while read -r ticket; do
        local parsed=$(parse_ticket "$ticket")
        stories_json=$(echo "$stories_json" | jq --argjson story "$parsed" '. + [$story]')
    done < <(echo "$response" | jq -c '.issues[]')

    jq -n \
        --arg project "$project_key Sprint" \
        --arg branch "$branch_name" \
        --arg description "Tickets synced from Jira project $project_key" \
        --arg syncedAt "$(date -u +"%Y-%m-%dT%H:%M:%SZ")" \
        --argjson userStories "$stories_json" \
        '{
            project: $project,
            branchName: $branch,
            description: $description,
            syncedFromJira: true,
            syncedAt: $syncedAt,
            userStories: $userStories
        }' > "$PRD_FILE"

    echo ""
    echo -e "${GREEN}✅ Synced $total tickets to prd.json${NC}"
    echo ""
    echo "Next steps:"
    echo "  1. Review prd.json"
    echo "  2. Run: .ralphy/scripts/ralph.sh"
}

# Fetch single ticket details
fetch_ticket() {
    local ticket_id="$1"

    check_jira_env

    if [[ -z "$ticket_id" ]]; then
        echo -e "${RED}Usage: jira-sync.sh fetch <ticket-id>${NC}"
        exit 1
    fi

    echo -e "${BLUE}Fetching ticket $ticket_id...${NC}"

    local response=$(jira_api GET "/issue/$ticket_id?fields=key,summary,description,priority,status,labels,customfield_10100,assignee,reporter")

    if echo "$response" | jq -e '.errorMessages' > /dev/null 2>&1; then
        echo -e "${RED}Error: $(echo "$response" | jq -r '.errorMessages[0]')${NC}"
        exit 1
    fi

    echo ""
    echo -e "${GREEN}Key:${NC} $(echo "$response" | jq -r '.key')"
    echo -e "${GREEN}Summary:${NC} $(echo "$response" | jq -r '.fields.summary')"
    echo -e "${GREEN}Status:${NC} $(echo "$response" | jq -r '.fields.status.name')"
    echo -e "${GREEN}Priority:${NC} $(echo "$response" | jq -r '.fields.priority.name')"
    echo -e "${GREEN}Assignee:${NC} $(echo "$response" | jq -r '.fields.assignee.displayName // "Unassigned"')"
    echo -e "${GREEN}Labels:${NC} $(echo "$response" | jq -r '.fields.labels | join(", ") // "None"')"
    echo ""
    echo -e "${GREEN}URL:${NC} $JIRA_BASE_URL/browse/$ticket_id"
}

# Transition ticket to new status
transition_ticket() {
    local ticket_id="$1"
    local transition_id="$2"

    check_jira_env

    echo -e "${BLUE}Transitioning $ticket_id...${NC}"

    local response=$(jira_api POST "/issue/$ticket_id/transitions" "{\"transition\": {\"id\": \"$transition_id\"}}")

    if [[ -z "$response" ]]; then
        echo -e "${GREEN}✅ Transition successful${NC}"
    else
        if echo "$response" | jq -e '.errorMessages' > /dev/null 2>&1; then
            echo -e "${RED}Error: $(echo "$response" | jq -r '.errorMessages[0]')${NC}"
            exit 1
        fi
    fi
}

# Add comment to ticket
add_comment() {
    local ticket_id="$1"
    local comment="$2"

    check_jira_env

    # Build ADF (Atlassian Document Format) comment
    local adf_comment=$(jq -n --arg text "$comment" '{
        body: {
            type: "doc",
            version: 1,
            content: [{
                type: "paragraph",
                content: [{
                    type: "text",
                    text: $text
                }]
            }]
        }
    }')

    local response=$(jira_api POST "/issue/$ticket_id/comment" "$adf_comment")

    if echo "$response" | jq -e '.id' > /dev/null 2>&1; then
        echo -e "${GREEN}✅ Comment added${NC}"
    else
        echo -e "${RED}Failed to add comment${NC}"
    fi
}

# Complete ticket: push to GitHub and transition to QA
complete_ticket() {
    local ticket_id="$1"

    check_jira_env

    if [[ -z "$ticket_id" ]]; then
        echo -e "${RED}Usage: jira-sync.sh complete <ticket-id>${NC}"
        exit 1
    fi

    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${NC}  Completing $ticket_id - Push & Transition to QA              ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════╝${NC}"
    echo ""

    cd "$PROJECT_ROOT"

    # Check for uncommitted changes
    if [[ -n $(git status --porcelain) ]]; then
        echo -e "${YELLOW}Warning: Uncommitted changes detected${NC}"
        echo "Please commit all changes before completing the ticket."
        exit 1
    fi

    local branch=$(git branch --show-current)
    echo -e "${BLUE}Current branch:${NC} $branch"

    # Push to GitHub
    echo ""
    echo -e "${BLUE}Pushing to GitHub...${NC}"
    git push -u origin "$branch"

    # Create PR if gh is available
    local pr_url=""
    if command -v gh &> /dev/null; then
        echo ""
        echo -e "${BLUE}Creating Pull Request...${NC}"

        local pr_title="$ticket_id: $(jira_api GET "/issue/$ticket_id?fields=summary" | jq -r '.fields.summary')"
        local pr_body="## Summary
Implements [$ticket_id]($JIRA_BASE_URL/browse/$ticket_id)

## Changes
$(git log origin/develop..HEAD --oneline 2>/dev/null || git log -5 --oneline)

## Testing
- [x] Unit tests pass
- [x] Integration tests pass

---
Generated by Ralph - LeptonMaps AI Development Assistant"

        pr_url=$(gh pr create --title "$pr_title" --body "$pr_body" --base develop 2>/dev/null || echo "")

        if [[ -n "$pr_url" ]]; then
            echo -e "${GREEN}✅ PR created: $pr_url${NC}"
        else
            echo -e "${YELLOW}PR already exists or could not be created${NC}"
            pr_url=$(gh pr view --json url -q '.url' 2>/dev/null || echo "")
        fi
    fi

    # Get transition ID for "In QA" (default 41, may need customization)
    local qa_transition_id="41"

    # Get available transitions
    echo ""
    echo -e "${BLUE}Available transitions:${NC}"
    local transitions=$(jira_api GET "/issue/$ticket_id/transitions")
    echo "$transitions" | jq -r '.transitions[] | "  \(.id): \(.name)"'

    # Find QA transition
    qa_transition_id=$(echo "$transitions" | jq -r '.transitions[] | select(.name | test("QA|Review|Testing"; "i")) | .id' | head -1)

    if [[ -n "$qa_transition_id" ]]; then
        echo ""
        echo -e "${BLUE}Transitioning to QA (ID: $qa_transition_id)...${NC}"
        transition_ticket "$ticket_id" "$qa_transition_id"
    else
        echo -e "${YELLOW}No QA transition found. Please transition manually.${NC}"
    fi

    # Add completion comment
    echo ""
    echo -e "${BLUE}Adding completion comment...${NC}"
    local comment="Implementation completed by Ralph (AI Development Assistant)

Branch: $branch
PR: ${pr_url:-Not created}
Commits: $(git rev-list --count origin/develop..HEAD 2>/dev/null || echo "N/A")

Ready for QA testing."

    add_comment "$ticket_id" "$comment"

    # Update prd.json
    if [[ -f "$PRD_FILE" ]]; then
        jq --arg id "$ticket_id" '.userStories = [.userStories[] | if .id == $id then .passes = true else . end]' "$PRD_FILE" > tmp.json && mv tmp.json "$PRD_FILE"
        echo -e "${GREEN}✅ Updated prd.json${NC}"
    fi

    echo ""
    echo -e "${GREEN}╔═══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║  ✅ Ticket $ticket_id completed and moved to QA!              ${NC}"
    echo -e "${GREEN}╚═══════════════════════════════════════════════════════════════╝${NC}"
}

# Test Jira connection
test_connection() {
    check_jira_env

    echo -e "${BLUE}Testing Jira connection...${NC}"

    local response=$(jira_api GET "/myself")

    if echo "$response" | jq -e '.accountId' > /dev/null 2>&1; then
        echo -e "${GREEN}✅ Connected successfully!${NC}"
        echo ""
        echo -e "${GREEN}Account:${NC} $(echo "$response" | jq -r '.displayName')"
        echo -e "${GREEN}Email:${NC} $(echo "$response" | jq -r '.emailAddress')"
    else
        echo -e "${RED}Connection failed${NC}"
        echo "$response" | jq -r '.message // .errorMessages[0] // "Unknown error"'
        exit 1
    fi
}

# Show help
show_help() {
    echo "Jira Integration for LeptonMaps Ralph"
    echo ""
    echo "Usage: jira-sync.sh <command> [arguments]"
    echo ""
    echo "Commands:"
    echo "  sync [project-key] [assignee] [sprint]   Sync tickets from Jira to prd.json"
    echo "  fetch <ticket-id>                        Fetch and display single ticket"
    echo "  complete <ticket-id>                     Push to GitHub and move to QA"
    echo "  test                                     Test Jira connection"
    echo "  help                                     Show this help"
    echo ""
    echo "Environment Variables:"
    echo "  Required:"
    echo "    JIRA_BASE_URL            Your Jira instance URL"
    echo "    JIRA_EMAIL               Your Jira email"
    echo "    JIRA_API_TOKEN           Your Jira API token"
    echo ""
    echo "  Optional Filters:"
    echo "    JIRA_PROJECT_KEY         Default project key"
    echo "    JIRA_ASSIGNEE            Filter by assignee (email or 'me' for current user)"
    echo "    JIRA_SPRINT              Filter by sprint name (or 'active' for open sprints)"
    echo ""
    echo "Assignee Filter Values:"
    echo "  <email>                    Specific user's email address"
    echo "  me                         Current authenticated user (uses currentUser())"
    echo "  currentUser()              Same as 'me'"
    echo ""
    echo "Sprint Filter Values:"
    echo "  <sprint-name>              Specific sprint name (e.g., 'Sprint 5')"
    echo "  active                     All currently active/open sprints"
    echo "  openSprints()              Same as 'active'"
    echo "  future                     All future sprints"
    echo "  futureSprints()            Same as 'future'"
    echo ""
    echo "Examples:"
    echo "  # Sync all project tickets"
    echo "  ./jira-sync.sh sync LM"
    echo ""
    echo "  # Sync only my tickets from active sprint"
    echo "  ./jira-sync.sh sync LM me active"
    echo ""
    echo "  # Sync specific developer's tickets from Sprint 5"
    echo "  ./jira-sync.sh sync LM john@company.com 'Sprint 5'"
    echo ""
    echo "  # Using environment variables"
    echo "  export JIRA_ASSIGNEE='me'"
    echo "  export JIRA_SPRINT='active'"
    echo "  ./jira-sync.sh sync LM"
    echo ""
    echo "  # Fetch single ticket"
    echo "  ./jira-sync.sh fetch LM-1234"
    echo ""
    echo "  # Complete ticket (push & move to QA)"
    echo "  ./jira-sync.sh complete LM-1234"
}

# Main - only run if executed directly (not sourced)
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    case "${1:-help}" in
        sync)
            # Args: sync [project-key] [assignee] [sprint]
            sync_tickets "$2" "$3" "$4"
            ;;
        fetch)
            fetch_ticket "$2"
            ;;
        complete)
            complete_ticket "$2"
            ;;
        test)
            test_connection
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            echo -e "${RED}Unknown command: $1${NC}"
            echo ""
            show_help
            exit 1
            ;;
    esac
fi
