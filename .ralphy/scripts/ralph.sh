#!/bin/bash
# Ralph - Autonomous AI Development Loop for LeptonMaps
# No external dependencies except: jq, git, claude (Claude Code CLI)

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RALPHY_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PROJECT_ROOT="$(cd "$RALPHY_DIR/.." && pwd)"

# Default configuration
MAX_ITERATIONS=10
PRD_FILE="prd.json"
PROGRESS_FILE="progress.txt"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

print_header() {
    echo ""
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║${NC}  🤖 ${BLUE}Ralph${NC} - LeptonMaps Autonomous Development Loop            ${CYAN}║${NC}"
    echo -e "${CYAN}║${NC}     Powered by Claude Code                                    ${CYAN}║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
}

print_iteration() {
    echo ""
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${YELLOW}  📋 Iteration $1 of $MAX_ITERATIONS${NC}"
    echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
}

print_success() {
    echo -e "${GREEN}╔═══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║  🎉 All stories complete! Development cycle finished.         ║${NC}"
    echo -e "${GREEN}╚═══════════════════════════════════════════════════════════════╝${NC}"
}

print_incomplete() {
    echo -e "${YELLOW}╔═══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${YELLOW}║  ⚠️  Max iterations reached. Some stories may be incomplete.   ║${NC}"
    echo -e "${YELLOW}╚═══════════════════════════════════════════════════════════════╝${NC}"
}

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --prd)
            PRD_FILE="$2"
            shift 2
            ;;
        --max)
            MAX_ITERATIONS="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: ralph.sh [OPTIONS] [max_iterations]"
            echo ""
            echo "Autonomous AI development loop that implements user stories from prd.json"
            echo ""
            echo "Options:"
            echo "  --prd <file>    PRD file to use (default: prd.json)"
            echo "  --max <n>       Maximum iterations (default: 10)"
            echo "  -h, --help      Show this help"
            echo ""
            echo "Examples:"
            echo "  ./ralph.sh                    # Run with defaults"
            echo "  ./ralph.sh --max 5            # Limit to 5 iterations"
            echo "  ./ralph.sh --prd tasks.json   # Use different PRD file"
            echo ""
            echo "Prerequisites:"
            echo "  - jq (brew install jq)"
            echo "  - git"
            echo "  - claude (brew install --cask claude-code)"
            echo "  - prd.json file with user stories"
            exit 0
            ;;
        *)
            if [[ "$1" =~ ^[0-9]+$ ]]; then
                MAX_ITERATIONS="$1"
            fi
            shift
            ;;
    esac
done

# Check prerequisites
check_prerequisites() {
    echo -e "${BLUE}🔍 Checking prerequisites...${NC}"

    local missing=()

    if ! command -v jq &> /dev/null; then
        missing+=("jq (install: brew install jq)")
    fi

    if ! command -v git &> /dev/null; then
        missing+=("git")
    fi

    if ! command -v claude &> /dev/null; then
        missing+=("claude (install: brew install --cask claude-code)")
    fi

    if [[ ! -f "$PRD_FILE" ]]; then
        missing+=("$PRD_FILE (run: .ralphy/scripts/init-feature.sh <feature-name>)")
    fi

    if [[ ${#missing[@]} -gt 0 ]]; then
        echo -e "${RED}❌ Missing prerequisites:${NC}"
        for item in "${missing[@]}"; do
            echo -e "   ${RED}•${NC} $item"
        done
        exit 1
    fi

    echo -e "${GREEN}✅ All prerequisites met${NC}"
}

# Initialize or update progress file
init_progress() {
    if [[ ! -f "$PROGRESS_FILE" ]]; then
        cat > "$PROGRESS_FILE" << 'EOF'
# Development Progress Log
# This file tracks learnings across iterations - NEVER overwrite, only append

## Codebase Patterns
<!-- Add discovered patterns here that should be reused -->


---

## Session Log

<!-- Each iteration appends a new entry below -->
EOF
        echo -e "${GREEN}✅ Created $PROGRESS_FILE${NC}"
    fi
}

# Initialize AGENTS.md if not exists
init_agents() {
    if [[ ! -f "AGENTS.md" ]] && [[ -f "$RALPHY_DIR/examples/AGENTS.md.example" ]]; then
        cp "$RALPHY_DIR/examples/AGENTS.md.example" AGENTS.md
        echo -e "${GREEN}✅ Created AGENTS.md${NC}"
    fi
}

# Archive previous run if branch changed
archive_previous_run() {
    local current_branch=$(git branch --show-current 2>/dev/null || echo "unknown")
    local last_branch=""

    if [[ -f ".last-branch" ]]; then
        last_branch=$(cat .last-branch)
    fi

    if [[ -n "$last_branch" && "$last_branch" != "$current_branch" ]]; then
        local archive_dir=".ralphy/archives/$(date +%Y%m%d_%H%M%S)_${last_branch}"
        mkdir -p "$archive_dir"

        [[ -f "$PRD_FILE" ]] && cp "$PRD_FILE" "$archive_dir/"
        [[ -f "$PROGRESS_FILE" ]] && cp "$PROGRESS_FILE" "$archive_dir/"

        echo -e "${YELLOW}📦 Archived previous run to $archive_dir${NC}"
    fi

    echo "$current_branch" > .last-branch
}

# Get next incomplete story
get_next_story() {
    jq -r '.userStories | map(select(.passes == false)) | sort_by(.priority) | .[0] | .id // empty' "$PRD_FILE"
}

# Get story details
get_story_details() {
    local story_id="$1"
    jq -r ".userStories[] | select(.id == \"$story_id\") | \"\(.id): \(.title)\"" "$PRD_FILE"
}

# Check if all stories are complete
all_stories_complete() {
    local incomplete=$(jq -r '.userStories | map(select(.passes == false)) | length' "$PRD_FILE")
    [[ "$incomplete" -eq 0 ]]
}

# Count stories
count_stories() {
    local total=$(jq -r '.userStories | length' "$PRD_FILE")
    local complete=$(jq -r '.userStories | map(select(.passes == true)) | length' "$PRD_FILE")
    echo "$complete/$total"
}

# Create the prompt for Claude
create_prompt() {
    local story_id="$1"

    cat << PROMPT
You are Ralph, an autonomous development agent working on the LeptonMaps project.

## Your Current Task

Implement story: $story_id

## Instructions

1. **Read context files:**
   - prd.json (understand all stories)
   - progress.txt (learn from previous iterations)
   - AGENTS.md (project patterns)
   - .ralphy/config.yaml (coding rules)

2. **Implement ONLY story $story_id** - one story per iteration

3. **Follow LeptonMaps patterns:**
   - UUID primary keys
   - Instant for timestamps
   - @RequiredArgsConstructor (no @Autowired)
   - Nested Java records for DTOs
   - /v1/ API paths (not /api/v1/)
   - LeptonException for errors

4. **Run quality checks:**
   \`\`\`bash
   ./mvnw compile -pl <module>
   ./mvnw test -pl <module>
   \`\`\`

5. **If checks pass, commit:**
   \`\`\`bash
   git add <files>
   git commit -m "feat: [$story_id] - Story title"
   \`\`\`

6. **Update prd.json** - set passes: true for $story_id

7. **Append to progress.txt** (never overwrite):
   \`\`\`markdown
   ---
   ## [$(date +%Y-%m-%d\ %H:%M)] Story $story_id: <title>

   ### Implemented
   - What was done

   ### Files Changed
   - file1.java
   - file2.java

   ### Learnings
   - Patterns discovered
   \`\`\`

## Completion Signal

After successful commit and PRD update, respond with:
\`\`\`
<promise>COMPLETE</promise>
\`\`\`

If you cannot complete the story, explain why and do NOT mark it as passes: true.

## Begin

Read prd.json now and implement story $story_id.
PROMPT
}

# Run Claude Code with the prompt
run_claude() {
    local prompt="$1"

    # Use claude with print mode to capture output
    echo "$prompt" | claude --dangerously-skip-permissions --print 2>&1
}

# Main execution loop
main() {
    print_header

    cd "$PROJECT_ROOT"

    check_prerequisites
    init_progress
    init_agents
    archive_previous_run

    echo ""
    echo -e "${BLUE}📄 PRD: $PRD_FILE${NC}"
    echo -e "${BLUE}📊 Stories: $(count_stories) complete${NC}"
    echo -e "${BLUE}🔄 Max iterations: $MAX_ITERATIONS${NC}"

    local iteration=1

    while [[ $iteration -le $MAX_ITERATIONS ]]; do
        print_iteration $iteration

        # Check if all stories are complete
        if all_stories_complete; then
            print_success
            echo ""
            echo "Summary:"
            echo "  - All $(jq -r '.userStories | length' "$PRD_FILE") stories completed"
            echo "  - Check progress.txt for implementation details"
            echo "  - Review commits: git log --oneline"
            exit 0
        fi

        # Get next story
        local next_story=$(get_next_story)
        if [[ -z "$next_story" ]]; then
            echo -e "${GREEN}✅ No more stories to implement.${NC}"
            exit 0
        fi

        local story_details=$(get_story_details "$next_story")
        echo -e "${BLUE}🎯 Working on: $story_details${NC}"
        echo ""

        # Create prompt and run Claude
        local prompt=$(create_prompt "$next_story")

        echo -e "${CYAN}🤖 Running Claude Code...${NC}"
        echo ""

        local output=$(run_claude "$prompt")

        # Check for completion signal
        if echo "$output" | grep -q "<promise>COMPLETE</promise>"; then
            echo ""
            echo -e "${GREEN}✅ Story $next_story completed successfully${NC}"
        else
            echo ""
            echo -e "${YELLOW}⚠️  Story $next_story may not be complete${NC}"
            echo -e "${YELLOW}   Check progress.txt for details${NC}"
        fi

        # Show progress
        echo ""
        echo -e "${BLUE}📊 Progress: $(count_stories) stories complete${NC}"

        ((iteration++))

        # Small delay between iterations
        if [[ $iteration -le $MAX_ITERATIONS ]] && ! all_stories_complete; then
            echo ""
            echo -e "${CYAN}⏳ Starting next iteration in 3 seconds...${NC}"
            sleep 3
        fi
    done

    print_incomplete
    echo ""
    echo "Next steps:"
    echo "  - Check incomplete stories: cat prd.json | jq '.userStories[] | select(.passes == false) | {id, title}'"
    echo "  - View progress: cat progress.txt"
    echo "  - Run again: .ralphy/scripts/ralph.sh"
}

main "$@"
