# Full-Stack Development Workflow Example

This example demonstrates a complete UCF workflow for building a full-stack web application with user authentication, API endpoints, and a React frontend.

## Project Overview

**Goal**: Build a task management application with:
- React frontend with TypeScript
- Node.js/Express backend
- PostgreSQL database
- JWT authentication
- Real-time updates via WebSocket

## Workflow Demonstration

### Phase 1: Project Initialization and Architecture

#### 1.1 Start with Architect Persona
```elisp
;; Activate architect for system design
M-x ucf-personas-activate-with-context
→ architect
→ "Design full-stack task management application architecture"
```

#### 1.2 Create High-Priority Task
```elisp
M-x ucf-create-task
→ task-manager-app
→ h-                    ; High priority
→ implement-           ; Implementation task
→ architect            ; Start with architect persona
```

#### 1.3 Execute Architecture Analysis
```elisp
M-x ucf-command
→ ucf-analyze
```

**Command Parameters:**
```
Target: Full-stack task management application
Analysis Dimensions: scalability, security, user experience, maintainability
Risk Factors: authentication vulnerabilities, data consistency, performance bottlenecks
Improvement Areas: caching strategy, error handling, monitoring
Analysis Methods: component diagram, data flow analysis, threat modeling
```

**Expected Output:**
- System architecture diagram
- Component breakdown
- Technology stack recommendations
- Security considerations
- Scalability plan

### Phase 2: Team Orchestration

#### 2.1 Start Project Orchestration
```elisp
M-x ucf-orchestrate-project
→ web-application      ; Project type
```

**UCF creates orchestration workspace:**
```
┌─────────────────┬─────────────────┬─────────────────┐
│   Orchestrator  │    Frontend     │    Backend      │
│                 │   (React/TS)    │  (Node/Express) │
├─────────────────┼─────────────────┼─────────────────┤
│   Security      │       QA        │     DevOps      │
│ (Auth/Validation│   (Testing)     │  (Deployment)   │
└─────────────────┴─────────────────┴─────────────────┘
```

#### 2.2 Set Up Git Worktrees
```elisp
M-x ucf-setup-worktree-for-task
```

**Creates:**
- `../project-wt-h-implement-task-manager-app/` worktree
- `feature/implement-task-manager-app` branch

### Phase 3: Multi-Persona Development

#### 3.1 Backend Development (Backend Persona)
```elisp
M-x ucf-personas-switch
→ backend
→ "API development and database design"
```

**Execute Backend Commands:**
```elisp
M-x ucf-command
→ ucf-implement

Parameters:
- Feature: REST API for task management
- Requirements: CRUD operations, authentication, validation
- Persona Focus: performance and data consistency
- Quality Criteria: comprehensive error handling, input validation
```

**Backend Implementation Checklist:**
- [ ] Database schema design
- [ ] JWT authentication middleware
- [ ] Task CRUD endpoints
- [ ] Input validation
- [ ] Error handling
- [ ] API documentation

#### 3.2 Frontend Development (Frontend Persona)
```elisp
M-x ucf-personas-switch
→ frontend
→ "React application with TypeScript and modern UI"
```

**Execute Frontend Commands:**
```elisp
M-x ucf-command  
→ ucf-implement

Parameters:
- Feature: React task management interface
- Requirements: TypeScript, responsive design, real-time updates
- Persona Focus: user experience and accessibility
- Quality Criteria: component reusability, performance optimization
```

**Frontend Implementation Checklist:**
- [ ] Component architecture
- [ ] TypeScript interfaces
- [ ] State management (Context/Redux)
- [ ] Authentication flow
- [ ] Responsive design
- [ ] WebSocket integration

#### 3.3 Security Review (Security Persona)
```elisp
M-x ucf-personas-switch
→ security
→ "Security audit of authentication and API endpoints"
```

**Execute Security Commands:**
```elisp
M-x ucf-command
→ ucf-audit

Parameters:
- Audit Scope: authentication system, API endpoints, data validation
- Compliance Standards: OWASP Top 10, JWT best practices
- Vulnerability Types: injection attacks, authentication bypass, XSS
- Risk Levels: critical, high, medium, low
- Remediation Plan: prioritized security fixes with timelines
```

**Security Review Checklist:**
- [ ] JWT token security
- [ ] Input validation
- [ ] SQL injection prevention
- [ ] CORS configuration
- [ ] Rate limiting
- [ ] HTTPS enforcement

### Phase 4: Quality Assurance

#### 4.1 Switch to QA Persona
```elisp
M-x ucf-personas-switch
→ qa
→ "Comprehensive testing strategy for full-stack application"
```

#### 4.2 Design Test Strategy
```elisp
M-x ucf-command
→ ucf-test

Parameters:
- Testing Targets: API endpoints, React components, integration flows
- Testing Approaches: TDD, BDD, component testing
- Test Types: unit, integration, e2e, performance
- Test Scenarios: happy path, edge cases, error conditions, concurrent users
- Automation Level: fully automated CI/CD pipeline
- Quality Gates: 90% coverage, all tests pass, performance benchmarks
```

**Testing Implementation:**
- Unit tests for API endpoints
- React component tests
- Integration tests for auth flow
- E2E tests with Playwright
- Performance tests with load testing

### Phase 5: Deployment and DevOps

#### 5.1 Switch to DevOps Persona
```elisp
M-x ucf-personas-switch
→ devops
→ "Production deployment with CI/CD pipeline"
```

#### 5.2 Execute Deployment Strategy
```elisp
M-x ucf-command
→ ucf-deploy

Parameters:
- Deployment Target: full-stack web application
- Environment: production
- Deployment Strategy: blue-green deployment
- Safety Checks: health checks, smoke tests, database migrations
- Rollback Plan: automated rollback on failure with monitoring alerts
- Success Metrics: response time < 200ms, error rate < 0.1%, uptime > 99.9%
```

**DevOps Implementation:**
- Docker containerization
- CI/CD pipeline (GitHub Actions)
- Database migration strategy
- Monitoring and alerting
- Log aggregation
- Backup strategy

### Phase 6: Monitoring and Maintenance

#### 6.1 Set Up Monitoring
```elisp
M-x ucf-command
→ ucf-monitor

Parameters:
- Monitoring Targets: API endpoints, database performance, user sessions
- Key Metrics: response time, error rate, throughput, resource usage
- Alert Conditions: error rate > 1%, response time > 500ms, database connections > 80%
- Escalation Procedures: team notification, automated scaling, incident response
- Monitoring Dashboards: real-time operational dashboard, business metrics
```

### Phase 7: Performance Optimization

#### 7.1 Switch to Performance Persona
```elisp
M-x ucf-personas-switch
→ performance
→ "Application performance optimization and tuning"
```

#### 7.2 Execute Performance Analysis
```elisp
M-x ucf-command
→ ucf-profile

Parameters:
- Performance Target: full application stack
- Performance Metrics: page load time, API response time, database query time
- Bottlenecks: slow queries, large bundle size, memory leaks
- Optimization Strategies: database indexing, code splitting, caching, CDN
- Performance Goals: < 2s initial load, < 100ms API response, 90+ Lighthouse score
```

## Multi-Project Coordination

### Managing Multiple Services

When the application grows to microservices:

```elisp
;; Orchestrate multiple related projects
M-x ucf-orchestrate-multi-project
→ frontend-app, user-service, task-service, notification-service
```

**Creates coordinated workspaces:**
- Each service gets its own worktree
- Cross-service integration planning
- Shared orchestrator for coordination
- Unified deployment pipeline

### Team Collaboration Example

```elisp
;; Set up team collaboration
M-x ucf-personas-collaborate
→ architect, frontend, backend, security, qa, devops
→ "Sprint planning for user management feature"
```

**Collaboration Workflow:**
1. **Architect** defines system design
2. **Frontend** and **Backend** work in parallel
3. **Security** reviews implementation
4. **QA** validates functionality
5. **DevOps** handles deployment

## MCP Integration Examples

### WhatsApp Notifications
```json
{
  "event": "task_completed",
  "message": "✅ Full-stack task manager completed: All tests passing, deployed to staging",
  "details": {
    "task": "h-implement-task-manager-app",
    "personas_used": ["architect", "frontend", "backend", "security", "qa", "devops"],
    "duration": "5 days",
    "tests_status": "97% coverage, all passing"
  }
}
```

### org-roam Knowledge Capture
```markdown
# Task Manager Architecture Decision

## Decision
Chose React + Node.js + PostgreSQL stack for task management application

## Context
- Need real-time updates: WebSocket support
- Team TypeScript expertise: React + Node.js TypeScript
- Data relationships: PostgreSQL relational model

## Consequences
- Faster development with familiar stack
- Strong typing across full stack
- Scalable real-time architecture
- PostgreSQL ACID guarantees for task data

## Related
[[Full-Stack Architecture Patterns]]
[[Authentication Strategies]]
[[Real-time Web Applications]]
```

## Expected Outcomes

### Code Quality Metrics
- **Test Coverage**: 95%+ across all components
- **Performance**: Page load < 2s, API response < 100ms
- **Security**: Zero critical vulnerabilities
- **Accessibility**: WCAG 2.1 AA compliance

### Development Metrics
- **Time to Market**: 2 weeks with UCF vs 4 weeks traditional
- **Bug Rate**: 60% reduction due to multi-persona review
- **Code Review Efficiency**: 80% faster with persona-specific reviews
- **Team Coordination**: Real-time sync across 6 specialist personas

### Business Impact
- **Developer Productivity**: 50% improvement
- **Code Quality**: 70% fewer post-deployment issues
- **Team Learning**: Cross-functional knowledge sharing
- **Maintainability**: Clear architecture and documentation

## Lessons Learned

### What Worked Well
1. **DAIC Workflow**: Discussion → Alignment → Implementation → Check cycle prevented rework
2. **Persona Switching**: Each phase benefited from specialist perspective
3. **Emacs Integration**: Seamless workflow within familiar environment
4. **Git Worktrees**: Parallel development without branch conflicts
5. **MCP Notifications**: Team stayed informed of progress automatically

### Areas for Improvement
1. **Initial Setup**: Could be streamlined with more automation
2. **Persona Transitions**: Smooth handoff between personas needed better coordination
3. **Testing Integration**: Earlier test planning could prevent later issues
4. **Performance Monitoring**: Real-time performance feedback during development

### Best Practices Discovered
1. **Start with Architect**: Always begin complex projects with architectural analysis
2. **Security Early**: Integrate security persona from design phase, not just review
3. **Parallel Development**: Use multiple personas simultaneously for complex features
4. **Continuous Check**: Regular DAIC checks prevent accumulated technical debt
5. **Document Decisions**: org-roam integration captures valuable architectural decisions

This example demonstrates how UCF enables a systematic, multi-perspective approach to full-stack development while maintaining the discipline of the DAIC workflow.