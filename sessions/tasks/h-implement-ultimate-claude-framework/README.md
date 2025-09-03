---
task: h-implement-ultimate-claude-framework
branch: feature/ultimate-claude-framework
status: pending
created: 2025-09-03
modules: [framework-core, mcp-integrations, tmux-orchestration, git-worktree-manager, emacs-integration, prompt-library]
---

# Ultimate Claude Code Framework

## Problem/Goal
Create the ultimate Claude Code framework by combining the best features from SuperClaudeCode, cc-sessions, and tmux-orchestrator, while preserving existing MCP integrations (whatsapp, org-roam, browser interaction) and adding Emacs-friendly workflows.

## Success Criteria
- [ ] Research and analyze features from SuperClaudeCode, cc-sessions, and tmux-orchestrator
- [ ] Design unified framework architecture that incorporates best practices from all three
- [ ] Implement multitasking and orchestration capabilities from tmux-orchestrator
- [ ] Integrate cc-sessions' agentic loop and thoughtful problem-solving approach
- [ ] Preserve all current MCP integrations (whatsapp, org-roam, browser interaction)
- [ ] Create pre-made reusable prompts for planning, implementing, diagnosing, and organizing
- [ ] Build git worktree management functionality
- [ ] Add Emacs integration support
- [ ] Ensure framework maintains cc-sessions' ease of getting started
- [ ] Create comprehensive documentation and setup guides
- [ ] Test framework with complex multi-project workflows

## Context Files
<!-- Added by context-gathering agent or manually -->
- Current CLAUDE.md configurations
- MCP server configurations  
- Existing sessions system files

## User Notes
Key inspirations:
- **SuperClaudeCode**: Unknown specific features, need investigation
- **cc-sessions**: Agentic loop, forces thought, looks for simple changes, gives right amount of effort per problem, easy setup
- **tmux-orchestrator**: Multitasking and orchestration for complex projects
- **Current config**: Keep MCP integrations (whatsapp, org-roam, browser), Emacs user workflow

Target users: Heavy Claude Code users working on series of highly complex projects

## Context Manifest

### How Current Sessions System Works: Architecture & Flow

The current cc-sessions system operates through a sophisticated hook-based architecture that enforces the Discussion, Alignment, Implementation, Check (DAIC) workflow. When a user submits a prompt, the system immediately evaluates whether Claude is in "discussion mode" or "implementation mode" through the `UserPromptSubmit` hook in `.claude/hooks/user-messages.py`.

The core enforcement mechanism lives in `.claude/hooks/sessions-enforce.py`, which blocks specific tools (`Edit`, `Write`, `MultiEdit`, `NotebookEdit`) during discussion mode. This hook runs during the `PreToolUse` event and analyzes the tool name against the configured blocked tools list from `sessions/sessions-config.json`. The system uses a state management approach where the current mode is tracked through files in `.claude/state/` directory.

Branch enforcement is a critical feature where the system validates that file edits only occur on the correct git branch for the current task. The hook analyzes the target file path, walks up the directory tree to find the git repository, checks the current branch via `git branch --show-current`, and compares it against the expected branch from `.claude/state/current_task.json`. For multi-repository projects, it handles submodules by checking if services are listed in the task's `services` array and validates both branch alignment and task inclusion.

Context preservation happens through a sophisticated compaction protocol (`sessions/protocols/context-compaction.md`) that uses specialized subagents. When the context window approaches limits, the logging agent records all session progress to the task file, the context-refinement agent checks for architectural discoveries or drift and updates context manifests only when necessary, and the service-documentation agent updates service-specific CLAUDE.md files when interfaces change significantly.

The task management system uses a prefix-based naming convention where tasks are named like `h-implement-feature` (high priority), `m-fix-bug` (medium), or `l-docs-update` (low). Each task maintains state in a JSON file with precise format requirements: `"task"` (just the name), `"branch"` (git branch), `"services"` (affected modules), and `"updated"` (timestamp). Tasks can evolve from simple files to directories with subtasks as complexity grows.

### User's Development Environment: Power User Configuration

The user's global CLAUDE.md configuration reveals a sophisticated development philosophy emphasizing tool leverage, team coordination, and knowledge management. The configuration mandates active use of MCP servers including whatsapp for progress reporting, org-roam for research capture, and browser interaction for external data gathering. The user operates as a heavy Emacs user requiring seamless integration with their existing workflow.

The configuration emphasizes a research-first approach where every completed task or subtask should extract reusable patterns, identify key learnings, note tool improvements, and capture process improvements. The user values long-term knowledge building with a specific instruction to "only preserve information that will be valuable in 6 months." This creates a compounding knowledge base requirement for the framework.

Team coordination is critical with expectations for maintaining ROADMAP.md and TASKS.md files, proactive GitHub repository management (creating/commenting/closing issues and PRs), and regular progress reporting via WhatsApp MCP integration. The user explicitly wants Claude to act as a product manager for large codebases and delegate to specialized teams while focusing on high-level architecture.

Git workflow requirements are strict: always create branches (never commit to main), one-liner commit messages without AI attribution, never include Claude as co-author, and be extremely cautious about environment files and secrets. The configuration includes comprehensive security practices, accessibility standards, and performance optimization guidelines.

### Research Analysis: Three Source Frameworks

**cc-sessions (575 stars, 43 forks)**: The primary inspiration for the current system, cc-sessions solves the fundamental problem of "vibe coding" producing garbage software. It enforces discussion before implementation through hooks that Claude cannot bypass, providing automatic context compaction when context windows fill, state management that persists between sessions, and task management that maintains memory across sessions. The system uses DAIC (Discussion, Alignment, Implementation, Check) methodology where Claude must discuss and get approval before writing code. Key features include trigger phrases that unlock implementation mode, comprehensive branch enforcement across multi-repo projects, read-only command allowlisting for bash operations, and specialized subagents for context management (logging, context-refinement, service-documentation).

**SuperClaudeCode (0 stars, 0 forks)**: Described as "a configuration framework that enhances Claude Code with specialized commands, cognitive personas, and development methodologies." While the repository appears to have limited public activity, the concept focuses on cognitive personas and specialized commands, suggesting an approach centered around role-based AI behavior modification and pre-configured command libraries for different development scenarios.

**tmux-orchestrator (1 star, 0 forks)**: A shell-based system for AI-powered development teams using tmux sessions. It automatically detects project types (React/Vue, Python/Django, Go, Rust) and deploys appropriate team compositions: small projects get 1 Developer + 1 PM, medium projects get Lead Dev + Dev + QA + PM, large projects get Tech Lead + 2 Devs + QA + DevOps + PM. The system enforces quality gates (80% test coverage minimum, conventional commits, code reviews mandatory) and includes emergency protocols for production incidents. Each agent gets immediate actionable instructions and tools for self-operation through scheduled check-ins using custom shell scripts.

### For Ultimate Framework Implementation: Integration Strategy

The ultimate framework needs to synthesize the proven DAIC methodology from cc-sessions with the multi-agent orchestration concepts from tmux-orchestrator, while adding cognitive personas from SuperClaudeCode and preserving the user's critical MCP integrations.

The architecture should maintain cc-sessions' hook-based enforcement mechanism but extend it to support orchestrated multi-agent workflows. The current `.claude/hooks/sessions-enforce.py` provides the foundation, but needs enhancement to coordinate multiple autonomous agents working in parallel while maintaining the discussion-before-implementation principle across all agents.

MCP integration preservation is critical - the framework must maintain seamless integration with whatsapp (for progress reporting), org-roam (for research capture), and browser interaction tools. The user's Emacs workflow requires the framework to provide native Emacs integration, potentially through MCP servers or elisp packages that can interact with the orchestration system.

Task management needs evolution from the current single-task focus to support complex multi-project workflows with parallel workstreams. The framework should extend the current task prefix system (`h-`, `m-`, `l-`) to support orchestrated tasks that can spawn and coordinate multiple sub-agents working on different aspects simultaneously.

The prompt library requirement suggests creating a comprehensive collection of specialized prompts for planning (architectural decisions, requirement analysis), implementing (code generation, test writing, debugging), diagnosing (error analysis, performance issues), and organizing (refactoring, documentation). These prompts should integrate with the cognitive personas to provide role-specific guidance.

Git worktree management functionality should build on the existing branch enforcement to support parallel development streams where different agents can work on different features simultaneously while maintaining proper isolation and coordination.

### Technical Reference Details

#### Current Hook System Architecture

```python
# Core enforcement hook structure
PreToolUse hooks:
- sessions-enforce.py: DAIC mode enforcement, branch validation, tool blocking
- task-transcript-link.py: Task context injection

PostToolUse hooks:
- post-tool-use.py: Cleanup and validation after tool execution

UserPromptSubmit hooks:
- user-messages.py: Mode detection and trigger phrase processing

SessionStart hooks:
- session-start.py: Context loading and task state restoration
```

#### Task State Management Schema

```json
{
  "task": "task-name",        // Just name, no path or extension
  "branch": "feature/branch", // Git branch name (not "branch_name")
  "services": ["service1"],   // Array of affected modules/services
  "updated": "2025-08-27"     // Date in YYYY-MM-DD format
}
```

#### Configuration Structure

```json
// sessions/sessions-config.json
{
  "developer_name": "Ariel",
  "trigger_phrases": ["make it so", "run that", "go ahead", "yert"],
  "blocked_tools": ["Edit", "Write", "MultiEdit", "NotebookEdit"],
  "task_detection": {"enabled": true},
  "branch_enforcement": {"enabled": true},
  "api_mode": false
}
```

#### MCP Integration Points

The framework must preserve and enhance existing MCP integrations:
- **whatsapp MCP server**: Progress reporting during long sessions
- **org-roam MCP server**: Research capture and knowledge management
- **browser interaction MCP**: External data gathering and research

#### Emacs Integration Requirements

The user's heavy Emacs usage requires the framework to provide:
- Native elisp integration for task management
- Org-mode compatible task and project structures
- Seamless buffer/window management coordination
- Integration with existing Emacs packages and workflows

#### Framework Extension Architecture

```
Ultimate Framework Architecture:
├── Core DAIC Engine (from cc-sessions)
│   ├── Hook-based enforcement
│   ├── State management
│   └── Context compaction
├── Multi-Agent Orchestrator (from tmux-orchestrator)
│   ├── Team composition algorithms
│   ├── Agent lifecycle management
│   └── Inter-agent communication
├── Cognitive Personas (from SuperClaudeCode)
│   ├── Role-specific prompt libraries
│   ├── Specialized command sets
│   └── Context-aware behavior modification
├── MCP Integration Layer
│   ├── Preserved existing integrations
│   ├── New orchestration-specific MCP servers
│   └── Cross-agent MCP tool sharing
└── Emacs Integration Module
    ├── Task management elisp package
    ├── Agent status monitoring
    └── Workflow integration hooks
```

#### Implementation Priorities

1. **Immediate**: Extend current sessions system to support multi-agent coordination while preserving DAIC methodology
2. **Near-term**: Implement cognitive personas and specialized command libraries, integrate tmux-orchestrator's team composition logic
3. **Future**: Build comprehensive Emacs integration, create advanced multi-project workflow orchestration

## Work Log
- [2025-09-03] Created task structure and initial requirements analysis
- [2025-09-03] Comprehensive context analysis of cc-sessions architecture, user configuration, and source repositories