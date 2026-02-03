# Fullstack Application

Autonomous AI-powered development using Ralph + Jira integration.

**Supported Stack:**
- **Backend**: Spring Boot (Java) - Monolithic
- **Frontend**: React + TypeScript

---

## Project Structure

```
project/
├── backend/                    # Spring Boot monolithic app
│   ├── pom.xml
│   └── src/main/java/com/<group>/<package>/
│       ├── Application.java
│       ├── product/            # Feature package
│       │   ├── Product.java
│       │   ├── ProductRepository.java
│       │   ├── ProductService.java
│       │   └── ProductController.java
│       └── ...
│
├── frontend/                   # React + TypeScript app
│   ├── package.json
│   └── src/
│       ├── components/
│       ├── pages/
│       ├── services/
│       └── hooks/
│
├── .ralphy/                    # Ralph automation
└── docker-compose.yml          # Infrastructure
```

---

## Workflow Overview

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│   Step 1    │     │   Step 2    │     │   Step 3    │     │   Step 4    │     │   Step 5    │
│  Create     │ --> │  Upload to  │ --> │  Sync to    │ --> │   Ralph     │ --> │  PR + Jira  │
│tickets.yaml │     │    Jira     │     │  prd.json   │     │ Implements  │     │  to "In QA" │
└─────────────┘     └─────────────┘     └─────────────┘     └─────────────┘     └─────────────┘
```

**Jira Status Flow:**
```
TO DO  <-->  IN PROGRESS  -->  IN QA  -->  DONE
                  │               ^
                  │               │
                  └───────────────┘
                   (after PR created)
```

---

## Quick Start

```bash
# 1. Set environment variables
export JIRA_BASE_URL="https://your-domain.atlassian.net"
export JIRA_EMAIL="your-email@company.com"
export JIRA_API_TOKEN="your-api-token"
export JIRA_PROJECT_KEY="LMT"

# 2. Create tickets.yaml (see format below)
vim tickets.yaml

# 3. Import to Jira
.ralphy/scripts/jira-import.sh tickets.yaml

# 4. Start infrastructure
docker-compose up -d

# 5. Run Ralph (your tickets from active sprint)
.ralphy/scripts/ralph-jira.sh --my-tickets --active-sprint
```

---

## Step 1: Create tickets.yaml

```yaml
# Configuration (supports ${VAR:-default} syntax)
project_key: ${JIRA_PROJECT_KEY:-LMT}
issue_type: ${JIRA_ISSUE_TYPE:-Task}
epic_issue_type: ${JIRA_EPIC_ISSUE_TYPE:-Epic}

global_labels:
  - fullstack
  - cms

epics:
  BE-CORE:
    name: Backend Core
    summary: Backend Core Entities & Infrastructure
  FE-CORE:
    name: Frontend Core
    summary: Frontend Core Setup & Components

tickets:
  # Backend ticket
  - ref: LMT-1
    epic: BE-CORE
    component: backend
    labels: [backend, entity]
    summary: Create Product Entity
    description: |
      ## Acceptance Criteria
      - Entity with UUID primary key
      - Flyway migration created
      - Repository with CRUD operations
    depends_on: []

  # Frontend ticket (depends on backend)
  - ref: LMT-12
    epic: FE-CORE
    component: frontend
    labels: [frontend, setup]
    summary: Setup Frontend Project Structure
    depends_on: []
```

---

## Step 2: Upload to Jira

```bash
# Basic usage (uses YAML defaults)
.ralphy/scripts/jira-import.sh tickets.yaml

# Override project key
.ralphy/scripts/jira-import.sh tickets.yaml --project ABC

# Override issue types
.ralphy/scripts/jira-import.sh tickets.yaml --issue-type Story --epic-type Epic

# Or use environment variables
JIRA_PROJECT_KEY=ABC JIRA_ISSUE_TYPE=Story .ralphy/scripts/jira-import.sh tickets.yaml
```

**Import Options:**

| CLI Flag | Environment Variable | Description |
|----------|---------------------|-------------|
| `-p, --project <key>` | `JIRA_PROJECT_KEY` | Project key (e.g., LMT) |
| `-i, --issue-type <type>` | `JIRA_ISSUE_TYPE` | Issue type for tickets (default: Task) |
| `-e, --epic-type <type>` | `JIRA_EPIC_ISSUE_TYPE` | Issue type for epics (default: Epic) |

**Configuration Priority (highest to lowest):**
1. CLI arguments (`--project`, `--issue-type`, `--epic-type`)
2. Environment variables (`JIRA_PROJECT_KEY`, `JIRA_ISSUE_TYPE`, `JIRA_EPIC_ISSUE_TYPE`)
3. YAML file defaults (`project_key`, `issue_type`, `epic_issue_type`)

---

## Step 3: Sync Tickets (Optional)

> **Note:** Step 4 (`ralph-jira.sh`) includes sync automatically. Use this to preview.

```bash
# Sync all tickets
.ralphy/scripts/jira-sync.sh sync LMT

# Sync with filters
.ralphy/scripts/jira-sync.sh sync LMT me active
.ralphy/scripts/jira-sync.sh sync LMT john@company.com "Sprint 5"
```

**Generated JQL:**

| Command | JQL Filter |
|---------|------------|
| `sync LMT` | All tickets |
| `sync LMT me active` | `assignee = currentUser() AND sprint in openSprints()` |
| `sync LMT john@company.com "Sprint 5"` | `assignee = "john@company.com" AND sprint = "Sprint 5"` |

---

## Step 4: Run Ralph

```bash
# ═══════════════════════════════════════════════════════════════
# FILTERING (Recommended for multi-developer teams)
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

.ralphy/scripts/ralph-jira.sh --max 5            # Limit to 5 tickets
.ralphy/scripts/ralph-jira.sh --sync-only        # Preview only
.ralphy/scripts/ralph-jira.sh --no-push          # Don't push to GitHub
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
| `--assignee john@company.com` | `assignee = "john@company.com"` |
| `--sprint "Sprint 5"` | `sprint = "Sprint 5"` |

---

## Retry Mechanism

Ralph automatically retries on transient failures (network issues, token expiry):

| Operation | Retries | Backoff |
|-----------|---------|---------|
| Git push | 3 | Exponential (10s → 20s → 40s) |
| PR creation | 3 | Exponential |
| Jira API | 3 | Exponential |

**Custom retry settings:**

```bash
.ralphy/scripts/ralph-jira.sh --my-tickets --active-sprint --retries 5 --retry-delay 15
```

| Option | Default | Description |
|--------|---------|-------------|
| `--retries <n>` | 3 | Max retry attempts |
| `--retry-delay <sec>` | 10 | Initial delay between retries |

**What retries:**
- Git push failures (SSH/network)
- GitHub API errors (rate limits)
- Jira API errors (timeouts)

**What does NOT retry:**
- Auth failures (401/403)
- Test failures
- Implementation failures

---

## Multi-Developer Teams

Each developer runs Ralph with their own filters:

```bash
# Developer 1's machine
.ralphy/scripts/ralph-jira.sh --my-tickets --active-sprint
# → Only processes Developer 1's tickets

# Developer 2's machine
.ralphy/scripts/ralph-jira.sh --my-tickets --active-sprint
# → Only processes Developer 2's tickets
```

Or using environment variables:

```bash
export JIRA_ASSIGNEE="me"
export JIRA_SPRINT="active"
.ralphy/scripts/ralph-jira.sh
```

---

## Scripts Reference

| Script | Purpose |
|--------|---------|
| `jira-import.sh tickets.yaml` | Upload tickets to Jira (uses YAML defaults) |
| `jira-import.sh tickets.yaml --project ABC` | Upload with custom project key |
| `jira-import.sh tickets.yaml --issue-type Story` | Upload with custom issue type |
| `jira-sync.sh sync LMT` | Sync all tickets to prd.json |
| `jira-sync.sh sync LMT me active` | Sync my tickets from active sprint |
| `ralph-jira.sh --my-tickets --active-sprint` | Run workflow for your tickets |
| `ralph-jira.sh --assignee john@company.com --sprint "Sprint 5"` | Run for specific developer/sprint |
| `ralph-jira.sh --sync-only` | Preview only (no implementation) |

---

## Prerequisites

```bash
# Install tools
brew install jq yq gh bash

# Authenticate GitHub
gh auth login

# Get Jira API token:
# https://id.atlassian.com/manage-profile/security/api-tokens
```

---

## More Documentation

See `.ralphy/README.md` for:
- Code patterns and conventions
- Backend/Frontend structure details
- Troubleshooting
