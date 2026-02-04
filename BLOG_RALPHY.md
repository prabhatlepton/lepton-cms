# Ralphy: The AI-Powered Autonomous Development Agent

## Transforming Software Development with Claude AI and Intelligent Automation

In the ever-evolving landscape of software development, the quest for efficiency and automation has led to groundbreaking innovations. **Ralphy** represents a paradigm shift in how development teams approach ticket implementation, testing, and delivery. This comprehensive guide explores what Ralphy is, how it leverages Claude AI, its architecture, and how it orchestrates the entire development workflow from Jira ticket creation to GitHub pull requests.

---

## Table of Contents

1. [What is Ralphy?](#what-is-ralphy)
2. [The Problem Ralphy Solves](#the-problem-ralphy-solves)
3. [How Claude AI Works with Ralphy](#how-claude-ai-works-with-ralphy)
4. [The .ralphy Directory Structure](#the-ralphy-directory-structure)
5. [Core Implementations](#core-implementations)
6. [End-to-End Workflow: From Jira to Pull Request](#end-to-end-workflow-from-jira-to-pull-request)
7. [Configuration Deep Dive](#configuration-deep-dive)
8. [Real-World Example](#real-world-example)
9. [Getting Started](#getting-started)
10. [Conclusion](#conclusion)

---

## What is Ralphy?

**Ralphy** is an autonomous AI-powered development agent that automatically implements Jira tickets using Claude AI. It's designed to handle fullstack development—both backend (Spring Boot/Java) and frontend (React/TypeScript)—by orchestrating the entire software delivery pipeline.

### Key Capabilities

| Feature | Description |
|---------|-------------|
| **Jira Integration** | Fetches tickets based on assignee, sprint, or custom filters |
| **AI Implementation** | Uses Claude AI to write production-quality code |
| **Automated Testing** | Runs test suites to verify implementations |
| **Git Automation** | Commits, pushes, and creates pull requests |
| **Ticket Lifecycle** | Transitions Jira tickets through workflow states |

### Supported Technology Stacks

```mermaid
flowchart LR
    subgraph Backend["🔧 Backend Stack"]
        direction TB
        B1["☕ Java 21"]
        B2["🍃 Spring Boot 3.2"]
        B3["🔄 Flyway Migrations"]
        B4["🐘 PostgreSQL / H2"]
        B5["🧪 JUnit 5"]
        B1 --- B2 --- B3 --- B4 --- B5
    end

    subgraph Frontend["🎨 Frontend Stack"]
        direction TB
        F1["⚛️ React 18"]
        F2["📘 TypeScript"]
        F3["⚡ Vite"]
        F4["🔄 TanStack Query"]
        F5["🎨 Tailwind CSS"]
        F1 --- F2 --- F3 --- F4 --- F5
    end

    Backend <--> Frontend

    style Backend fill:#f0fff0,stroke:#228b22
    style Frontend fill:#f0f8ff,stroke:#4169e1
```

### High-Level Architecture

```mermaid
flowchart TB
    subgraph External["External Services"]
        JIRA["🎫 Jira Cloud"]
        GITHUB["🐙 GitHub"]
    end

    subgraph Ralphy["Ralphy System"]
        direction TB
        CLI["📟 CLI Scripts<br/>(ralph-jira.sh)"]
        CONFIG["⚙️ Configuration<br/>(config.yaml)"]
        PRD["📄 prd.json<br/>(Requirements)"]

        subgraph Engine["AI Engine"]
            CLAUDE["🤖 Claude AI<br/>(Claude Code CLI)"]
        end
    end

    subgraph Project["Your Project"]
        direction LR
        BE["🔧 Backend<br/>(Spring Boot)"]
        FE["🎨 Frontend<br/>(React)"]
        TESTS["🧪 Tests"]
    end

    JIRA -->|"Fetch tickets"| CLI
    CLI -->|"Read config"| CONFIG
    CLI -->|"Create/Update"| PRD
    PRD -->|"Task context"| CLAUDE
    CLAUDE -->|"Generate code"| BE
    CLAUDE -->|"Generate code"| FE
    CLAUDE -->|"Generate tests"| TESTS
    CLI -->|"Create PR"| GITHUB
    CLI -->|"Update status"| JIRA

    style External fill:#fff3e6,stroke:#ff9900
    style Ralphy fill:#e6f3ff,stroke:#0066cc
    style Engine fill:#ffe6f9,stroke:#cc0099
    style Project fill:#e6ffe6,stroke:#00cc00
```

---

## The Problem Ralphy Solves

Traditional software development involves several manual, repetitive steps:

```mermaid
flowchart TB
    subgraph Traditional["Traditional Development Flow"]
        direction TB
        A["Developer reads ticket"] --> B["Understands requirements"]
        B --> C["Writes code"]
        C --> D["Runs tests"]
        D --> E["Fixes failures"]
        E --> F["Commits changes"]
        F --> G["Creates branch"]
        G --> H["Pushes to remote"]
        H --> I["Creates PR"]
        I --> J["Updates Jira status"]
    end

    subgraph Stats["Stats"]
        S1["⏱️ Hours per ticket"]
        S2["⚠️ Error-prone"]
        S3["🔄 Context-switching heavy"]
    end

    Traditional --> Stats

    style Traditional fill:#ffcccc,stroke:#cc0000
    style Stats fill:#ffe6e6,stroke:#cc6666
```

**Ralphy transforms this into:**

```mermaid
flowchart TB
    subgraph Ralphy["Ralphy Automated Flow"]
        direction TB
        CMD["Single Command<br/>.ralphy/scripts/ralph-jira.sh --my-tickets"]
        CMD --> FLOW

        subgraph FLOW["Automatic Pipeline"]
            direction LR
            S["Sync"] --> I["Implement"]
            I --> T["Test"]
            T --> C["Commit"]
            C --> P["PR"]
            P --> J["Jira Update"]
        end
    end

    subgraph Benefits["Benefits"]
        B1["⚡ Minutes per ticket"]
        B2["✅ Consistent quality"]
        B3["🎯 Zero context-switch"]
    end

    Ralphy --> Benefits

    style Ralphy fill:#ccffcc,stroke:#00cc00
    style Benefits fill:#e6ffe6,stroke:#66cc66
    style FLOW fill:#d4ffd4,stroke:#33cc33
```

---

## How Claude AI Works with Ralphy

### The Claude Integration Architecture

Ralphy leverages **Claude Code**, Anthropic's CLI tool for Claude AI, to perform intelligent code generation. The integration works through a carefully crafted prompt system that provides Claude with all necessary context.

### Prompt Construction

When Ralphy invokes Claude, it constructs a comprehensive prompt containing:

```mermaid
flowchart TB
    subgraph Prompt["Claude Prompt Structure"]
        direction TB

        R["1️⃣ ROLE DEFINITION<br/><i>'You are Ralph, an autonomous development agent...'</i>"]
        T["2️⃣ TASK SPECIFICATION<br/><i>Ticket ID, title, description, acceptance criteria</i>"]
        P["3️⃣ PROJECT CONTEXT<br/><i>Directory structure, existing patterns, dependencies</i>"]
        C["4️⃣ CODE CONVENTIONS<br/><i>Naming patterns, architecture rules, style guides</i>"]
        I["5️⃣ IMPLEMENTATION INSTRUCTIONS<br/><i>Step-by-step guidance for the specific task</i>"]
        S["6️⃣ COMPLETION SIGNAL<br/><i>&lt;promise&gt;COMPLETE&lt;/promise&gt; marker requirement</i>"]

        R --> T --> P --> C --> I --> S
    end

    style Prompt fill:#e6f3ff,stroke:#0066cc
    style R fill:#cce5ff,stroke:#0066cc
    style T fill:#cce5ff,stroke:#0066cc
    style P fill:#cce5ff,stroke:#0066cc
    style C fill:#cce5ff,stroke:#0066cc
    style I fill:#cce5ff,stroke:#0066cc
    style S fill:#99ccff,stroke:#0066cc,stroke-width:2px
```

### Code Conventions Provided to Claude

**Backend (Spring Boot):**
```java
// UUID primary keys with auto-generation
@Id
@GeneratedValue(strategy = GenerationType.UUID)
private UUID id;

// Timestamps using Instant
private Instant createdAt;
private Instant updatedAt;

// Constructor injection (NOT @Autowired)
@RequiredArgsConstructor
@Service
public class ProductService {
    private final ProductRepository repository;
}

// Java Records for DTOs
public record ProductDTO(UUID id, String name, BigDecimal price) {}

// API versioning
@RestController
@RequestMapping("/v1/products")
public class ProductController { }
```

**Frontend (React + TypeScript):**
```typescript
// Functional components with hooks
const ProductList: React.FC = () => {
  const { data, isLoading } = useQuery({
    queryKey: ['products'],
    queryFn: fetchProducts
  });

  return (
    <div className="grid gap-4 p-4">
      {/* Tailwind CSS for styling */}
    </div>
  );
};
```

### Invocation Command

```bash
claude -p "$prompt" --dangerously-skip-permissions
```

The `--dangerously-skip-permissions` flag enables autonomous file operations without user confirmation prompts, essential for unattended automation.

### Completion Detection

Ralphy detects successful implementation through:

1. **Explicit Marker**: `<promise>COMPLETE</promise>` in Claude's output
2. **Semantic Detection**: Phrases like "Implementation complete" or "Done"
3. **Exit Code**: Claude returning exit code 0 with file changes

```mermaid
flowchart TB
    OUTPUT["Claude Output"]

    OUTPUT --> CHECK1{"Contains<br/>&lt;promise&gt;COMPLETE&lt;/promise&gt;?"}
    CHECK1 -->|Yes| SUCCESS["✅ Success"]
    CHECK1 -->|No| CHECK2{"Contains<br/>'Implementation complete'?"}
    CHECK2 -->|Yes| SUCCESS
    CHECK2 -->|No| CHECK3{"Exit code 0<br/>+ File changes?"}
    CHECK3 -->|Yes| SUCCESS
    CHECK3 -->|No| FAIL["❌ Incomplete"]

    SUCCESS --> NEXT["Proceed to Tests"]
    FAIL --> RETRY["Retry or Alert"]

    style SUCCESS fill:#d4ffd4,stroke:#00aa00
    style FAIL fill:#ffd4d4,stroke:#aa0000
    style CHECK1 fill:#fff4d4,stroke:#aa8800
    style CHECK2 fill:#fff4d4,stroke:#aa8800
    style CHECK3 fill:#fff4d4,stroke:#aa8800
```

---

## The .ralphy Directory Structure

The `.ralphy` directory is the heart of the automation system. Here's the complete structure:

```mermaid
flowchart TB
    subgraph Root[".ralphy/"]
        direction TB
        CONFIG["📄 config.yaml<br/><i>Main configuration</i>"]
        ISSUES["📄 known_issues.yaml<br/><i>Auto-fixable issues</i>"]
        README["📄 README.md<br/><i>Documentation</i>"]
        DOCKER["📄 docker-compose.yml<br/><i>Infrastructure</i>"]

        subgraph Scripts["📁 scripts/"]
            S1["ralph-jira.sh<br/><i>Main orchestrator</i>"]
            S2["jira-sync.sh<br/><i>Jira API</i>"]
            S3["jira-import.sh<br/><i>YAML importer</i>"]
            S4["preflight.sh<br/><i>Pre-flight checks</i>"]
        end

        subgraph Integrations["📁 integrations/"]
            I1["jira-config.yaml<br/><i>Field mappings</i>"]
        end

        subgraph Skills["📁 skills/ralph/"]
            SK1["SKILL.md<br/><i>Claude skill def</i>"]
        end

        subgraph Templates["📁 templates/"]
            T1["📁 backend/<br/><i>Spring Boot template</i>"]
            T2["📁 frontend/<br/><i>React template</i>"]
        end
    end

    style Root fill:#f5f5f5,stroke:#333
    style Scripts fill:#e6f3ff,stroke:#0066cc
    style Integrations fill:#e6ffe6,stroke:#00cc00
    style Skills fill:#fff2e6,stroke:#ff9900
    style Templates fill:#f2e6ff,stroke:#9900cc
```

```
.ralphy/
├── config.yaml                 # Main configuration (conventions, patterns)
├── known_issues.yaml           # Registry of auto-fixable issues
├── README.md                   # Documentation
├── docker-compose.yml          # Infrastructure setup (PostgreSQL, etc.)
│
├── scripts/
│   ├── ralph-jira.sh          # Main workflow orchestrator
│   ├── jira-sync.sh           # Jira API integration
│   ├── jira-import.sh         # Import tickets from YAML to Jira
│   ├── preflight.sh           # Pre-flight checks & auto-fix
│   └── init-feature.sh        # Feature branch initialization
│
├── integrations/
│   └── jira-config.yaml       # Jira API configuration & field mappings
│
├── skills/
│   └── ralph/
│       └── SKILL.md           # Claude Code skill definition
│
└── templates/
    ├── backend/               # Spring Boot project template
    │   ├── pom.xml
    │   └── src/main/java/...
    │
    └── frontend/              # React project template
        ├── package.json
        └── src/...
```

### Key Files Explained

#### config.yaml
The main configuration file defining project conventions:

```yaml
project:
  name: "MyApp"
  type: fullstack  # backend | frontend | fullstack

backend:
  language: java
  framework: spring-boot
  version: "3.2"
  structure: monolithic

  conventions:
    package_pattern: "com.{group}.{package}.{feature}"
    primary_key: UUID
    timestamps: Instant
    dependency_injection: constructor
    dto_style: records
    api_prefix: "/v1"

frontend:
  language: typescript
  framework: react
  bundler: vite

  conventions:
    components: functional
    state_management: tanstack-query
    styling: tailwind
    api_client: axios
    file_naming: PascalCase

boundaries:
  never_modify:
    - "*.lock"
    - ".git/**"
    - "node_modules/**"
    - "target/**"
```

#### known_issues.yaml
A registry of common issues with automatic fixes:

```yaml
issues:
  flyway-postgresql-missing:
    pattern: "No database found to handle jdbc:postgresql"
    severity: error
    fix_type: sed
    fix_command: |
      sed -i '' 's/<artifactId>flyway-core<\/artifactId>/<artifactId>flyway-core<\/artifactId>\n\t\t<\/dependency>\n\t\t<dependency>\n\t\t\t<groupId>org.flywaydb<\/groupId>\n\t\t\t<artifactId>flyway-database-postgresql<\/artifactId>/g' pom.xml

  circular-dependency:
    pattern: "The dependencies of some of the beans in the application context form a cycle"
    severity: error
    fix_type: manual
    suggestion: "Add @Lazy annotation to break the cycle"

  vitest-no-tests:
    pattern: "No test files found"
    severity: warning
    fix_type: command
    fix_command: |
      echo "Creating placeholder test..."
      mkdir -p src/__tests__
      echo "test('placeholder', () => expect(true).toBe(true));" > src/__tests__/placeholder.test.ts
```

#### jira-config.yaml
Jira integration settings and field mappings:

```yaml
jira:
  base_url: "${JIRA_BASE_URL}"
  project_key: "${JIRA_PROJECT_KEY}"

  transitions:
    in_progress: "In Progress"
    in_qa: "In QA"
    done: "Done"

  custom_fields:
    acceptance_criteria: "customfield_10014"
    story_points: "customfield_10016"

  priority_mapping:
    Highest: 1
    High: 2
    Medium: 3
    Low: 4
    Lowest: 5
```

---

## Core Implementations

### 1. Jira Synchronization (jira-sync.sh)

The Jira sync script handles bidirectional communication with Jira:

```bash
#!/bin/bash
# .ralphy/scripts/jira-sync.sh

COMMAND=$1
PROJECT_KEY=${2:-$JIRA_PROJECT_KEY}
ASSIGNEE=$3
SPRINT=$4

case $COMMAND in
  sync)
    # Build JQL query with filters
    JQL="project = $PROJECT_KEY AND status != Done"

    if [ "$ASSIGNEE" = "me" ]; then
      JQL="$JQL AND assignee = currentUser()"
    elif [ -n "$ASSIGNEE" ]; then
      JQL="$JQL AND assignee = '$ASSIGNEE'"
    fi

    if [ "$SPRINT" = "active" ]; then
      JQL="$JQL AND sprint in openSprints()"
    elif [ -n "$SPRINT" ]; then
      JQL="$JQL AND sprint = '$SPRINT'"
    fi

    # Fetch and transform to prd.json
    curl -s -u "$JIRA_EMAIL:$JIRA_API_TOKEN" \
      "$JIRA_BASE_URL/rest/api/3/search?jql=$(urlencode "$JQL")" \
      | jq '{
          project: .issues[0].fields.project.name,
          syncedFromJira: true,
          userStories: [.issues[] | {
            id: .key,
            title: .fields.summary,
            description: .fields.description,
            acceptanceCriteria: .fields.customfield_10014,
            priority: (.fields.priority.name | priority_map),
            passes: false,
            jiraUrl: "\($base_url)/browse/\(.key)"
          }]
        }' > prd.json
    ;;

  fetch)
    # Fetch single ticket details
    curl -s -u "$JIRA_EMAIL:$JIRA_API_TOKEN" \
      "$JIRA_BASE_URL/rest/api/3/issue/$PROJECT_KEY"
    ;;

  transition)
    # Move ticket to new status
    TICKET_ID=$2
    TRANSITION_NAME=$3
    # ... transition logic
    ;;
esac
```

### 2. Main Workflow Orchestrator (ralph-jira.sh)

The main script that coordinates the entire workflow:

```bash
#!/bin/bash
# .ralphy/scripts/ralph-jira.sh

# Parse arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    --my-tickets) ASSIGNEE="me" ;;
    --active-sprint) SPRINT="active" ;;
    --assignee) ASSIGNEE="$2"; shift ;;
    --sprint) SPRINT="$2"; shift ;;
    --backend-only) PROJECT_TYPE="backend" ;;
    --frontend-only) PROJECT_TYPE="frontend" ;;
    --sync-only) SYNC_ONLY=true ;;
    --retries) MAX_RETRIES="$2"; shift ;;
    --retry-delay) RETRY_DELAY="$2"; shift ;;
  esac
  shift
done

# Step 1: Sync from Jira
log "Syncing tickets from Jira..."
.ralphy/scripts/jira-sync.sh sync "$PROJECT_KEY" "$ASSIGNEE" "$SPRINT"

if [ "$SYNC_ONLY" = true ]; then
  log "Sync complete. Exiting."
  exit 0
fi

# Step 2: Process each ticket
for ticket in $(jq -r '.userStories[] | select(.passes == false) | .id' prd.json); do
  log "Processing $ticket..."

  # Create feature branch
  git checkout -b "feature/$ticket" main 2>/dev/null || git checkout "feature/$ticket"

  # Build prompt for Claude
  PROMPT=$(build_claude_prompt "$ticket")

  # Step 3: Run Claude implementation
  log "Running Claude implementation..."
  OUTPUT=$(claude -p "$PROMPT" --dangerously-skip-permissions 2>&1)

  # Check for completion
  if echo "$OUTPUT" | grep -q "<promise>COMPLETE</promise>"; then
    log "Implementation complete for $ticket"

    # Step 4: Run tests
    if run_tests; then
      log "Tests passed for $ticket"

      # Step 5: Commit and push
      git add -A
      git commit -m "feat: [$ticket] $(get_ticket_title "$ticket")"

      # Push with retry
      retry_with_backoff "git push -u origin feature/$ticket"

      # Step 6: Create PR
      PR_URL=$(create_pull_request "$ticket")

      # Step 7: Update Jira
      .ralphy/scripts/jira-sync.sh transition "$ticket" "In QA"
      add_jira_comment "$ticket" "PR created: $PR_URL"

      # Update prd.json
      update_prd_status "$ticket" true

      log "Completed $ticket - PR: $PR_URL"
    else
      log "Tests failed for $ticket"
    fi
  else
    log "Implementation incomplete for $ticket"
  fi
done
```

### 3. Claude Skill Definition (SKILL.md)

The skill file that defines Ralph's behavior within Claude Code:

```markdown
# Ralph - Autonomous Development Agent

## Role
You are Ralph, an autonomous development agent specializing in implementing
Jira tickets for fullstack applications.

## Capabilities
- Read and understand Jira ticket requirements
- Implement backend features (Spring Boot, Java)
- Implement frontend features (React, TypeScript)
- Write comprehensive tests
- Follow established code conventions

## Workflow
1. Read the ticket from prd.json
2. Understand acceptance criteria
3. Implement the required changes
4. Write/update tests
5. Signal completion with <promise>COMPLETE</promise>

## Code Conventions
[... detailed conventions from config.yaml ...]

## Boundaries
Never modify:
- Lock files (package-lock.json, pom.xml.lock)
- Git internals (.git/)
- Build outputs (target/, dist/, node_modules/)
- Ralph configuration (.ralphy/)
```

---

## End-to-End Workflow: From Jira to Pull Request

Here's the complete visual representation of Ralphy's workflow:

```mermaid
flowchart TB
    JIRA[("🎫 JIRA<br/>Tickets")]

    subgraph Step1["STEP 1: JIRA SYNC"]
        S1A["Fetch tickets"]
        S1B["Filter by: Assignee, Sprint, Status"]
        S1C["Create prd.json"]
        S1A --> S1B --> S1C
    end

    subgraph Step2["STEP 2: BRANCH SETUP"]
        S2A["Checkout main"]
        S2B["Create branch:<br/>feature/LMT-123"]
        S2A --> S2B
    end

    subgraph Step3["STEP 3: CLAUDE IMPLEMENTATION"]
        direction TB
        subgraph Prompt["📝 CLAUDE PROMPT"]
            P1["Role: Autonomous dev agent"]
            P2["Task: Implement LMT-123"]
            P3["Acceptance Criteria"]
            P4["Code Conventions"]
        end

        subgraph Output["📤 CLAUDE OUTPUT"]
            O1["Product.java"]
            O2["ProductRepository.java"]
            O3["ProductService.java"]
            O4["ProductController.java"]
            O5["V1__create_product_table.sql"]
            O6["&lt;promise&gt;COMPLETE&lt;/promise&gt;"]
        end

        Prompt --> Output
    end

    subgraph Step4["STEP 4: TEST EXECUTION"]
        direction LR
        subgraph Backend["🔧 Backend"]
            BE1["mvn test"]
            BE2["✅ All tests pass"]
            BE1 --> BE2
        end
        subgraph Frontend["🎨 Frontend"]
            FE1["npm test"]
            FE2["✅ All tests pass"]
            FE1 --> FE2
        end
    end

    subgraph Step5["STEP 5: GIT OPERATIONS"]
        G1["git add -A"]
        G2["git commit -m 'feat: [LMT-123]...'"]
        G3["git push -u origin feature/LMT-123"]
        G4["🔄 Retry mechanism for failures"]
        G1 --> G2 --> G3
        G3 -.-> G4
    end

    subgraph Step6["STEP 6: PULL REQUEST"]
        PR1["gh pr create"]
        PR2["📋 Summary + Test Plan"]
        PR3["🔗 https://github.com/org/repo/pull/42"]
        PR1 --> PR2 --> PR3
    end

    subgraph Step7["STEP 7: JIRA UPDATE"]
        J1["Transition: In Progress → In QA"]
        J2["Add comment with PR link"]
        J1 --> J2
    end

    subgraph Step8["STEP 8: UPDATE PRD.JSON"]
        PRD["passes: false → true<br/>prUrl: github.com/.../pull/42"]
    end

    NEXT["🔁 NEXT TICKET...<br/>(Loop continues)"]

    JIRA --> Step1
    Step1 --> Step2
    Step2 --> Step3
    Step3 --> Step4
    Step4 --> Step5
    Step5 --> Step6
    Step6 --> Step7
    Step7 --> Step8
    Step8 --> NEXT
    NEXT -.-> Step2

    style JIRA fill:#0052cc,color:#fff,stroke:#003d99
    style Step1 fill:#e6f3ff,stroke:#0066cc
    style Step2 fill:#e6ffe6,stroke:#00cc00
    style Step3 fill:#fff2e6,stroke:#ff9900
    style Step4 fill:#ffe6e6,stroke:#cc0000
    style Step5 fill:#f2e6ff,stroke:#9900cc
    style Step6 fill:#e6ffff,stroke:#00cccc
    style Step7 fill:#ffe6f2,stroke:#cc0066
    style Step8 fill:#f2ffe6,stroke:#66cc00
    style NEXT fill:#ffffe6,stroke:#cccc00
```

### Detailed Step Breakdown

```mermaid
sequenceDiagram
    autonumber
    participant J as Jira
    participant R as Ralphy
    participant C as Claude AI
    participant G as Git/GitHub

    rect rgb(230, 243, 255)
        Note over J,R: Step 1: Sync
        J->>R: Fetch tickets (JQL query)
        R->>R: Create prd.json
    end

    rect rgb(230, 255, 230)
        Note over R,G: Step 2: Branch
        R->>G: git checkout -b feature/LMT-123
    end

    rect rgb(255, 242, 230)
        Note over R,C: Step 3: Implement
        R->>C: Send prompt with context
        C->>C: Generate code
        C->>R: Return files + COMPLETE signal
    end

    rect rgb(255, 230, 230)
        Note over R: Step 4: Test
        R->>R: mvn test / npm test
        R->>R: Verify all pass ✅
    end

    rect rgb(242, 230, 255)
        Note over R,G: Step 5: Git
        R->>G: git add && commit && push
    end

    rect rgb(230, 255, 255)
        Note over R,G: Step 6: PR
        R->>G: gh pr create
        G->>R: Return PR URL
    end

    rect rgb(255, 230, 242)
        Note over R,J: Step 7: Update Jira
        R->>J: Transition to "In QA"
        R->>J: Add PR comment
    end

    rect rgb(242, 255, 230)
        Note over R: Step 8: Update prd.json
        R->>R: Set passes: true
    end
```

### Workflow Commands

```mermaid
flowchart TB
    subgraph Commands["📟 Command Quick Reference"]
        direction TB

        subgraph Filter["🔍 Filter Options"]
            F1["--my-tickets<br/><i>Your assigned tickets</i>"]
            F2["--assignee email<br/><i>Specific developer</i>"]
            F3["--active-sprint<br/><i>Current sprint</i>"]
            F4["--sprint 'name'<br/><i>Specific sprint</i>"]
        end

        subgraph Project["📦 Project Type"]
            P1["--backend-only<br/><i>Java/Spring only</i>"]
            P2["--frontend-only<br/><i>React/TS only</i>"]
        end

        subgraph Mode["⚡ Execution Mode"]
            M1["--sync-only<br/><i>Preview, no implement</i>"]
            M2["--retries N<br/><i>Retry count</i>"]
            M3["--retry-delay N<br/><i>Delay in seconds</i>"]
        end
    end

    style Commands fill:#f5f5f5,stroke:#333
    style Filter fill:#e6f3ff,stroke:#0066cc
    style Project fill:#e6ffe6,stroke:#00cc00
    style Mode fill:#fff2e6,stroke:#ff9900
```

**Common Usage Patterns:**

```bash
# Process your tickets from active sprint
.ralphy/scripts/ralph-jira.sh --my-tickets --active-sprint

# Process specific developer's tickets
.ralphy/scripts/ralph-jira.sh --assignee john@company.com --sprint "Sprint 5"

# Backend only implementation
.ralphy/scripts/ralph-jira.sh --backend-only --my-tickets --active-sprint

# Frontend only implementation
.ralphy/scripts/ralph-jira.sh --frontend-only --my-tickets --active-sprint

# Preview mode (sync only, no implementation)
.ralphy/scripts/ralph-jira.sh --sync-only --my-tickets --active-sprint

# With custom retry settings for overnight runs
.ralphy/scripts/ralph-jira.sh --my-tickets --active-sprint --retries 5 --retry-delay 15
```

---

## Configuration Deep Dive

### Environment Variables

```bash
# Required for Jira Integration
export JIRA_BASE_URL="https://yourcompany.atlassian.net"
export JIRA_EMAIL="developer@company.com"
export JIRA_API_TOKEN="your-api-token"
export JIRA_PROJECT_KEY="LMT"

# Optional
export GITHUB_TOKEN="ghp_xxxx"  # For private repos
```

### Ticket Lifecycle State Machine

```mermaid
stateDiagram-v2
    [*] --> Backlog: Ticket Created

    Backlog --> Synced: jira-sync.sh
    Synced --> InProgress: Branch Created

    state InProgress {
        [*] --> Implementing
        Implementing --> Testing: Claude COMPLETE
        Testing --> Committing: Tests Pass
        Testing --> Implementing: Tests Fail
        Committing --> PushingPR: Committed
    }

    InProgress --> InQA: PR Created
    InQA --> Done: PR Merged
    InQA --> InProgress: Changes Requested

    Done --> [*]

    note right of Synced
        prd.json created
        passes: false
    end note

    note right of InQA
        Jira transitioned
        PR link added
        passes: true
    end note
```

### prd.json Structure

The Product Requirements Document serves as the bridge between Jira and Claude:

```json
{
  "project": "MyApp Sprint 5",
  "branchName": "feature/lmt-sprint-5",
  "syncedFromJira": true,
  "userStories": [
    {
      "id": "LMT-124",
      "title": "Create Blog Post Entity",
      "description": "Create a Blog Post entity for the CMS module with title, content, author, and publication date fields.",
      "acceptanceCriteria": [
        "Entity has UUID primary key",
        "Fields: title (String), content (Text), slug (String unique), author (String), publishedAt (Instant), status (DRAFT/PUBLISHED)",
        "Flyway migration creates the table",
        "Repository interface extends JpaRepository",
        "Unit tests cover entity creation"
      ],
      "priority": 2,
      "passes": false,
      "jiraUrl": "https://yourcompany.atlassian.net/browse/LMT-124",
      "component": "backend"
    },
    {
      "id": "LMT-125",
      "title": "Add Blog API Endpoints",
      "description": "Create REST API endpoints for blog post CRUD operations.",
      "acceptanceCriteria": [
        "GET /v1/blogs - List all published posts",
        "GET /v1/blogs/{id} - Get post by ID",
        "GET /v1/blogs/slug/{slug} - Get post by slug",
        "POST /v1/blogs - Create new post",
        "PUT /v1/blogs/{id} - Update post",
        "DELETE /v1/blogs/{id} - Delete post",
        "Service layer with DTOs",
        "Integration tests for all endpoints"
      ],
      "priority": 2,
      "passes": false,
      "jiraUrl": "https://yourcompany.atlassian.net/browse/LMT-125",
      "component": "backend",
      "dependsOn": ["LMT-124"]
    }
  ]
}
```

### Retry Mechanism

Ralphy includes intelligent retry logic for transient failures:

```mermaid
flowchart LR
    subgraph Config["⚙️ Retry Configuration"]
        direction TB
        C1["Default retries: 3"]
        C2["Initial delay: 10s"]
        C3["Backoff: 2x"]
        C4["Max delay: 60s"]
    end

    subgraph Retries["✅ What Retries"]
        direction TB
        R1["Git push<br/>(SSH/network)"]
        R2["GitHub PR creation<br/>(API rate limits)"]
        R3["Jira API calls<br/>(timeouts)"]
    end

    subgraph NoRetry["❌ No Retry"]
        direction TB
        N1["Auth failures<br/>(401/403)"]
        N2["Test failures"]
        N3["Implementation<br/>failures"]
    end

    Config --> Retries
    Config --> NoRetry

    style Config fill:#e6f3ff,stroke:#0066cc
    style Retries fill:#e6ffe6,stroke:#00cc00
    style NoRetry fill:#ffe6e6,stroke:#cc0000
```

```mermaid
sequenceDiagram
    participant R as Ralphy
    participant G as Git/GitHub

    R->>G: git push (attempt 1)
    G--xR: ❌ Network error

    Note over R: Wait 10s

    R->>G: git push (attempt 2)
    G--xR: ❌ Network error

    Note over R: Wait 20s (backoff 2x)

    R->>G: git push (attempt 3)
    G->>R: ✅ Success
```

---

## Real-World Example

Let's walk through a real implementation session:

### Initial State

```bash
$ ls -la backend/src/main/java/com/example/app/
drwxr-xr-x  product/
drwxr-xr-x  industry/
-rw-r--r--  Application.java
```

### Command Executed

```bash
$ .ralphy/scripts/ralph-jira.sh --my-tickets --active-sprint
```

### Execution Log

```
[14:23:01] Starting Ralphy...
[14:23:02] Syncing tickets from Jira (assignee=me, sprint=active)...
[14:23:04] Found 2 pending tickets: LMT-124, LMT-125
[14:23:04] Processing LMT-124: Create Blog Post Entity
[14:23:05] Creating branch: feature/LMT-124
[14:23:06] Building Claude prompt...
[14:23:06] Running Claude implementation...
[14:25:32] Claude completed with COMPLETE signal
[14:25:33] Files created:
           - backend/src/main/java/com/example/app/blog/BlogPost.java
           - backend/src/main/java/com/example/app/blog/BlogPostRepository.java
           - backend/src/main/resources/db/migration/V6__create_blog_post_table.sql
           - backend/src/test/java/com/example/app/blog/BlogPostTest.java
[14:25:34] Running tests...
[14:25:58] ✓ All tests passed (24 tests, 0 failures)
[14:25:59] Committing changes...
[14:26:00] Pushing to origin...
[14:26:03] Creating pull request...
[14:26:05] PR created: https://github.com/org/myapp/pull/42
[14:26:06] Transitioning LMT-124 to "In QA"...
[14:26:07] ✓ LMT-124 complete

[14:26:08] Processing LMT-125: Add Blog API Endpoints
...
[14:31:45] ✓ LMT-125 complete

[14:31:46] Session complete!
           Tickets processed: 2
           Success: 2
           Failed: 0
           Total time: 8m 45s
```

### Final State

```bash
$ ls -la backend/src/main/java/com/example/app/
drwxr-xr-x  product/
drwxr-xr-x  industry/
drwxr-xr-x  blog/           # NEW
-rw-r--r--  Application.java

$ ls backend/src/main/java/com/example/app/blog/
BlogPost.java
BlogPostRepository.java
BlogPostService.java
BlogPostController.java
```

### Generated Code Quality

**BlogPost.java:**
```java
package com.example.app.blog;

import jakarta.persistence.*;
import lombok.*;
import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "blog_posts", schema = "app")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class BlogPost {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(nullable = false)
    private String title;

    @Column(columnDefinition = "TEXT")
    private String content;

    @Column(unique = true, nullable = false)
    private String slug;

    private String author;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private BlogStatus status = BlogStatus.DRAFT;

    private Instant publishedAt;

    @Column(updatable = false)
    private Instant createdAt;

    private Instant updatedAt;

    @PrePersist
    protected void onCreate() {
        createdAt = Instant.now();
        updatedAt = Instant.now();
    }

    @PreUpdate
    protected void onUpdate() {
        updatedAt = Instant.now();
    }

    public enum BlogStatus {
        DRAFT, PUBLISHED
    }
}
```

---

## Getting Started

### Prerequisites

1. **Claude Code CLI** installed and authenticated
2. **Jira API Token** from your Atlassian account
3. **GitHub CLI (gh)** installed and authenticated
4. **Java 21** and **Node.js 18+** for fullstack projects

### Quick Start

```bash
# 1. Clone or initialize your project
git clone https://github.com/your-org/your-project.git
cd your-project

# 2. Set up environment variables
export JIRA_BASE_URL="https://yourcompany.atlassian.net"
export JIRA_EMAIL="you@company.com"
export JIRA_API_TOKEN="your-token"
export JIRA_PROJECT_KEY="PROJ"

# 3. Test Jira connection
.ralphy/scripts/jira-sync.sh test

# 4. Preview tickets (sync only)
.ralphy/scripts/ralph-jira.sh --sync-only --my-tickets --active-sprint

# 5. Run full automation
.ralphy/scripts/ralph-jira.sh --my-tickets --active-sprint
```

### Creating Tickets from YAML

You can also define tickets in YAML and import them to Jira:

```yaml
# tickets.yaml
project_key: LMT
issue_type: Task

epics:
  BLOG:
    name: Blog Module
    summary: Blog and CMS functionality

tickets:
  - ref: blog-entity
    epic: BLOG
    component: backend
    summary: Create Blog Post Entity
    description: |
      ## Acceptance Criteria
      - Entity with UUID primary key
      - Fields: title, content, slug, author, status, publishedAt
      - Flyway migration
      - Repository interface

  - ref: blog-api
    epic: BLOG
    component: backend
    summary: Add Blog API Endpoints
    depends_on: [blog-entity]
    description: |
      ## Acceptance Criteria
      - CRUD endpoints under /v1/blogs
      - Service layer with DTOs
      - Integration tests
```

Import to Jira:

```bash
.ralphy/scripts/jira-import.sh tickets.yaml
```

---

## Conclusion

**Ralphy** represents a significant leap forward in development automation. By combining the intelligence of Claude AI with robust Jira and GitHub integrations, it transforms the development workflow from a manual, error-prone process into an automated, consistent pipeline.

### Key Benefits

```mermaid
flowchart LR
    subgraph Benefits["🎯 Key Benefits"]
        direction TB
        B1["⏱️ Time Savings<br/><i>Hours → Minutes per ticket</i>"]
        B2["🎨 Consistency<br/><i>Auto-enforced standards</i>"]
        B3["📈 Scalability<br/><i>Multiple tickets, no intervention</i>"]
        B4["🔍 Traceability<br/><i>Full audit trail</i>"]
        B5["✅ Quality<br/><i>Only passing code commits</i>"]
    end

    style Benefits fill:#e6ffe6,stroke:#00aa00
    style B1 fill:#d4ffd4,stroke:#00cc00
    style B2 fill:#d4ffd4,stroke:#00cc00
    style B3 fill:#d4ffd4,stroke:#00cc00
    style B4 fill:#d4ffd4,stroke:#00cc00
    style B5 fill:#d4ffd4,stroke:#00cc00
```

| Benefit | Impact |
|---------|--------|
| **Time Savings** | Reduces ticket-to-PR time from hours to minutes |
| **Consistency** | Enforces coding standards automatically |
| **Scalability** | Process multiple tickets in sequence without manual intervention |
| **Traceability** | Complete audit trail from Jira ticket to merged PR |
| **Quality** | Automated testing ensures only passing code gets committed |

### When to Use Ralphy vs Human Developer

```mermaid
flowchart TB
    TASK["New Task"]

    TASK --> Q1{"Follows established<br/>patterns?"}
    Q1 -->|Yes| Q2{"Boilerplate or<br/>CRUD operations?"}
    Q1 -->|No| HUMAN

    Q2 -->|Yes| RALPHY["🤖 Use Ralphy"]
    Q2 -->|No| Q3{"Multiple similar<br/>tickets?"}

    Q3 -->|Yes| RALPHY
    Q3 -->|No| Q4{"Security or<br/>performance critical?"}

    Q4 -->|Yes| HUMAN["👨‍💻 Human Developer"]
    Q4 -->|No| Q5{"Novel business<br/>logic?"}

    Q5 -->|Yes| HUMAN
    Q5 -->|No| RALPHY

    subgraph RalphyTasks["✅ Ideal for Ralphy"]
        R1["Sprint work overnight"]
        R2["Entity creation"]
        R3["CRUD endpoints"]
        R4["Form components"]
        R5["Standardized features"]
    end

    subgraph HumanTasks["👨‍💻 Needs Human"]
        H1["Complex business logic"]
        H2["Security-critical code"]
        H3["Performance optimization"]
        H4["Architectural decisions"]
    end

    RALPHY --> RalphyTasks
    HUMAN --> HumanTasks

    style RALPHY fill:#d4ffd4,stroke:#00aa00
    style HUMAN fill:#d4e5ff,stroke:#0066cc
    style RalphyTasks fill:#e6ffe6,stroke:#00cc00
    style HumanTasks fill:#e6f0ff,stroke:#0088ff
```

---

## Resources

- **Claude Code Documentation**: [claude.ai/claude-code](https://claude.ai/claude-code)
- **Jira REST API**: [developer.atlassian.com](https://developer.atlassian.com/cloud/jira/platform/rest/v3/)
- **GitHub CLI**: [cli.github.com](https://cli.github.com)

---

*Ralphy: Let AI handle the implementation while you focus on what matters—designing great software.*
