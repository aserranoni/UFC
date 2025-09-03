# UCF Quick Reference

## Essential Keybindings

| Key | Action | Description |
|-----|--------|-------------|
| `C-c c t` | Create Task | Create new UCF task with persona |
| `C-c c o` | Orchestrate | Start project orchestration |
| `C-c c p` | Activate Persona | Switch to cognitive persona |
| `C-c c P` | Deactivate Persona | Remove active persona |
| `C-c c w` | Setup Worktree | Create git worktree for task |
| `C-c c x` | Execute Command | Run UCF specialized command |
| `C-c c s` | Show Status | Display framework status |

## DAIC Flow

1. **Discussion** 💬 - Analyze and explore (default mode)
2. **Alignment** 🤝 - Confirm approach with user
3. **Implementation** ⚡ - Execute planned work (`daic` to enter)
4. **Check** ✅ - Validate and verify (`daic` to return to Discussion)

## Quick Actions

### Start New Feature
```
C-c c t          # Create task
→ feature-name   # Name it
→ h-            # High priority
→ implement-    # Implementation type
→ architect     # Starting persona
```

### Orchestrate Team
```
C-c c o          # Start orchestration
→ web-app       # Project type
```

### Switch Persona Context
```
C-c c p          # Activate persona
→ security      # Choose persona
→ "audit auth"  # Provide context
```

## Essential Commands

| Command | Persona | Use Case |
|---------|---------|----------|
| `ucf-analyze` | architect, security | System analysis |
| `ucf-implement` | backend, frontend | Feature development |
| `ucf-review` | qa, security | Code review |
| `ucf-test` | qa | Testing strategy |
| `ucf-deploy` | devops | Deployment |
| `ucf-debug` | backend | Troubleshooting |

## Personas Cheat Sheet

| Persona | Focus | When to Use |
|---------|-------|-------------|
| 🏗️ **architect** | System design | Architecture, planning, big picture |
| 🎨 **frontend** | UI/UX | Interface, user experience, styling |
| ⚙️ **backend** | APIs, data | Server logic, databases, performance |
| 🔒 **security** | Safety | Security reviews, vulnerability checks |
| ⚡ **performance** | Speed | Optimization, profiling, efficiency |
| 🧪 **qa** | Quality | Testing, validation, quality gates |
| 🚀 **devops** | Operations | Deployment, CI/CD, infrastructure |
| 🔍 **research** | Analysis | Investigation, documentation, learning |
| 👨‍🏫 **mentor** | Teaching | Code review, guidance, best practices |

## Worktree Management

```bash
# Quick worktree operations
C-c c w          # Create worktree for current task
M-x ucf-worktree-list         # List all worktrees
M-x ucf-worktree-quick-switch # Switch between worktrees
M-x ucf-worktree-cleanup      # Clean completed worktrees
```

## MCP Notifications

| Event | WhatsApp | org-roam | Browser |
|-------|----------|----------|---------|
| Task Started | ✅ | ✅ | ➖ |
| Task Completed | ✅ | ✅ | ➖ |
| Error Occurred | ✅ | ✅ | ➖ |
| Decision Made | ➖ | ✅ | ➖ |
| UI Testing | ➖ | ➖ | ✅ |

## Troubleshooting

| Problem | Quick Fix |
|---------|-----------|
| UCF not loading | `M-x ucf-status` → check project root |
| Personas missing | `M-x ucf-personas-load-definitions` |
| DAIC not working | Check `.claude/state/daic-mode.json` |
| Worktree failed | Verify git 2.30+ and user config |
| No notifications | Check `sessions/mcp/*.json` files |

## Configuration Files

| File | Purpose |
|------|---------|
| `sessions/ucf-config.json` | Main UCF settings |
| `sessions/sessions-config.json` | DAIC and workflow config |
| `sessions/personas/*.json` | Persona definitions |
| `sessions/prompts/command-library.json` | Command templates |
| `.claude/state/current_task.json` | Current task state |
| `.claude/state/daic-mode.json` | DAIC workflow state |

## Emergency Resets

```elisp
;; Reset everything
(ucf-personas-deactivate-all)
M-x ucf-worktree-cleanup-completed
rm sessions/mcp/*.json

;; Reset DAIC state
echo '{"mode": "discussion"}' > .claude/state/daic-mode.json

;; Reset task state  
echo '{"task": null, "branch": null, "services": [], "updated": "'$(date +%Y-%m-%d)'"}' > .claude/state/current_task.json
```

## Tips & Tricks

### Efficient Workflow
1. Start with `architect` for planning
2. Switch to specific persona for implementation
3. Use `qa` for review before completion
4. Always `daic` to transition between discussion/implementation

### Multi-Project Management
```elisp
;; Quick project switching
(setq ucf-project-bookmarks
      '(("frontend" . "/path/to/frontend/")
        ("backend" . "/path/to/backend/")
        ("mobile" . "/path/to/mobile/")))
```

### Custom Keybindings
```elisp
;; Personal shortcuts
(global-set-key (kbd "C-c u a") 'ucf-personas-quick-architect)
(global-set-key (kbd "C-c u s") 'ucf-personas-quick-security) 
(global-set-key (kbd "C-c u q") 'ucf-personas-quick-review)
```

### Org-mode Integration
```elisp
;; Add UCF tasks to agenda
M-x ucf-add-tasks-to-agenda

;; Quick task capture
(setq org-capture-templates
      '(("u" "UCF Task" entry (file "ucf-tasks.org")
         "* TODO %? :ucf:\n  :PROPERTIES:\n  :PERSONA: architect\n  :END:\n")))
```

---

**Keep this reference handy for quick UCF operations! 📚**