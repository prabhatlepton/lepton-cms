#!/usr/bin/env bash
# Jira Import Script - Creates tickets in Jira from tickets.yaml

set -e

# Ensure bash 4+ for associative arrays
if ((BASH_VERSINFO[0] < 4)); then
    # Try to use Homebrew bash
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

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# Defaults (can be overridden by env vars or CLI args)
TICKETS_FILE=""
CLI_PROJECT=""
CLI_ISSUE_TYPE=""
CLI_EPIC_TYPE=""

# Parse command line arguments
parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -h|--help|help)
                show_help
                exit 0
                ;;
            --project|-p)
                CLI_PROJECT="$2"
                shift 2
                ;;
            --issue-type|-i)
                CLI_ISSUE_TYPE="$2"
                shift 2
                ;;
            --epic-type|-e)
                CLI_EPIC_TYPE="$2"
                shift 2
                ;;
            -*)
                echo -e "${RED}Unknown option: $1${NC}"
                echo "Use --help for usage information"
                exit 1
                ;;
            *)
                # Positional argument (tickets file)
                if [[ -z "$TICKETS_FILE" ]]; then
                    TICKETS_FILE="$1"
                else
                    echo -e "${RED}Unexpected argument: $1${NC}"
                    exit 1
                fi
                shift
                ;;
        esac
    done

    # Default tickets file if not specified
    TICKETS_FILE="${TICKETS_FILE:-$PROJECT_ROOT/tickets.yaml}"
}

# Resolve configuration value with priority: CLI > env var > YAML default
# Handles ${VAR:-default} syntax in YAML
resolve_config() {
    local cli_value="$1"
    local yaml_value="$2"
    local default="$3"

    # If CLI value provided, use it
    if [[ -n "$cli_value" ]]; then
        echo "$cli_value"
        return
    fi

    # Check if YAML value contains env var syntax ${VAR:-default}
    if [[ "$yaml_value" =~ ^\$\{([^:}]+)(:-([^}]*))?\}$ ]]; then
        local var_name="${BASH_REMATCH[1]}"
        local yaml_default="${BASH_REMATCH[3]}"

        # Get value from environment variable
        local env_value="${!var_name}"

        if [[ -n "$env_value" ]]; then
            echo "$env_value"
        elif [[ -n "$yaml_default" ]]; then
            echo "$yaml_default"
        else
            echo "$default"
        fi
    elif [[ -n "$yaml_value" && "$yaml_value" != "null" ]]; then
        # Plain YAML value
        echo "$yaml_value"
    else
        echo "$default"
    fi
}

# Check required environment variables
check_env() {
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

    # Check for required tools
    command -v yq &> /dev/null || {
        echo -e "${RED}yq is required. Install with: brew install yq${NC}"
        exit 1
    }
    command -v jq &> /dev/null || {
        echo -e "${RED}jq is required. Install with: brew install jq${NC}"
        exit 1
    }
}

# Get base64 auth header
get_auth() {
    echo -n "$JIRA_EMAIL:$JIRA_API_TOKEN" | base64
}

# Make Jira API request
jira_api() {
    local method="$1"
    local endpoint="$2"
    local data="$3"

    local auth=$(get_auth)
    local url="${JIRA_BASE_URL}/rest/api/3${endpoint}"

    if [[ -n "$data" ]]; then
        curl -s -X "$method" "$url" \
            -H "Authorization: Basic $auth" \
            -H "Content-Type: application/json" \
            -H "Accept: application/json" \
            -d "$data"
    else
        curl -s -X "$method" "$url" \
            -H "Authorization: Basic $auth" \
            -H "Content-Type: application/json" \
            -H "Accept: application/json"
    fi
}

# Build ADF (Atlassian Document Format) from text
build_adf() {
    local text="$1"
    jq -n --arg text "$text" '{
        type: "doc",
        version: 1,
        content: [{
            type: "paragraph",
            content: [{
                type: "text",
                text: $text
            }]
        }]
    }'
}

# Search for existing issue by summary
search_issue() {
    local project="$1"
    local summary="$2"
    local issue_type="${3:-}"

    local jql="project = $project AND summary ~ \"$summary\""
    [[ -n "$issue_type" ]] && jql="$jql AND issuetype = \"$issue_type\""

    local encoded_jql=$(python3 -c "import urllib.parse; print(urllib.parse.quote('''$jql'''))")

    local response=$(jira_api GET "/search/jql?jql=$encoded_jql&maxResults=1&fields=key")

    if echo "$response" | jq -e '.issues[0].key' > /dev/null 2>&1; then
        echo "$response" | jq -r '.issues[0].key'
    else
        echo ""
    fi
}

# Create issue in Jira
create_issue() {
    local payload="$1"

    local response=$(jira_api POST "/issue" "$payload")

    if echo "$response" | jq -e '.key' > /dev/null 2>&1; then
        echo "$response" | jq -r '.key'
    else
        echo -e "${RED}Failed to create issue:${NC}" >&2
        echo "$response" | jq -r '.errors // .errorMessages // .' >&2
        echo ""
    fi
}

# Ensure component exists, create if not
ensure_component() {
    local project="$1"
    local name="$2"

    # Get existing components
    local components=$(jira_api GET "/project/$project/components")

    local component_id=$(echo "$components" | jq -r --arg name "$name" '.[] | select(.name == $name) | .id')

    if [[ -n "$component_id" ]]; then
        echo "$component_id"
        return
    fi

    # Create component
    local response=$(jira_api POST "/component" "{\"name\": \"$name\", \"project\": \"$project\"}")

    if echo "$response" | jq -e '.id' > /dev/null 2>&1; then
        echo "$response" | jq -r '.id'
    else
        echo -e "${YELLOW}Warning: Could not create component '$name'${NC}" >&2
        echo ""
    fi
}

# Create issue link (blocks relationship)
create_link() {
    local blocker="$1"
    local blocked="$2"

    local payload=$(jq -n \
        --arg blocker "$blocker" \
        --arg blocked "$blocked" \
        '{
            type: { name: "Blocks" },
            outwardIssue: { key: $blocker },
            inwardIssue: { key: $blocked }
        }')

    jira_api POST "/issueLink" "$payload" > /dev/null 2>&1
}

# Parse tickets.yaml and import to Jira
import_tickets() {
    local file="$1"

    if [[ ! -f "$file" ]]; then
        echo -e "${RED}Tickets file not found: $file${NC}"
        exit 1
    fi

    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${NC}  📥 Importing tickets to Jira                                ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════╝${NC}"
    echo ""

    # Read raw configuration from YAML (may contain ${VAR:-default} syntax)
    local yaml_project=$(yq '.project_key // ""' "$file")
    local yaml_issue_type=$(yq '.issue_type // ""' "$file")
    local yaml_epic_type=$(yq '.epic_issue_type // ""' "$file")

    # Resolve configuration with priority: CLI > env var > YAML default
    local project=$(resolve_config "$CLI_PROJECT" "$yaml_project" "LMT")
    local issue_type=$(resolve_config "$CLI_ISSUE_TYPE" "$yaml_issue_type" "Task")
    local epic_type=$(resolve_config "$CLI_EPIC_TYPE" "$yaml_epic_type" "Epic")

    echo -e "${BLUE}Project:${NC} $project"
    echo -e "${BLUE}Issue Type:${NC} $issue_type"
    echo -e "${BLUE}Epic Type:${NC} $epic_type"
    echo ""

    # Get global labels
    local labels=$(yq -o=json '.global_labels // []' "$file")

    # Declare associative arrays
    declare -A epic_keys
    declare -A created_keys

    # ========================================
    # Step 1: Create/Find Epics
    # ========================================
    echo -e "${BLUE}📋 Processing Epics...${NC}"

    local epic_count=$(yq '.epics | keys | length' "$file")

    for ((i=0; i<epic_count; i++)); do
        local epic_id=$(yq ".epics | keys | .[$i]" "$file")
        local epic_summary=$(yq ".epics.$epic_id.summary" "$file")

        echo -n "  • $epic_id: $epic_summary ... "

        # Search for existing epic
        local existing=$(search_issue "$project" "$epic_summary" "Epic")

        if [[ -n "$existing" ]]; then
            echo -e "${GREEN}exists ($existing)${NC}"
            epic_keys[$epic_id]="$existing"
        else
            # Create epic
            local payload=$(jq -n \
                --arg project "$project" \
                --arg summary "$epic_summary" \
                '{
                    fields: {
                        project: { key: $project },
                        summary: $summary,
                        issuetype: { name: "Epic" }
                    }
                }')

            local key=$(create_issue "$payload")

            if [[ -n "$key" ]]; then
                echo -e "${GREEN}created ($key)${NC}"
                epic_keys[$epic_id]="$key"
            else
                echo -e "${RED}failed${NC}"
            fi
        fi
    done

    echo ""

    # ========================================
    # Step 2: Create/Find Tickets
    # ========================================
    echo -e "${BLUE}📋 Processing Tickets...${NC}"

    local ticket_count=$(yq '.tickets | length' "$file")

    for ((i=0; i<ticket_count; i++)); do
        local ref=$(yq ".tickets[$i].ref" "$file")
        local summary=$(yq ".tickets[$i].summary" "$file")
        local description=$(yq ".tickets[$i].description" "$file")
        local epic_ref=$(yq ".tickets[$i].epic" "$file")
        local component=$(yq ".tickets[$i].component // \"\"" "$file")
        local ticket_labels=$(yq -o=json ".tickets[$i].labels // []" "$file")

        echo -n "  • $ref: $summary ... "

        # Search for existing ticket
        local existing=$(search_issue "$project" "$summary")

        if [[ -n "$existing" ]]; then
            echo -e "${GREEN}exists ($existing)${NC}"
            created_keys[$ref]="$existing"
            continue
        fi

        # Get epic key
        local parent_key="${epic_keys[$epic_ref]:-}"

        # Build ADF description
        local adf_desc=$(build_adf "$description")

        # Merge global and ticket-specific labels (remove duplicates)
        local merged_labels=$(jq -n \
            --argjson global "$labels" \
            --argjson ticket "$ticket_labels" \
            '$global + $ticket | unique')

        # Build payload
        local payload=$(jq -n \
            --arg project "$project" \
            --arg summary "$summary" \
            --argjson description "$adf_desc" \
            --arg issueType "$issue_type" \
            --argjson labels "$merged_labels" \
            '{
                fields: {
                    project: { key: $project },
                    summary: $summary,
                    description: $description,
                    issuetype: { name: $issueType },
                    labels: $labels
                }
            }')

        # Add parent (epic) if exists
        if [[ -n "$parent_key" ]]; then
            payload=$(echo "$payload" | jq --arg parent "$parent_key" '.fields.parent = { key: $parent }')
        fi

        # Add component if specified
        if [[ -n "$component" && "$component" != "null" ]]; then
            local comp_id=$(ensure_component "$project" "$component")
            if [[ -n "$comp_id" ]]; then
                payload=$(echo "$payload" | jq --arg id "$comp_id" '.fields.components = [{ id: $id }]')
            fi
        fi

        local key=$(create_issue "$payload")

        if [[ -n "$key" ]]; then
            echo -e "${GREEN}created ($key)${NC}"
            created_keys[$ref]="$key"
        else
            echo -e "${RED}failed${NC}"
        fi
    done

    echo ""

    # ========================================
    # Step 3: Create Dependencies (Links)
    # ========================================
    echo -e "${BLUE}🔗 Creating dependencies...${NC}"

    for ((i=0; i<ticket_count; i++)); do
        local ref=$(yq ".tickets[$i].ref" "$file")
        local deps=$(yq -o=json ".tickets[$i].depends_on // []" "$file")

        local dep_count=$(echo "$deps" | jq 'length')

        if [[ "$dep_count" -gt 0 ]]; then
            local blocked_key="${created_keys[$ref]:-}"

            for ((j=0; j<dep_count; j++)); do
                local dep_ref=$(echo "$deps" | jq -r ".[$j]")
                local blocker_key="${created_keys[$dep_ref]:-}"

                if [[ -n "$blocked_key" && -n "$blocker_key" ]]; then
                    echo -n "  • $dep_ref ($blocker_key) blocks $ref ($blocked_key) ... "
                    create_link "$blocker_key" "$blocked_key"
                    echo -e "${GREEN}linked${NC}"
                fi
            done
        fi
    done

    echo ""

    # ========================================
    # Summary
    # ========================================
    echo -e "${GREEN}╔═══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║  ✅ Import completed!                                         ║${NC}"
    echo -e "${GREEN}╚═══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${BLUE}Created/Found tickets:${NC}"
    for ref in "${!created_keys[@]}"; do
        echo "  $ref → ${created_keys[$ref]}"
    done | sort
    echo ""
    echo -e "${BLUE}Jira Board:${NC} $JIRA_BASE_URL/jira/software/projects/$project/boards"
}

# Show help
show_help() {
    echo "Jira Import Script"
    echo ""
    echo "Usage: jira-import.sh [options] [tickets.yaml]"
    echo ""
    echo "Imports tickets from a YAML file into Jira. Creates epics, tasks,"
    echo "components, and dependency links."
    echo ""
    echo "Arguments:"
    echo "  tickets.yaml              Path to tickets file (default: ./tickets.yaml)"
    echo ""
    echo "Options:"
    echo "  -p, --project <key>       Project key (overrides YAML and env var)"
    echo "  -i, --issue-type <type>   Issue type for tickets (default: Task)"
    echo "  -e, --epic-type <type>    Issue type for epics (default: Epic)"
    echo "  -h, --help                Show this help message"
    echo ""
    echo "Environment Variables Required:"
    echo "  JIRA_BASE_URL             Your Jira instance URL"
    echo "  JIRA_EMAIL                Your Jira email"
    echo "  JIRA_API_TOKEN            Your Jira API token"
    echo ""
    echo "Environment Variables Optional (override YAML defaults):"
    echo "  JIRA_PROJECT_KEY          Project key (e.g., LMT)"
    echo "  JIRA_ISSUE_TYPE           Issue type for tickets (e.g., Task, Story)"
    echo "  JIRA_EPIC_ISSUE_TYPE      Issue type for epics (e.g., Epic)"
    echo ""
    echo "Configuration Priority (highest to lowest):"
    echo "  1. CLI arguments (--project, --issue-type, --epic-type)"
    echo "  2. Environment variables (JIRA_PROJECT_KEY, etc.)"
    echo "  3. YAML file defaults (project_key, issue_type, epic_issue_type)"
    echo ""
    echo "Example tickets.yaml format:"
    echo "  # Supports \${VAR:-default} syntax"
    echo "  project_key: \${JIRA_PROJECT_KEY:-LMT}"
    echo "  issue_type: \${JIRA_ISSUE_TYPE:-Task}"
    echo "  epic_issue_type: \${JIRA_EPIC_ISSUE_TYPE:-Epic}"
    echo ""
    echo "  epics:"
    echo "    BE-CORE:"
    echo "      summary: Backend Core Features"
    echo ""
    echo "  tickets:"
    echo "    - ref: LMT-1"
    echo "      epic: BE-CORE"
    echo "      component: backend"
    echo "      summary: Create Product Entity"
    echo "      depends_on: []"
    echo ""
    echo "Examples:"
    echo "  # Use YAML defaults"
    echo "  ./jira-import.sh tickets.yaml"
    echo ""
    echo "  # Override project key via CLI"
    echo "  ./jira-import.sh tickets.yaml --project ABC"
    echo ""
    echo "  # Override via environment variables"
    echo "  JIRA_PROJECT_KEY=ABC ./jira-import.sh tickets.yaml"
    echo ""
    echo "  # Use Story instead of Task"
    echo "  ./jira-import.sh tickets.yaml --issue-type Story"
}

# Main
main() {
    parse_args "$@"
    check_env
    import_tickets "$TICKETS_FILE"
}

main "$@"
