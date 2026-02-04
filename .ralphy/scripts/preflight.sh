#!/usr/bin/env bash
# Pre-flight checks and auto-fix for Ralph
# Source this file to get preflight_check() and auto_fix() functions

PREFLIGHT_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PREFLIGHT_RALPHY_DIR="$(cd "$PREFLIGHT_SCRIPT_DIR/.." && pwd)"
PREFLIGHT_PROJECT_ROOT="$(cd "$PREFLIGHT_RALPHY_DIR/.." && pwd)"
KNOWN_ISSUES_FILE="$PREFLIGHT_RALPHY_DIR/known_issues.yaml"
FIX_LOG_FILE="$PREFLIGHT_RALPHY_DIR/fix_history.log"

# Colors
P_RED='\033[0;31m'
P_GREEN='\033[0;32m'
P_YELLOW='\033[1;33m'
P_BLUE='\033[0;34m'
P_CYAN='\033[0;36m'
P_NC='\033[0m'

# ═══════════════════════════════════════════════════════════════════════════════
# LOGGING
# ═══════════════════════════════════════════════════════════════════════════════

log_fix() {
    local issue_id="$1"
    local result="$2"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[$timestamp] $issue_id: $result" >> "$FIX_LOG_FILE"
}

# ═══════════════════════════════════════════════════════════════════════════════
# PROJECT TYPE DETECTION
# ═══════════════════════════════════════════════════════════════════════════════

detect_project_structure() {
    local has_backend=false
    local has_frontend=false

    [[ -f "$PREFLIGHT_PROJECT_ROOT/backend/pom.xml" ]] && has_backend=true
    [[ -f "$PREFLIGHT_PROJECT_ROOT/frontend/package.json" ]] && has_frontend=true

    if $has_backend && $has_frontend; then
        echo "fullstack"
    elif $has_backend; then
        echo "backend"
    elif $has_frontend; then
        echo "frontend"
    else
        echo "unknown"
    fi
}

# ═══════════════════════════════════════════════════════════════════════════════
# GITIGNORE CHECKS
# ═══════════════════════════════════════════════════════════════════════════════

check_gitignore() {
    echo -e "${P_BLUE}   Checking .gitignore configuration...${P_NC}"

    local gitignore="$PREFLIGHT_PROJECT_ROOT/.gitignore"
    local issues=0

    # Check if .gitignore exists
    if [[ ! -f "$gitignore" ]]; then
        echo -e "${P_YELLOW}   ⚠️  No .gitignore found${P_NC}"
        return 1
    fi

    # Check for node_modules
    if [[ -d "$PREFLIGHT_PROJECT_ROOT/frontend" ]] || [[ -f "$PREFLIGHT_PROJECT_ROOT/package.json" ]]; then
        if ! grep -q "^node_modules" "$gitignore" 2>/dev/null; then
            echo -e "${P_YELLOW}   ⚠️  .gitignore missing node_modules/${P_NC}"
            ((issues++))
        fi
    fi

    # Check for common patterns that should be ignored
    local missing_patterns=()

    # Check target/ for Maven projects
    if [[ -f "$PREFLIGHT_PROJECT_ROOT/backend/pom.xml" ]] || [[ -f "$PREFLIGHT_PROJECT_ROOT/pom.xml" ]]; then
        if ! grep -q "^target/" "$gitignore" 2>/dev/null; then
            missing_patterns+=("target/")
        fi
    fi

    # Check dist/ for frontend projects
    if [[ -d "$PREFLIGHT_PROJECT_ROOT/frontend" ]]; then
        if ! grep -q "^dist/" "$gitignore" 2>/dev/null && ! grep -q "frontend/dist" "$gitignore" 2>/dev/null; then
            missing_patterns+=("dist/")
        fi
    fi

    # Check .env files
    if ! grep -q "^\.env" "$gitignore" 2>/dev/null; then
        missing_patterns+=(".env")
    fi

    if [[ ${#missing_patterns[@]} -gt 0 ]]; then
        echo -e "${P_YELLOW}   ⚠️  .gitignore missing: ${missing_patterns[*]}${P_NC}"
        ((issues++))
    fi

    if [[ $issues -eq 0 ]]; then
        echo -e "${P_GREEN}   ✅ .gitignore looks good${P_NC}"
        return 0
    fi

    return 1
}

auto_fix_gitignore() {
    echo -e "${P_BLUE}   🔧 Auto-fixing: Updating .gitignore...${P_NC}"

    local gitignore="$PREFLIGHT_PROJECT_ROOT/.gitignore"

    # Create .gitignore if it doesn't exist
    if [[ ! -f "$gitignore" ]]; then
        touch "$gitignore"
    fi

    local added=()

    # Add node_modules if frontend exists and not already in gitignore
    if [[ -d "$PREFLIGHT_PROJECT_ROOT/frontend" ]] || [[ -f "$PREFLIGHT_PROJECT_ROOT/package.json" ]]; then
        if ! grep -q "^node_modules" "$gitignore" 2>/dev/null; then
            echo "" >> "$gitignore"
            echo "# Node.js" >> "$gitignore"
            echo "node_modules/" >> "$gitignore"
            echo "npm-debug.log*" >> "$gitignore"
            added+=("node_modules/")
        fi
    fi

    # Add target/ if Maven project and not already in gitignore
    if [[ -f "$PREFLIGHT_PROJECT_ROOT/backend/pom.xml" ]] || [[ -f "$PREFLIGHT_PROJECT_ROOT/pom.xml" ]]; then
        if ! grep -q "^target/" "$gitignore" 2>/dev/null; then
            echo "" >> "$gitignore"
            echo "# Maven" >> "$gitignore"
            echo "target/" >> "$gitignore"
            added+=("target/")
        fi
    fi

    # Add dist/ if not present
    if ! grep -q "^dist/" "$gitignore" 2>/dev/null; then
        echo "" >> "$gitignore"
        echo "# Build output" >> "$gitignore"
        echo "dist/" >> "$gitignore"
        echo "build/" >> "$gitignore"
        added+=("dist/")
    fi

    # Add .env if not present
    if ! grep -q "^\.env" "$gitignore" 2>/dev/null; then
        echo "" >> "$gitignore"
        echo "# Environment" >> "$gitignore"
        echo ".env" >> "$gitignore"
        echo ".env.local" >> "$gitignore"
        echo ".env.*.local" >> "$gitignore"
        added+=(".env")
    fi

    # Add IDE files if not present
    if ! grep -q "^\.idea" "$gitignore" 2>/dev/null; then
        echo "" >> "$gitignore"
        echo "# IDE" >> "$gitignore"
        echo ".idea/" >> "$gitignore"
        echo ".vscode/" >> "$gitignore"
        echo "*.iml" >> "$gitignore"
        added+=(".idea/")
    fi

    # Add OS files if not present
    if ! grep -q "^\.DS_Store" "$gitignore" 2>/dev/null; then
        echo "" >> "$gitignore"
        echo "# OS" >> "$gitignore"
        echo ".DS_Store" >> "$gitignore"
        echo "Thumbs.db" >> "$gitignore"
        added+=(".DS_Store")
    fi

    if [[ ${#added[@]} -gt 0 ]]; then
        echo -e "${P_GREEN}   ✅ Added to .gitignore: ${added[*]}${P_NC}"
        log_fix "gitignore-missing" "auto-fixed: ${added[*]}"

        # If node_modules was already committed, warn about it
        if [[ " ${added[*]} " =~ " node_modules/ " ]]; then
            if git ls-files --error-unmatch "$PREFLIGHT_PROJECT_ROOT/frontend/node_modules" &>/dev/null 2>&1; then
                echo -e "${P_YELLOW}   ⚠️  node_modules is already tracked in git!${P_NC}"
                echo -e "${P_YELLOW}      Run: git rm -r --cached frontend/node_modules${P_NC}"
            fi
        fi

        return 0
    fi

    echo -e "${P_GREEN}   ✅ .gitignore already complete${P_NC}"
    return 0
}

# ═══════════════════════════════════════════════════════════════════════════════
# BACKEND PRE-FLIGHT CHECKS
# ═══════════════════════════════════════════════════════════════════════════════

check_backend_dependencies() {
    echo -e "${P_BLUE}   Checking backend dependencies...${P_NC}"

    if [[ ! -f "$PREFLIGHT_PROJECT_ROOT/backend/pom.xml" ]]; then
        echo -e "${P_YELLOW}   ⚠️  No backend/pom.xml found${P_NC}"
        return 0
    fi

    # Check for known problematic dependencies
    if grep -q "flyway-database-postgresql" "$PREFLIGHT_PROJECT_ROOT/backend/pom.xml" 2>/dev/null; then
        echo -e "${P_YELLOW}   ⚠️  Found flyway-database-postgresql (incompatible with Flyway 9.x)${P_NC}"
        return 1
    fi

    echo -e "${P_GREEN}   ✅ Backend dependencies look good${P_NC}"
    return 0
}

check_backend_compiles() {
    echo -e "${P_BLUE}   Checking backend compiles...${P_NC}"

    if [[ ! -f "$PREFLIGHT_PROJECT_ROOT/backend/pom.xml" ]]; then
        return 0
    fi

    cd "$PREFLIGHT_PROJECT_ROOT/backend"
    if mvn compile -q -DskipTests 2>/dev/null; then
        echo -e "${P_GREEN}   ✅ Backend compiles successfully${P_NC}"
        cd "$PREFLIGHT_PROJECT_ROOT"
        return 0
    else
        echo -e "${P_RED}   ❌ Backend compilation failed${P_NC}"
        cd "$PREFLIGHT_PROJECT_ROOT"
        return 1
    fi
}

check_backend_test_config() {
    echo -e "${P_BLUE}   Checking backend test configuration...${P_NC}"

    local test_config="$PREFLIGHT_PROJECT_ROOT/backend/src/test/resources/application-test.yml"

    if [[ ! -f "$test_config" ]]; then
        echo -e "${P_YELLOW}   ⚠️  No test configuration found${P_NC}"
        return 0
    fi

    # Check if H2 is configured with schema initialization
    if grep -q "jdbc:h2:mem" "$test_config" && ! grep -q "INIT=CREATE SCHEMA" "$test_config"; then
        echo -e "${P_YELLOW}   ⚠️  H2 config missing schema initialization${P_NC}"
        return 1
    fi

    echo -e "${P_GREEN}   ✅ Backend test config looks good${P_NC}"
    return 0
}

# ═══════════════════════════════════════════════════════════════════════════════
# FRONTEND PRE-FLIGHT CHECKS
# ═══════════════════════════════════════════════════════════════════════════════

check_frontend_dependencies() {
    echo -e "${P_BLUE}   Checking frontend dependencies...${P_NC}"

    if [[ ! -f "$PREFLIGHT_PROJECT_ROOT/frontend/package.json" ]]; then
        echo -e "${P_YELLOW}   ⚠️  No frontend/package.json found${P_NC}"
        return 0
    fi

    if [[ ! -d "$PREFLIGHT_PROJECT_ROOT/frontend/node_modules" ]]; then
        echo -e "${P_YELLOW}   ⚠️  node_modules not found, needs npm install${P_NC}"
        return 1
    fi

    # Check if vitest is installed
    if [[ ! -f "$PREFLIGHT_PROJECT_ROOT/frontend/node_modules/.bin/vitest" ]]; then
        echo -e "${P_YELLOW}   ⚠️  vitest not installed${P_NC}"
        return 1
    fi

    echo -e "${P_GREEN}   ✅ Frontend dependencies installed${P_NC}"
    return 0
}

check_frontend_config() {
    echo -e "${P_BLUE}   Checking frontend configuration...${P_NC}"

    local vite_config="$PREFLIGHT_PROJECT_ROOT/frontend/vite.config.ts"

    if [[ ! -f "$vite_config" ]]; then
        echo -e "${P_YELLOW}   ⚠️  No vite.config.ts found${P_NC}"
        return 0
    fi

    # Check for passWithNoTests
    if ! grep -q "passWithNoTests" "$vite_config"; then
        echo -e "${P_YELLOW}   ⚠️  vite.config.ts missing passWithNoTests${P_NC}"
        return 1
    fi

    echo -e "${P_GREEN}   ✅ Frontend config looks good${P_NC}"
    return 0
}

check_frontend_builds() {
    echo -e "${P_BLUE}   Checking frontend builds...${P_NC}"

    if [[ ! -f "$PREFLIGHT_PROJECT_ROOT/frontend/package.json" ]]; then
        return 0
    fi

    cd "$PREFLIGHT_PROJECT_ROOT/frontend"
    if npm run build --silent 2>/dev/null; then
        echo -e "${P_GREEN}   ✅ Frontend builds successfully${P_NC}"
        cd "$PREFLIGHT_PROJECT_ROOT"
        return 0
    else
        echo -e "${P_RED}   ❌ Frontend build failed${P_NC}"
        cd "$PREFLIGHT_PROJECT_ROOT"
        return 1
    fi
}

# ═══════════════════════════════════════════════════════════════════════════════
# AUTO-FIX FUNCTIONS
# ═══════════════════════════════════════════════════════════════════════════════

auto_fix_flyway_dependency() {
    echo -e "${P_BLUE}   🔧 Auto-fixing: Removing flyway-database-postgresql...${P_NC}"

    local pom="$PREFLIGHT_PROJECT_ROOT/backend/pom.xml"

    # Remove the dependency block
    # This handles multi-line dependency blocks
    python3 - "$pom" << 'EOF'
import sys
import re

with open(sys.argv[1], 'r') as f:
    content = f.read()

# Remove flyway-database-postgresql dependency block
pattern = r'\s*<dependency>\s*<groupId>org\.flywaydb</groupId>\s*<artifactId>flyway-database-postgresql</artifactId>\s*</dependency>'
content = re.sub(pattern, '', content, flags=re.DOTALL)

with open(sys.argv[1], 'w') as f:
    f.write(content)
EOF

    if [[ $? -eq 0 ]]; then
        echo -e "${P_GREEN}   ✅ Fixed: Removed flyway-database-postgresql${P_NC}"
        log_fix "flyway-postgresql-missing" "auto-fixed"
        return 0
    else
        echo -e "${P_RED}   ❌ Failed to fix flyway dependency${P_NC}"
        return 1
    fi
}

auto_fix_h2_schema() {
    echo -e "${P_BLUE}   🔧 Auto-fixing: Adding H2 schema initialization...${P_NC}"

    local test_config="$PREFLIGHT_PROJECT_ROOT/backend/src/test/resources/application-test.yml"

    if [[ ! -f "$test_config" ]]; then
        echo -e "${P_YELLOW}   Creating test configuration...${P_NC}"
        mkdir -p "$(dirname "$test_config")"
        cat > "$test_config" << 'EOF'
spring:
  datasource:
    url: jdbc:h2:mem:testdb;MODE=PostgreSQL;DATABASE_TO_LOWER=TRUE;DEFAULT_NULL_ORDERING=HIGH;INIT=CREATE SCHEMA IF NOT EXISTS app
    username: sa
    password:
    driver-class-name: org.h2.Driver
  jpa:
    hibernate:
      ddl-auto: create-drop
    properties:
      hibernate:
        dialect: org.hibernate.dialect.H2Dialect
        default_schema: app
        format_sql: true
    show-sql: true
  flyway:
    enabled: false
EOF
        echo -e "${P_GREEN}   ✅ Created test configuration with H2 schema${P_NC}"
        log_fix "h2-schema-not-found" "created-config"
        return 0
    fi

    # Update existing config
    if grep -q "jdbc:h2:mem:testdb" "$test_config" && ! grep -q "INIT=CREATE SCHEMA" "$test_config"; then
        sed -i '' 's|jdbc:h2:mem:testdb[^"]*|jdbc:h2:mem:testdb;MODE=PostgreSQL;DATABASE_TO_LOWER=TRUE;DEFAULT_NULL_ORDERING=HIGH;INIT=CREATE SCHEMA IF NOT EXISTS app|g' "$test_config"

        # Also add default_schema if not present
        if ! grep -q "default_schema" "$test_config"; then
            sed -i '' '/hibernate:/a\
        default_schema: app' "$test_config"
        fi

        echo -e "${P_GREEN}   ✅ Fixed: Added H2 schema initialization${P_NC}"
        log_fix "h2-schema-not-found" "auto-fixed"
        return 0
    fi

    return 0
}

auto_fix_npm_install() {
    echo -e "${P_BLUE}   🔧 Auto-fixing: Installing frontend dependencies...${P_NC}"

    cd "$PREFLIGHT_PROJECT_ROOT/frontend"
    if npm install --silent 2>/dev/null; then
        echo -e "${P_GREEN}   ✅ Fixed: npm dependencies installed${P_NC}"
        log_fix "vitest-not-found" "auto-fixed"
        cd "$PREFLIGHT_PROJECT_ROOT"
        return 0
    else
        echo -e "${P_RED}   ❌ Failed to install npm dependencies${P_NC}"
        cd "$PREFLIGHT_PROJECT_ROOT"
        return 1
    fi
}

auto_fix_vitest_config() {
    echo -e "${P_BLUE}   🔧 Auto-fixing: Adding passWithNoTests to vite.config.ts...${P_NC}"

    local vite_config="$PREFLIGHT_PROJECT_ROOT/frontend/vite.config.ts"

    if [[ ! -f "$vite_config" ]]; then
        echo -e "${P_RED}   ❌ vite.config.ts not found${P_NC}"
        return 1
    fi

    # Add passWithNoTests to the test config
    if grep -q "test:" "$vite_config" && ! grep -q "passWithNoTests" "$vite_config"; then
        sed -i '' '/test: {/a\
    passWithNoTests: true,' "$vite_config"
        echo -e "${P_GREEN}   ✅ Fixed: Added passWithNoTests to vite.config.ts${P_NC}"
        log_fix "vitest-no-tests" "auto-fixed"
        return 0
    elif ! grep -q "test:" "$vite_config"; then
        # Need to add entire test section
        sed -i '' '/plugins:/a\
  test: {\
    passWithNoTests: true,\
    globals: true,\
    environment: "jsdom",\
  },' "$vite_config"
        echo -e "${P_GREEN}   ✅ Fixed: Added test config to vite.config.ts${P_NC}"
        log_fix "vitest-no-tests" "auto-fixed"
        return 0
    fi

    return 0
}

# ═══════════════════════════════════════════════════════════════════════════════
# MAIN PRE-FLIGHT CHECK
# ═══════════════════════════════════════════════════════════════════════════════

run_preflight_checks() {
    local auto_fix="${1:-true}"
    local project_type=$(detect_project_structure)
    local issues_found=0
    local issues_fixed=0

    echo ""
    echo -e "${P_CYAN}═══════════════════════════════════════════════════════════════${P_NC}"
    echo -e "${P_CYAN}  🔍 Pre-flight Checks (Project: $project_type)${P_NC}"
    echo -e "${P_CYAN}═══════════════════════════════════════════════════════════════${P_NC}"
    echo ""

    # Git configuration checks (applies to all projects)
    echo -e "${P_BLUE}📦 Git Configuration:${P_NC}"
    if ! check_gitignore; then
        ((issues_found++))
        if [[ "$auto_fix" == "true" ]]; then
            if auto_fix_gitignore; then
                ((issues_fixed++))
            fi
        fi
    fi
    echo ""

    # Backend checks
    if [[ "$project_type" == "backend" ]] || [[ "$project_type" == "fullstack" ]]; then
        echo -e "${P_BLUE}📦 Backend Checks:${P_NC}"

        if ! check_backend_dependencies; then
            ((issues_found++))
            if [[ "$auto_fix" == "true" ]]; then
                if auto_fix_flyway_dependency; then
                    ((issues_fixed++))
                fi
            fi
        fi

        if ! check_backend_test_config; then
            ((issues_found++))
            if [[ "$auto_fix" == "true" ]]; then
                if auto_fix_h2_schema; then
                    ((issues_fixed++))
                fi
            fi
        fi

        echo ""
    fi

    # Frontend checks
    if [[ "$project_type" == "frontend" ]] || [[ "$project_type" == "fullstack" ]]; then
        echo -e "${P_BLUE}📦 Frontend Checks:${P_NC}"

        if ! check_frontend_dependencies; then
            ((issues_found++))
            if [[ "$auto_fix" == "true" ]]; then
                if auto_fix_npm_install; then
                    ((issues_fixed++))
                fi
            fi
        fi

        if ! check_frontend_config; then
            ((issues_found++))
            if [[ "$auto_fix" == "true" ]]; then
                if auto_fix_vitest_config; then
                    ((issues_fixed++))
                fi
            fi
        fi

        echo ""
    fi

    # Summary
    echo -e "${P_CYAN}═══════════════════════════════════════════════════════════════${P_NC}"
    if [[ $issues_found -eq 0 ]]; then
        echo -e "${P_GREEN}  ✅ All pre-flight checks passed!${P_NC}"
    elif [[ $issues_fixed -eq $issues_found ]]; then
        echo -e "${P_GREEN}  ✅ Found $issues_found issue(s), all auto-fixed!${P_NC}"
    else
        local remaining=$((issues_found - issues_fixed))
        echo -e "${P_YELLOW}  ⚠️  Found $issues_found issue(s), fixed $issues_fixed, $remaining remaining${P_NC}"
    fi
    echo -e "${P_CYAN}═══════════════════════════════════════════════════════════════${P_NC}"
    echo ""

    # Return success if all issues were fixed
    [[ $((issues_found - issues_fixed)) -eq 0 ]]
}

# ═══════════════════════════════════════════════════════════════════════════════
# ERROR ANALYSIS
# ═══════════════════════════════════════════════════════════════════════════════

analyze_error() {
    local error_output="$1"

    echo -e "${P_BLUE}🔍 Analyzing error...${P_NC}"

    # Check against known issues
    if echo "$error_output" | grep -q "flyway-database-postgresql"; then
        echo -e "${P_YELLOW}   Detected: flyway-database-postgresql issue${P_NC}"
        echo "flyway-postgresql-missing"
        return 0
    fi

    if echo "$error_output" | grep -q "Schema.*not found"; then
        echo -e "${P_YELLOW}   Detected: H2 schema issue${P_NC}"
        echo "h2-schema-not-found"
        return 0
    fi

    if echo "$error_output" | grep -q "vitest: command not found"; then
        echo -e "${P_YELLOW}   Detected: vitest not installed${P_NC}"
        echo "vitest-not-found"
        return 0
    fi

    if echo "$error_output" | grep -qE "No test files found.*exit.*code 1"; then
        echo -e "${P_YELLOW}   Detected: vitest no tests issue${P_NC}"
        echo "vitest-no-tests"
        return 0
    fi

    if echo "$error_output" | grep -q "circular\|form a cycle"; then
        echo -e "${P_YELLOW}   Detected: circular dependency${P_NC}"
        echo "circular-dependency"
        return 0
    fi

    if echo "$error_output" | grep -qE "node_modules.*(tracked|committed)|large files detected"; then
        echo -e "${P_YELLOW}   Detected: gitignore issue${P_NC}"
        echo "gitignore-missing"
        return 0
    fi

    echo "unknown"
    return 1
}

attempt_auto_fix() {
    local issue_id="$1"

    case "$issue_id" in
        "flyway-postgresql-missing")
            auto_fix_flyway_dependency
            ;;
        "h2-schema-not-found")
            auto_fix_h2_schema
            ;;
        "vitest-not-found")
            auto_fix_npm_install
            ;;
        "vitest-no-tests")
            auto_fix_vitest_config
            ;;
        "gitignore-missing")
            auto_fix_gitignore
            ;;
        *)
            echo -e "${P_YELLOW}   No auto-fix available for: $issue_id${P_NC}"
            return 1
            ;;
    esac
}

# ═══════════════════════════════════════════════════════════════════════════════
# DRY RUN MODE
# ═══════════════════════════════════════════════════════════════════════════════

run_dry_run() {
    echo ""
    echo -e "${P_CYAN}═══════════════════════════════════════════════════════════════${P_NC}"
    echo -e "${P_CYAN}  🧪 DRY RUN MODE - Validating without making changes${P_NC}"
    echo -e "${P_CYAN}═══════════════════════════════════════════════════════════════${P_NC}"
    echo ""

    local all_passed=true
    local project_type=$(detect_project_structure)

    echo -e "${P_BLUE}Project Type: $project_type${P_NC}"
    echo ""

    # Run checks without auto-fix
    if ! run_preflight_checks "false"; then
        all_passed=false
    fi

    # Try to compile/build
    if [[ "$project_type" == "backend" ]] || [[ "$project_type" == "fullstack" ]]; then
        if ! check_backend_compiles; then
            all_passed=false
        fi
    fi

    if [[ "$project_type" == "frontend" ]] || [[ "$project_type" == "fullstack" ]]; then
        if [[ -d "$PREFLIGHT_PROJECT_ROOT/frontend/node_modules" ]]; then
            if ! check_frontend_builds; then
                all_passed=false
            fi
        fi
    fi

    echo ""
    if $all_passed; then
        echo -e "${P_GREEN}✅ DRY RUN PASSED - Ready to run Ralph!${P_NC}"
        return 0
    else
        echo -e "${P_RED}❌ DRY RUN FAILED - Issues need to be resolved${P_NC}"
        return 1
    fi
}
