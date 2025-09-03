# UFC - Ultimate Framework for Claude

The Ultimate Framework for Claude (UFC) revolutionizes AI-assisted development by combining cognitive personas with specialized agent teams that work collaboratively on complex tasks, while preserving the proven DAIC workflow and adding powerful multi-project orchestration capabilities.

## 🌟 Key Features

### Core Strengths
- **DAIC Workflow**: Proven Discussion-Alignment-Implementation-Check methodology from cc-sessions
- **Persona-Led Agent Teams**: 9 cognitive personas that assemble and coordinate specialized agent teams
- **Multi-Agent Collaboration**: Teams of experts (typescript-expert, code-review, security, etc.) working together
- **Emacs-Based Orchestration**: Team coordination within Emacs with dedicated workspaces per agent team
- **22 Team Commands**: Comprehensive command library designed for collaborative agent execution
- **Git Worktree Integration**: Team-aware branch management and collaborative workflow coordination
- **MCP Service Integration**: WhatsApp, org-roam, and browser automation for team notifications and knowledge sharing

### What Makes UFC Different

🎯 **DAIC-First Design**: Every feature respects the Discussion → Alignment → Implementation → Check workflow that makes cc-sessions so effective

👥 **Persona-Managed Teams**: Cognitive personas assemble and coordinate specialized agent teams for optimal task execution

⚡ **Emacs Native**: Deep integration with your existing Emacs workflow with team workspace management

🔄 **Multi-Project Ready**: Handle complex projects with multiple specialized agent teams working concurrently

📱 **Always Connected**: Native MCP integration for team notifications, knowledge capture, and coordination

## 🚀 Quick Start

### Installation

1. **Clone and Setup UFC**
   ```bash
   cd your-project-directory
   git clone [ufc-repo] .ufc
   cp .ufc/sessions/emacs/* ~/.emacs.d/ufc/
   ```

2. **Add to Emacs Configuration**
   ```elisp
   (add-to-list 'load-path "~/.emacs.d/ufc/")
   (require 'ufc)
   (ufc-mode 1)
   ```

3. **Verify Installation**
   ```
   C-c c s  ; Show UFC status
   ```

### First Project Setup

1. **Initialize UFC in your project**
   ```bash
   mkdir sessions
   cp -r .ufc/sessions/* sessions/
   ```

2. **Create your first task**
   ```
   C-c c t  ; Create new task
   ```

3. **Activate a persona team**
   ```
   C-c c p  ; Activate persona with agent team
   ```

4. **Start orchestrated team development**
   ```
   C-c c o  ; Orchestrate project with agent teams
   ```

## 👥 Persona-Led Agent Teams

UFC provides 9 cognitive personas that assemble and coordinate specialized agent teams:

| Persona | Team Leadership | Agent Team Composition | Best For |
|---------|----------------|------------------------|----------|
| **Architect** | System design strategy | general-purpose, service-documentation, context-gathering | Architecture decisions, system design, requirements analysis |
| **Frontend** | UI/UX coordination | typescript-expert, code-review, context-gathering | Interface design, user interactions, component architecture |
| **Backend** | API/Database teams | typescript-expert, code-review, service-documentation | Server systems, data handling, API development |
| **Security** | Security audit teams | code-review, general-purpose, service-documentation | Security reviews, threat modeling, compliance audits |
| **Performance** | Optimization teams | typescript-expert, code-review, general-purpose | Performance tuning, bottlenecks, optimization analysis |
| **QA** | Testing coordination | code-review, typescript-expert, context-gathering | Test strategies, quality gates, systematic testing |
| **DevOps** | Infrastructure teams | general-purpose, service-documentation, context-gathering | Deployment, CI/CD, monitoring, infrastructure |
| **Research** | Investigation teams | general-purpose, context-gathering, context-refinement | Research tasks, analysis, knowledge synthesis |
| **Mentor** | Teaching coordination | code-review, service-documentation, context-refinement | Code review, mentoring, knowledge transfer |

### Persona Team Assembly Examples

```elisp
;; Architect persona assembles system design team
(ufc-personas-activate-with-team "architect" "Designing microservices architecture")
;; Automatically assembles: general-purpose + service-documentation + context-gathering

;; Security persona creates audit team
(ufc-personas-switch-team "security" "Security audit of authentication system")
;; Automatically assembles: code-review + general-purpose + service-documentation

;; Multi-persona team collaboration
(ufc-personas-collaborate-teams '("frontend" "backend" "qa") "Building user dashboard")
;; Coordinates multiple specialized agent teams working together
```

## 🎯 The DAIC Workflow

UFC preserves and enhances the proven DAIC methodology:

### **Discussion Mode** 💬
- Analyze requirements and explore approaches
- Persona-driven analysis and recommendations  
- Command planning and strategy development
- Tools: Analysis commands, research, planning

### **Alignment** 🤝
- Confirm implementation approach
- Validate command parameters and strategy
- Team coordination and role assignment
- User approval checkpoint

### **Implementation** ⚡
- Execute planned commands and development
- Code generation, testing, deployment
- Git worktree management
- Persona-specific implementations

### **Check** ✅
- Validate results and quality
- Run tests and verify functionality
- MCP notifications and progress updates
- Prepare for next iteration

Use `daic` command to transition between modes!

## 📋 22 UFC Team Commands

UFC provides specialized commands designed for agent team collaboration across 5 categories:

### Development Commands (Team-Based)
- `ufc-implement` - Persona-led team implementation with specialized agents
- `ufc-prototype` - Rapid prototyping using coordinated agent teams
- `ufc-refactor` - Systematic refactoring with code-review + typescript-expert teams

### Analysis Commands (Multi-Agent)
- `ufc-analyze` - Deep architectural analysis using research + context-gathering teams
- `ufc-review` - Multi-agent code review with specialized review teams
- `ufc-audit` - Security and compliance audit using security-focused agent teams
- `ufc-profile` - Performance profiling with typescript-expert + analysis teams
- `ufc-debug` - Systematic debugging using coordinated diagnostic teams

### Operations Commands (Team Coordination)
- `ufc-deploy` - Intelligent deployment using devops-focused agent teams
- `ufc-monitor` - System monitoring setup with infrastructure teams
- `ufc-backup` - Backup strategy using coordinated operations teams
- `ufc-migrate` - Data/system migration with database + documentation teams
- `ufc-scale` - Scaling analysis using performance + architecture teams
- `ufc-troubleshoot` - Incident response with emergency response teams

### Workflow Commands (Team Orchestration)
- `ufc-plan` - Project planning using strategist personas + context teams
- `ufc-design` - Multi-team design collaboration
- `ufc-document` - Documentation using service-documentation + context teams
- `ufc-test` - Comprehensive testing using QA persona + typescript-expert teams
- `ufc-integrate` - System integration using multi-disciplinary teams

### Behavioral Modes (Agent Team Modes)
- `ufc-brainstorm` - Structured brainstorming using diverse agent teams
- `ufc-orchestrate` - Multi-agent team coordination and management

## 🎹 Emacs Keybindings

| Key | Function | Description |
|-----|----------|-------------|
| `C-c c t` | ufc-create-task | Create new UFC task |
| `C-c c o` | ufc-orchestrate-project | Start project orchestration with agent teams |
| `C-c c p` | ufc-activate-persona-team | Activate cognitive persona with agent team |
| `C-c c P` | ufc-deactivate-persona-team | Deactivate persona and disband team |
| `C-c c w` | ufc-setup-worktree-for-task | Create git worktree for team collaboration |
| `C-c c x` | ufc-command | Execute UFC team command |
| `C-c c s` | ufc-status | Show framework and team status |

## 🔧 Configuration

### UFC Configuration (`sessions/ufc-config.json`)

```json
{
  "agent_teams_enabled": true,
  "orchestration_enabled": true,
  "worktree_management": true,
  "mcp_integrations": ["whatsapp", "org-roam", "browser"],
  "emacs_integration": {
    "layout": "horizontal",
    "auto_notify": true,
    "default_persona": "architect"
  },
  "agent_hr_manager": {
    "auto_assemble_teams": true,
    "team_size_limits": {
      "min": 2,
      "max": 5
    }
  }
}
```

### Emacs Customization

```elisp
(setq ufc-default-persona "architect")
(setq ufc-orchestration-layout 'horizontal)
(setq ufc-auto-notify-completion t)
(setq ufc-agent-teams-enabled t)
```

## 🌐 MCP Integration

UFC seamlessly integrates with MCP services for team coordination:

### WhatsApp Integration
- Automatic task completion notifications
- Team coordination messages
- Progress updates and alerts
- Remote status monitoring

### org-roam Integration  
- Knowledge capture during development
- Decision documentation
- Pattern identification
- Cross-project learning

### Browser Integration
- UI testing automation
- Documentation capture
- Research assistance
- Deployment verification

### Configuration
```json
{
  "whatsapp": {
    "auto_notify": true,
    "events": ["task_completed", "error_occurred", "milestone_reached"]
  },
  "org-roam": {
    "capture_decisions": true,
    "link_tasks": true,
    "pattern_recognition": true
  },
  "browser": {
    "ui_testing": true,
    "research_automation": true
  }
}
```

## 🌳 Git Worktree Management

UFC provides advanced git worktree capabilities for team collaboration:

### Automatic Worktree Creation
```elisp
;; Create worktree for current task and team
(ufc-worktree-create-for-task)

;; Switch between team worktrees
(ufc-worktree-quick-switch)

;; Sync all team worktrees
(ufc-worktree-sync-all)
```

### Worktree Workflow
1. **Task Creation**: Automatically creates associated worktree
2. **Branch Management**: Ensures correct branch per worktree
3. **Context Switching**: Seamless switching between task contexts
4. **Cleanup**: Automatic cleanup of completed task worktrees

## 📊 Project Orchestration

### Single Project Orchestration
```elisp
;; Start team orchestration for web application
(ufc-orchestrate-project "web-application")

;; This creates:
;; - Main orchestrator buffer (org-mode)
;; - Agent team workspaces
;; - Coordinated multi-agent workflow management
```

### Multi-Project Orchestration
```elisp
;; Coordinate multiple projects with agent teams
(ufc-orchestrate-multi-project '("frontend-app" "api-service" "infrastructure"))
```

### Workspace Layout

UFC creates structured Emacs workspaces for agent teams:

```
┌─────────────────┬─────────────────┬─────────────────┐
│   Orchestrator  │    Frontend     │    Backend      │
│   (org-mode)    │   Workspace     │   Workspace     │
│                 │                 │                 │
│ * Team Status   │ * UI Tasks      │ * API Tasks     │
│ * Coordination  │ * Components    │ * Database      │
│ * Progress      │ * Styling       │ * Performance   │
└─────────────────┼─────────────────┼─────────────────┤
│       QA        │    Security     │    DevOps       │
│   Workspace     │   Workspace     │   Workspace     │
│                 │                 │                 │
│ * Test Plans    │ * Audits        │ * Deployment    │
│ * Quality Gates │ * Compliance    │ * Monitoring    │
└─────────────────┴─────────────────┴─────────────────┘
```

## 📚 Advanced Usage

### Command Chaining
```elisp
;; Execute command sequence with persona team coordination
(ufc-analyze "authentication system" :persona "security")
(ufc-design "secure auth flow" :persona "architect") 
(ufc-implement "JWT authentication" :persona "backend")
(ufc-test "auth endpoints" :persona "qa")
```

### Custom Workflows
```elisp
;; Define custom team workflow
(defun my-feature-workflow (feature-name)
  "Complete feature development workflow with agent teams."
  (ufc-create-task feature-name "h-" "implement-" "architect")
  (ufc-orchestrate-project "web-application")
  (ufc-personas-collaborate-teams '("architect" "frontend" "backend" "qa") 
                                  (format "Implementing %s" feature-name)))
```

### Integration with Existing Tools
```elisp
;; Integrate with magit
(defun ufc-commit-with-persona-team ()
  "Commit changes with active persona team context."
  (interactive)
  (when ufc--active-persona-teams
    (let ((persona (car (car ufc--active-persona-teams))))
      (magit-commit-create (list "--author" (format "%s Team <ufc@example.com>" 
                                                   (capitalize persona)))))))
```

## 🔍 Troubleshooting

### Common Issues

**Q: UFC mode not activating**
```elisp
;; Check if UFC can find project root
(ufc--find-project-root)

;; Manually set sessions directory
(setq ufc-sessions-dir "/path/to/your/sessions")
```

**Q: Agent teams not loading**
```bash
# Check personas and agent config exists
ls sessions/personas/
ls sessions/agents/

# Regenerate default personas and agent teams
rm -rf sessions/personas/
(ufc-personas-load-definitions)
(ufc-agent-teams-initialize)
```

**Q: Worktree creation failing**
```bash
# Check git configuration
git config --get user.name
git config --get user.email

# Verify git worktree support
git worktree --help
```

**Q: MCP notifications not working**
```bash
# Check MCP queue files
ls sessions/mcp/
cat sessions/mcp/whatsapp_queue.json
```

### Debug Mode
```elisp
;; Enable UFC debugging
(setq ufc-debug t)

;; Check framework status
(ufc-status)

;; View active persona teams and contexts
(ufc-personas-show-active-teams)
```

## 🎯 Best Practices

### 1. Embrace the DAIC Flow
- Always start in Discussion mode for analysis
- Use Alignment to confirm approach before Implementation
- Check results thoroughly before moving on

### 2. Leverage Personas Strategically
- Match persona expertise to task requirements
- Use multiple personas for complex tasks
- Switch personas when perspectives change

### 3. Organize with Worktrees
- One worktree per significant feature/task
- Keep main branch clean and stable
- Use descriptive branch naming

### 4. Coordinate via Org-Mode
- Use orchestrator buffer as central coordination
- Update progress regularly
- Maintain clear communication logs

### 5. Integrate MCP Services
- Enable auto-notifications for important events
- Capture decisions in org-roam
- Use browser automation for repetitive tasks

## 🤝 Contributing

UFC is designed to be extensible:

### Adding New Persona Teams
1. Create persona definition in `sessions/personas/`
2. Define agent team composition and coordination style
3. Map to relevant UFC team commands

### Creating Custom Team Commands
1. Add command template to `sessions/prompts/command-library.json`
2. Define parameters and team collaboration examples
3. Map to appropriate persona-agent team combinations

### Extending MCP Integration
1. Add service configuration to `sessions/mcp/integrations.json`
2. Implement notification routing
3. Create service-specific actions

## 📖 Examples

See `sessions/examples/` directory for:
- Complete project workflows
- Persona collaboration examples
- Custom command implementations
- MCP integration patterns
- Advanced orchestration scenarios

## 🙏 Acknowledgments

UFC builds upon the excellent work of:
- [cc-sessions](https://github.com/GWUDCAP/cc-sessions) - DAIC workflow and task management
- [SuperClaudeCode](https://github.com/SuperCodeTool/SuperClaudeCode) - Cognitive personas and specialized commands
- [tmux-orchestrator](https://github.com/alamin-mahamud/tmux-orchestrator) - Multi-agent coordination concepts
- [SuperClaude Framework](https://github.com/SuperClaude-Org/SuperClaude_Framework) - Behavioral modes and meta-cognitive processing

---

**Happy Coding with Ultimate Framework for Claude! 🚀**

*Combining the discipline of DAIC, the power of persona-led agent teams, and the elegance of Emacs.*