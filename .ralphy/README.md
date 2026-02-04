# Ralph - Autonomous Development Agent

AI-powered development automation for fullstack applications.

## Supported Project Types

| Type | Backend | Frontend |
|------|---------|----------|
| **Backend** | Spring Boot (Java) | - |
| **Frontend** | - | React + TypeScript |
| **Fullstack** | Spring Boot | React + TypeScript |

## Quick Start

```bash
# 1. Set environment variables
export JIRA_BASE_URL="https://your-domain.atlassian.net"
export JIRA_EMAIL="your-email@company.com"
export JIRA_API_TOKEN="your-api-token"
export JIRA_PROJECT_KEY="LMT"

# 2. Import tickets to Jira
.ralphy/scripts/jira-import.sh tickets.yaml

# 3. Run Ralph (your tickets, active sprint)
.ralphy/scripts/ralph-jira.sh --my-tickets --active-sprint
```

---

## Project Structure

### Backend (Monolithic Spring Boot)

```
backend/
├── pom.xml
└── src/
    ├── main/
    │   ├── java/com/<group>/<package>/
    │   │   ├── Application.java
    │   │   ├── product/
    │   │   │   ├── Product.java           # Entity
    │   │   │   ├── ProductRepository.java # Repository
    │   │   │   ├── ProductService.java    # Service + DTOs
    │   │   │   └── ProductController.java # REST API
    │   │   └── ...
    │   └── resources/
    │       ├── application.yml
    │       └── db/migration/              # Flyway migrations
    └── test/
```

### Frontend (React + TypeScript)

```
frontend/
├── package.json
├── vite.config.ts
└── src/
    ├── components/     # Reusable UI components
    ├── pages/          # Page components
    ├── services/       # API calls (axios)
    ├── hooks/          # Custom React hooks
    └── types/          # TypeScript interfaces
```

---

## Scripts

### ralph-jira.sh - Main Workflow

```bash
# Basic usage (all tickets)
.ralphy/scripts/ralph-jira.sh

# ═══════════════════════════════════════════════════════════════
# FILTERING (Recommended for teams)
# ═══════════════════════════════════════════════════════════════

# Your tickets from active sprint
.ralphy/scripts/ralph-jira.sh --my-tickets --active-sprint

# Specific developer's tickets from a named sprint
.ralphy/scripts/ralph-jira.sh --assignee john@company.com --sprint "Sprint 5"

# Using environment variables
export JIRA_ASSIGNEE="me"
export JIRA_SPRINT="active"
.ralphy/scripts/ralph-jira.sh

# ═══════════════════════════════════════════════════════════════
# PROJECT TYPE
# ═══════════════════════════════════════════════════════════════

# Backend only
.ralphy/scripts/ralph-jira.sh --backend-only --my-tickets --active-sprint

# Frontend only
.ralphy/scripts/ralph-jira.sh --frontend-only --my-tickets --active-sprint

# ═══════════════════════════════════════════════════════════════
# OTHER OPTIONS
# ═══════════════════════════════════════════════════════════════

# Preview only (sync but don't implement)
.ralphy/scripts/ralph-jira.sh --sync-only --my-tickets --active-sprint

# Custom retry settings for overnight runs
.ralphy/scripts/ralph-jira.sh --my-tickets --active-sprint --retries 5 --retry-delay 15
```

**Filtering Options:**

| CLI Flag | Environment Variable | Description |
|----------|---------------------|-------------|
| `--my-tickets` | `JIRA_ASSIGNEE="me"` | Your tickets only |
| `--active-sprint` | `JIRA_SPRINT="active"` | Active sprint only |
| `--assignee <email>` | `JIRA_ASSIGNEE="<email>"` | Specific developer |
| `--sprint <name>` | `JIRA_SPRINT="<name>"` | Specific sprint |

**How Filtering Works (JQL):**

| Setting | Generated JQL |
|---------|---------------|
| `--my-tickets` | `assignee = currentUser()` |
| `--active-sprint` | `sprint in openSprints()` |
| `--assignee john@co.com` | `assignee = "john@co.com"` |
| `--sprint "Sprint 5"` | `sprint = "Sprint 5"` |

**Other Options:**

| Option | Description |
|--------|-------------|
| `--backend-only` | Only work on backend code |
| `--frontend-only` | Only work on frontend code |
| `--max <n>` | Max tickets to process (default: 10) |
| `--sync-only` | Only sync, don't implement |
| `--no-push` | Don't push to GitHub |

### jira-sync.sh - Jira Operations

```bash
# Sync tickets to prd.json
.ralphy/scripts/jira-sync.sh sync LMT
.ralphy/scripts/jira-sync.sh sync LMT me active

# View ticket
.ralphy/scripts/jira-sync.sh fetch LMT-123

# Test connection
.ralphy/scripts/jira-sync.sh test
```

### jira-import.sh - Import Tickets

```bash
# Basic usage (uses YAML defaults)
.ralphy/scripts/jira-import.sh tickets.yaml

# Override project key
.ralphy/scripts/jira-import.sh tickets.yaml --project ABC

# Override issue types
.ralphy/scripts/jira-import.sh tickets.yaml --issue-type Story --epic-type Epic

# Using environment variables
JIRA_PROJECT_KEY=ABC JIRA_ISSUE_TYPE=Story .ralphy/scripts/jira-import.sh tickets.yaml
```

**Import Options:**

| Option | Environment Variable | Description |
|--------|---------------------|-------------|
| `-p, --project <key>` | `JIRA_PROJECT_KEY` | Project key (e.g., LMT) |
| `-i, --issue-type <type>` | `JIRA_ISSUE_TYPE` | Issue type for tickets (default: Task) |
| `-e, --epic-type <type>` | `JIRA_EPIC_ISSUE_TYPE` | Issue type for epics (default: Epic) |

**Configuration Priority:** CLI args > Environment variables > YAML defaults

---

## tickets.yaml Format

```yaml
# ═══════════════════════════════════════════════════════════════
# CONFIGURATION (supports ${VAR:-default} syntax)
# ═══════════════════════════════════════════════════════════════
project_key: ${JIRA_PROJECT_KEY:-LMT}
issue_type: ${JIRA_ISSUE_TYPE:-Task}
epic_issue_type: ${JIRA_EPIC_ISSUE_TYPE:-Epic}

# Labels applied to all tickets
global_labels:
  - fullstack
  - cms

# ═══════════════════════════════════════════════════════════════
# EPICS
# ═══════════════════════════════════════════════════════════════
epics:
  BE-CORE:
    name: Backend Core
    summary: Backend Core Entities & Infrastructure
  BE-API:
    name: Backend APIs
    summary: Backend REST API Endpoints
  FE-CORE:
    name: Frontend Core
    summary: Frontend Core Setup & Components

# ═══════════════════════════════════════════════════════════════
# TICKETS
# ═══════════════════════════════════════════════════════════════
tickets:
  - ref: LMT-1                    # Reference ID (for dependencies)
    epic: BE-CORE                 # Epic reference
    component: backend            # Jira component
    labels: [backend, entity]     # Ticket-specific labels
    summary: Create Product Entity
    depends_on: []                # No dependencies
    description: |
      ## Description
      Create Product entity for managing product catalog.

      ## Acceptance Criteria
      - Entity with UUID primary key
      - Flyway migration V2__create_products.sql
      - Repository with CRUD operations
      - Unit tests pass

  - ref: LMT-2
    epic: BE-API
    component: backend
    labels: [backend, api]
    depends_on: [LMT-1]           # Depends on LMT-1
    summary: Add Product API Endpoints
    description: |
      ## Acceptance Criteria
      - GET /v1/products - paginated list
      - POST /v1/products - create
      - Unit tests
```

**Ticket Fields:**

| Field | Required | Description |
|-------|----------|-------------|
| `ref` | Yes | Reference ID for dependencies |
| `epic` | Yes | Epic reference from epics section |
| `summary` | Yes | Ticket title |
| `description` | Yes | Detailed description (markdown) |
| `depends_on` | Yes | Array of dependent ticket refs |
| `component` | No | Jira component name |
| `labels` | No | Ticket-specific labels (merged with global) |

---

## Code Conventions

### Backend (Java)

| Pattern | Convention |
|---------|------------|
| Primary Key | UUID |
| Timestamps | Instant |
| DI | @RequiredArgsConstructor |
| DTOs | Java records (nested in Service) |
| API Paths | /v1/resource |
| Schema | app |
| Migrations | V{n}__description.sql |

### Frontend (TypeScript)

| Pattern | Convention |
|---------|------------|
| Components | Functional + hooks |
| Data Fetching | TanStack Query |
| Styling | Tailwind CSS |
| API Client | Axios |
| Types | TypeScript interfaces |

---

## Environment Variables

```bash
# ═══════════════════════════════════════════════════════════════
# REQUIRED - Jira Connection
# ═══════════════════════════════════════════════════════════════
export JIRA_BASE_URL="https://your-domain.atlassian.net"
export JIRA_EMAIL="your-email@company.com"
export JIRA_API_TOKEN="your-api-token"

# ═══════════════════════════════════════════════════════════════
# OPTIONAL - Import Configuration (jira-import.sh)
# ═══════════════════════════════════════════════════════════════
export JIRA_PROJECT_KEY="LMT"           # Project key
export JIRA_ISSUE_TYPE="Task"           # Issue type for tickets (Task, Story, etc.)
export JIRA_EPIC_ISSUE_TYPE="Epic"      # Issue type for epics

# ═══════════════════════════════════════════════════════════════
# OPTIONAL - Filtering (ralph-jira.sh)
# ═══════════════════════════════════════════════════════════════
export JIRA_ASSIGNEE="me"               # "me" or email address
export JIRA_SPRINT="active"             # "active" or sprint name

# ═══════════════════════════════════════════════════════════════
# OPTIONAL - Bootstrap (new projects)
# ═══════════════════════════════════════════════════════════════
export APP_NAME="myapp"
export GROUP="example"
export PACKAGE="app"
```

**Variable Reference:**

| Variable | Used By | Description |
|----------|---------|-------------|
| `JIRA_BASE_URL` | All scripts | Jira instance URL |
| `JIRA_EMAIL` | All scripts | Jira account email |
| `JIRA_API_TOKEN` | All scripts | Jira API token |
| `JIRA_PROJECT_KEY` | jira-import.sh | Project key (e.g., LMT) |
| `JIRA_ISSUE_TYPE` | jira-import.sh | Issue type for tickets |
| `JIRA_EPIC_ISSUE_TYPE` | jira-import.sh | Issue type for epics |
| `JIRA_ASSIGNEE` | ralph-jira.sh | Filter by assignee |
| `JIRA_SPRINT` | ralph-jira.sh | Filter by sprint |

---

## Workflow

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│  Jira Sync  │ --> │   Claude    │ --> │    Test     │ --> │  PR + QA    │
│  (filter)   │     │  Implement  │     │   (pass)    │     │ Transition  │
└─────────────┘     └─────────────┘     └─────────────┘     └─────────────┘
```

1. **Sync** - Fetch tickets from Jira (with filters)
2. **Implement** - Claude Code implements each ticket
3. **Test** - Run `mvn test` and/or `npm test`
4. **Complete** - Push, create PR, transition to QA

---

## Multi-Developer Teams

Each developer runs Ralph with their own filters:

```bash
# Developer 1's machine
export JIRA_ASSIGNEE="me"
export JIRA_SPRINT="active"
.ralphy/scripts/ralph-jira.sh
# → Only processes Developer 1's tickets

# Developer 2's machine
export JIRA_ASSIGNEE="me"
export JIRA_SPRINT="active"
.ralphy/scripts/ralph-jira.sh
# → Only processes Developer 2's tickets
```

Or using CLI flags:

```bash
.ralphy/scripts/ralph-jira.sh --my-tickets --active-sprint
```

This ensures:
- Developers don't step on each other's tickets
- Only current sprint work is processed
- Safe for overnight/background runs

---

## Retry Mechanism

Ralph automatically retries on transient failures (network issues, token expiry, etc.):

| Operation | Retries | Backoff |
|-----------|---------|---------|
| Git push | 3 | Exponential (10s → 20s → 40s) |
| PR creation | 3 | Exponential |
| Jira API calls | 3 | Exponential |

**Configuration (CLI flags):**

```bash
.ralphy/scripts/ralph-jira.sh --retries 5 --retry-delay 15
```

| Option | Default | Description |
|--------|---------|-------------|
| `--retries <n>` | 3 | Max retry attempts |
| `--retry-delay <sec>` | 10 | Initial delay between retries |

**Example output on retry:**

```
[Attempt 1/3] Pushing to origin/feature/lmt-69
⚠️  Failed (exit code: 128). Retrying in 10s...
[Attempt 2/3] Pushing to origin/feature/lmt-69
✅ Pushed to origin/feature/lmt-69
```

**What triggers retries:**
- Git push failures (SSH/network issues)
- GitHub API errors (rate limits, timeouts)
- Jira API errors (except auth failures 401/403)

**What does NOT retry:**
- Authentication failures (401/403) - stops immediately
- Test failures - stops for manual intervention
- Claude implementation failures - stops for review
