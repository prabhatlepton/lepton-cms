# Ralph - Autonomous Development Agent

Ralph implements Jira tickets autonomously for fullstack applications.

## Project Types

- **Backend**: Spring Boot (Java) - Monolithic
- **Frontend**: React + TypeScript
- **Fullstack**: Both backend and frontend

## Workflow

1. **Sync** - Fetch tickets from Jira (with filters)
2. **Implement** - Claude implements each ticket
3. **Test** - Run tests (`mvn test` / `npm test`)
4. **Complete** - Commit, push, create PR, transition Jira to QA

## Backend Structure (Monolithic)

```
backend/
├── pom.xml
└── src/main/java/com/<group>/<package>/
    ├── Application.java
    ├── <feature>/
    │   ├── <Entity>.java           # JPA Entity
    │   ├── <Entity>Repository.java # Spring Data JPA
    │   ├── <Entity>Service.java    # Business logic + DTOs
    │   └── <Entity>Controller.java # REST API
    └── ...
```

### Conventions
- UUID primary keys
- Instant for timestamps
- @RequiredArgsConstructor (no @Autowired)
- Java records for DTOs (nested in Service)
- /v1/ API paths
- Schema: app
- Flyway migrations

## Frontend Structure

```
frontend/
├── package.json
└── src/
    ├── components/     # Reusable UI components
    ├── pages/          # Page components
    ├── services/       # API calls (axios)
    ├── hooks/          # Custom React hooks
    └── types/          # TypeScript interfaces
```

### Conventions
- Functional components with hooks
- TypeScript for all files
- TanStack Query for data fetching
- Tailwind CSS for styling

## Usage

```bash
# Run for your tickets in active sprint
.ralphy/scripts/ralph-jira.sh --my-tickets --active-sprint

# Backend only
.ralphy/scripts/ralph-jira.sh --backend-only --my-tickets

# Frontend only
.ralphy/scripts/ralph-jira.sh --frontend-only --my-tickets
```

## Completion Signal

When implementation is complete, respond with:

```
<promise>COMPLETE</promise>
```

Do NOT commit - Ralph handles git operations.
