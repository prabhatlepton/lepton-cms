# Lepton CMS

Autonomous AI-powered development using Ralph + Jira integration.

**Supported Stack:**
- **Backend**: Spring Boot 3.2 (Java 21) with PostgreSQL
- **Frontend**: React + TypeScript + Vite + TanStack Query

## Current Sprint: LMT Sprint 1

| Epic | Tickets | Description |
|------|---------|-------------|
| Backend Entities | LMT-118, 120, 122, 124, 126 | Product, Industry, CaseStudy, BlogPost, Lead |
| Backend API | LMT-119, 121, 123, 125, 127 | REST endpoints for all entities |
| Authentication | LMT-128 | JWT auth with Spring Security |
| Frontend Setup | LMT-129, 130, 131 | React project, UI components, layouts |
| Frontend Pages | LMT-132-140 | Products, CaseStudies, Blog, Contact, Home |
| Admin Portal | LMT-141, 142 | Login page and dashboard |

---

## Project Structure

```
project/
├── backend/                    # Spring Boot monolithic app
│   ├── pom.xml
│   └── src/main/java/com/<group>/<package>/
│       ├── Application.java
│       ├── config/             # Security, JWT configuration
│       ├── product/            # Feature package
│       │   ├── Product.java
│       │   ├── ProductRepository.java
│       │   ├── ProductService.java
│       │   └── ProductController.java
│       ├── auth/               # Authentication module
│       └── ...
│
├── frontend/                   # React + TypeScript app
│   ├── package.json
│   └── src/
│       ├── components/         # Reusable UI components
│       ├── pages/              # Route pages
│       ├── services/           # API clients
│       └── hooks/              # Custom React hooks
│
├── .ralphy/                    # Ralph automation scripts
│   ├── scripts/
│   │   ├── ralph-jira.sh       # Main workflow script
│   │   ├── jira-import.sh      # Import tickets to Jira
│   │   ├── jira-sync.sh        # Sync tickets from Jira
│   │   └── state-manager.sh    # State management utilities
│   └── README.md
│
├── tickets.yaml                # Ticket definitions with epics
├── prd.json                    # Synced tickets from Jira
├── progress.txt                # Human-readable progress log
├── .ralph-state.json           # Machine-readable state
└── docker-compose.yml          # Infrastructure (PostgreSQL)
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
# Configuration
project_key: LMT
issue_type: Task
epic_issue_type: Epic

global_labels:
  - fullstack
  - cms

# Define epics with summary and description
epics:
  BACKEND-ENTITIES:
    summary: "Backend Entity Layer"
    description: |
      Core JPA entities for the CMS.
      Includes Flyway migrations and Spring Data JPA repositories.

  BACKEND-API:
    summary: "Backend REST API Layer"
    description: |
      RESTful API endpoints for all entities.
      Includes CRUD operations and filtering.

  FRONTEND-SETUP:
    summary: "Frontend Project Setup"
    description: |
      React + TypeScript frontend initialization.
      Includes Vite, TanStack Query, and Tailwind CSS.

tickets:
  # Backend Entity
  - ref: LMT-118
    epic: BACKEND-ENTITIES
    component: product
    labels: [backend, entity]
    summary: "Create Product Entity"
    description: |
      Create Product entity for managing product catalog.

      ## Requirements
      - Entity with UUID primary key
      - Fields: name, slug, description, status
      - Flyway migration V2__create_products.sql

      ## Acceptance Criteria
      - [ ] Product entity created with all fields
      - [ ] Flyway migration runs successfully
      - [ ] ProductRepository extends JpaRepository

  # Backend API (depends on entity)
  - ref: LMT-119
    epic: BACKEND-API
    component: product
    depends_on: [LMT-118]
    labels: [backend, api]
    summary: "Add Product API Endpoints"
    description: |
      Create REST API endpoints for Product entity.

      ## Endpoints
      - GET /api/v1/products - List all products
      - POST /api/v1/products - Create product (admin)

      ## Acceptance Criteria
      - [ ] ProductController with all endpoints
      - [ ] ProductService with business logic

  # Frontend (depends on API)
  - ref: LMT-132
    epic: FRONTEND-SETUP
    component: product
    depends_on: [LMT-119]
    labels: [frontend, pages]
    summary: "Create Products List Page"
    description: |
      Create products listing page.

      ## Features
      - Grid view of products
      - Filter by category

      ## Acceptance Criteria
      - [ ] Fetches products from API
      - [ ] Responsive grid layout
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

## State Management & Resumability

Ralph tracks progress in `.ralph-state.json` for crash recovery and resumability:

```json
{
  "version": "1.0",
  "currentTicket": "LMT-119",
  "currentStep": "implemented",
  "startedAt": "2026-02-04T09:00:00Z",
  "lastUpdated": "2026-02-04T09:05:30Z",
  "completedTickets": [
    {"id": "LMT-118", "pr": "https://github.com/org/repo/pull/1", "completedAt": "..."}
  ],
  "failedTickets": []
}
```

**State Commands:**

```bash
# View current state
.ralphy/scripts/ralph-jira.sh --show-state

# Reset state (start fresh)
.ralphy/scripts/ralph-jira.sh --reset-state

# Clear stuck "in progress" ticket
.ralphy/scripts/ralph-jira.sh --clear-in-progress
```

**Progress Tracking:**

Progress is also logged to `progress.txt`:

```
[2026-02-04 09:03:28] Started working on LMT-118
[2026-02-04 09:03:28]   [branched] completed
[2026-02-04 09:03:30]   [jira_started] completed
[2026-02-04 09:07:25]   [implemented] completed
[2026-02-04 09:07:30]   [tested] completed
[2026-02-04 09:07:35]   [pushed] completed
[2026-02-04 09:07:54]   [pr_created] completed
[2026-02-04 09:07:58]   [jira_completed] completed
[2026-02-04 09:07:58] Completed LMT-118 (PR: https://github.com/org/repo/pull/1)
```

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
| `ralph-jira.sh --show-state` | View current progress state |
| `ralph-jira.sh --reset-state` | Reset state and start fresh |
| `ralph-jira.sh --clear-in-progress` | Clear stuck in-progress ticket |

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
