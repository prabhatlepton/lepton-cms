#!/bin/bash
# Initialize a new feature development cycle
# Usage: ./init-feature.sh <feature-name> [branch-name]

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RALPHY_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PROJECT_ROOT="$(cd "$RALPHY_DIR/.." && pwd)"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

FEATURE_NAME="${1:-}"
BRANCH_NAME="${2:-}"

# Show usage if no feature name
if [[ -z "$FEATURE_NAME" ]]; then
    echo "Usage: init-feature.sh <feature-name> [branch-name]"
    echo ""
    echo "Examples:"
    echo "  ./init-feature.sh user-notifications"
    echo "  ./init-feature.sh audit-logging feature/audit-v2"
    echo ""
    echo "This will:"
    echo "  1. Create/switch to feature branch"
    echo "  2. Create prd.json from template"
    echo "  3. Create progress.txt"
    echo "  4. Create AGENTS.md"
    exit 1
fi

# Default branch name
if [[ -z "$BRANCH_NAME" ]]; then
    BRANCH_NAME="feature/$FEATURE_NAME"
fi

echo ""
echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║${NC}  🚀 Initializing Feature: ${GREEN}$FEATURE_NAME${NC}"
echo -e "${CYAN}║${NC}     Branch: ${BLUE}$BRANCH_NAME${NC}"
echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════╝${NC}"
echo ""

cd "$PROJECT_ROOT"

# Check if in a git repo
if ! git rev-parse --git-dir > /dev/null 2>&1; then
    echo -e "${RED}❌ Not in a git repository${NC}"
    exit 1
fi

# Create or switch to feature branch
if git show-ref --verify --quiet "refs/heads/$BRANCH_NAME"; then
    echo -e "${YELLOW}📌 Branch exists, switching to it...${NC}"
    git checkout "$BRANCH_NAME"
else
    echo -e "${GREEN}🌿 Creating new branch...${NC}"
    git checkout -b "$BRANCH_NAME"
fi

# Create prd.json from template
if [[ ! -f "prd.json" ]]; then
    if [[ -f "$RALPHY_DIR/examples/prd.json.example" ]]; then
        cp "$RALPHY_DIR/examples/prd.json.example" prd.json

        # Update prd.json with feature name and branch
        if command -v jq &> /dev/null; then
            jq --arg name "$FEATURE_NAME" --arg branch "$BRANCH_NAME" \
               '.project = $name | .branchName = $branch' prd.json > tmp.json && mv tmp.json prd.json
        fi

        echo -e "${GREEN}✅ Created prd.json${NC}"
        echo -e "${YELLOW}   → Edit prd.json with your user stories${NC}"
    else
        # Create minimal prd.json
        cat > prd.json << EOF
{
  "project": "$FEATURE_NAME",
  "branchName": "$BRANCH_NAME",
  "description": "Description of $FEATURE_NAME feature",
  "userStories": [
    {
      "id": "US-001",
      "title": "First story title",
      "description": "What needs to be implemented",
      "acceptanceCriteria": [
        "Criterion 1",
        "Criterion 2"
      ],
      "priority": 1,
      "passes": false,
      "notes": "Implementation hints"
    }
  ]
}
EOF
        echo -e "${GREEN}✅ Created prd.json${NC}"
        echo -e "${YELLOW}   → Edit prd.json with your user stories${NC}"
    fi
else
    echo -e "${BLUE}ℹ️  prd.json already exists${NC}"
fi

# Create progress.txt
if [[ ! -f "progress.txt" ]]; then
    cat > progress.txt << 'EOF'
# Development Progress Log
# This file tracks learnings across iterations - NEVER overwrite, only append

## Codebase Patterns
<!-- Add discovered patterns here that should be reused -->


---

## Session Log

<!-- Each iteration appends a new entry below -->
EOF
    echo -e "${GREEN}✅ Created progress.txt${NC}"
else
    echo -e "${BLUE}ℹ️  progress.txt already exists${NC}"
fi

# Create AGENTS.md
if [[ ! -f "AGENTS.md" ]]; then
    if [[ -f "$RALPHY_DIR/examples/AGENTS.md.example" ]]; then
        cp "$RALPHY_DIR/examples/AGENTS.md.example" AGENTS.md
        echo -e "${GREEN}✅ Created AGENTS.md${NC}"
    fi
else
    echo -e "${BLUE}ℹ️  AGENTS.md already exists${NC}"
fi

echo ""
echo -e "${GREEN}╔═══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${GREEN}║  ✅ Feature initialized successfully!                          ║${NC}"
echo -e "${GREEN}╚═══════════════════════════════════════════════════════════════╝${NC}"
echo ""
echo -e "${BLUE}Next steps:${NC}"
echo ""
echo "  1. Edit prd.json with your user stories:"
echo -e "     ${CYAN}vim prd.json${NC}"
echo ""
echo "  2. Run the autonomous development loop:"
echo -e "     ${CYAN}.ralphy/scripts/ralph.sh${NC}"
echo ""
echo -e "${BLUE}Useful commands:${NC}"
echo ""
echo "  Check story status:"
echo -e "     ${CYAN}cat prd.json | jq '.userStories[] | {id, title, passes}'${NC}"
echo ""
echo "  View progress:"
echo -e "     ${CYAN}cat progress.txt${NC}"
echo ""
echo "  Run single iteration:"
echo -e "     ${CYAN}.ralphy/scripts/ralph.sh --max 1${NC}"
echo ""
echo "  Use Claude Code skills directly:"
echo -e "     ${CYAN}/prd${NC}        - Generate a PRD with user stories"
echo -e "     ${CYAN}/ralph${NC}      - Execute current story"
echo -e "     ${CYAN}/entity${NC}     - Create entity CRUD"
echo -e "     ${CYAN}/module${NC}     - Create new module"
echo -e "     ${CYAN}/migration${NC}  - Create database migration"
