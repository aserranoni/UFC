# UCF Setup Guide

This guide will walk you through setting up the Ultimate Claude Framework in your development environment.

## Prerequisites

### Required Software
- **Emacs 28.1+** - Primary interface for UCF
- **Git 2.30+** - Required for worktree functionality
- **Claude Code CLI** - Core AI interaction
- **Python 3.8+** - For hook system and automation

### Optional but Recommended
- **Magit** - Enhanced git integration in Emacs
- **org-mode 9.0+** - Task coordination and documentation
- **MCP Servers** - WhatsApp, org-roam, browser integration

## Installation Methods

### Method 1: Quick Setup (Recommended)

1. **Clone UCF into your project**
   ```bash
   cd your-project-directory
   
   # Option A: Add as submodule (recommended for git projects)
   git submodule add https://github.com/aserranoni/ucf-framework .ucf
   
   # Option B: Direct clone
   git clone https://github.com/aserranoni/ucf-framework .ucf
   ```

2. **Initialize UCF structure**
   ```bash
   # Copy sessions framework
   cp -r .ucf/sessions ./sessions
   
   # Set up Emacs integration
   mkdir -p ~/.emacs.d/ucf
   cp .ucf/sessions/emacs/* ~/.emacs.d/ucf/
   
   # Initialize .claude directory if not exists
   mkdir -p .claude/{state,hooks,agents}
   ```

3. **Configure Emacs**
   ```elisp
   ;; Add to your ~/.emacs.d/init.el
   (add-to-list 'load-path "~/.emacs.d/ucf/")
   (require 'ucf)
   (require 'ucf-tasks)
   (require 'ucf-worktree)  
   (require 'ucf-personas)
   
   ;; Enable UCF globally
   (ucf-mode 1)
   
   ;; Optional: Set custom keybindings
   (global-set-key (kbd "C-c u") ucf-mode-map)
   ```

4. **Verify installation**
   ```
   M-x ucf-status
   ```

### Method 2: Manual Setup

If you prefer manual control over the installation:

1. **Create directory structure**
   ```bash
   mkdir -p sessions/{tasks,protocols,knowledge,ucf,personas,orchestrator,emacs,mcp,tmux,prompts,logs}
   mkdir -p .claude/{state,hooks,agents}
   ```

2. **Install core files**
   ```bash
   # Copy core UCF Python modules
   cp .ucf/sessions/ucf/* ./sessions/ucf/
   
   # Copy persona definitions
   cp .ucf/sessions/personas/* ./sessions/personas/
   
   # Copy command library
   cp .ucf/sessions/prompts/* ./sessions/prompts/
   
   # Copy Emacs integration
   cp .ucf/sessions/emacs/* ~/.emacs.d/ucf/
   ```

3. **Configure sessions**
   ```bash
   # Copy configuration templates
   cp .ucf/sessions-config.json ./sessions/
   
   # Initialize DAIC state
   echo '{"mode": "discussion"}' > .claude/state/daic-mode.json
   echo '{"task": null, "branch": null, "services": [], "updated": "'$(date +%Y-%m-%d)'"}' > .claude/state/current_task.json
   ```

## Configuration

### UCF Configuration

Edit `sessions/ucf-config.json`:

```json
{
  "personas_enabled": true,
  "orchestration_enabled": true,
  "worktree_management": true,
  "mcp_integrations": ["whatsapp", "org-roam", "browser"],
  "emacs_integration": {
    "layout": "horizontal",
    "auto_notify": true,
    "default_persona": "architect"
  },
  "project_patterns": {
    "auto_detect": true,
    "custom_templates": []
  }
}
```

### Sessions Configuration  

Edit `sessions/sessions-config.json`:

```json
{
  "developer_name": "Your Name",
  "trigger_phrases": [
    "make it so",
    "run that", 
    "go ahead",
    "implement",
    "proceed"
  ],
  "blocked_tools": [
    "Edit",
    "Write", 
    "MultiEdit",
    "NotebookEdit"
  ],
  "task_detection": {
    "enabled": true
  },
  "branch_enforcement": {
    "enabled": true
  },
  "ucf_integration": {
    "enabled": true,
    "default_persona": "architect",
    "auto_orchestration": false
  }
}
```

### Emacs Configuration

Customize UCF behavior in your `~/.emacs.d/init.el`:

```elisp
;; UCF Customization
(setq ucf-sessions-dir "/path/to/your/project/sessions")
(setq ucf-default-persona "architect")
(setq ucf-orchestration-layout 'horizontal) ; or 'vertical, 'tabs
(setq ucf-auto-notify-completion t)

;; Custom keybindings (optional)
(with-eval-after-load 'ucf
  (define-key ucf-mode-map (kbd "C-c u t") 'ucf-create-task)
  (define-key ucf-mode-map (kbd "C-c u o") 'ucf-orchestrate-project)
  (define-key ucf-mode-map (kbd "C-c u p") 'ucf-activate-persona)
  (define-key ucf-mode-map (kbd "C-c u w") 'ucf-worktree-create-for-task))

;; Integration with existing tools
(with-eval-after-load 'magit
  (require 'ucf-worktree)
  (define-key magit-mode-map (kbd "W") 'ucf-worktree-list))

(with-eval-after-load 'org-agenda  
  (add-hook 'org-agenda-mode-hook 'ucf-add-tasks-to-agenda))
```

## MCP Integration Setup

### WhatsApp Integration

1. **Install WhatsApp MCP server** (if available)
   ```bash
   pip install whatsapp-mcp-server
   ```

2. **Configure WhatsApp notifications**
   ```json
   {
     "whatsapp": {
       "enabled": true,
       "chat_id": "your-chat-id",
       "auto_notify": ["task_completed", "error_occurred", "milestone_reached"],
       "notification_format": "UCF: {message}"
     }
   }
   ```

### org-roam Integration

1. **Install org-roam** (if not already installed)
   ```elisp
   (use-package org-roam
     :ensure t
     :custom
     (org-roam-directory "~/org-roam/"))
   ```

2. **Configure UCF integration**
   ```json
   {
     "org_roam": {
       "enabled": true,
       "capture_decisions": true,
       "link_tasks": true,
       "knowledge_base_dir": "~/org-roam/ucf/"
     }
   }
   ```

### Browser Integration

1. **Install browser MCP server**
   ```bash
   pip install playwright-mcp-server
   ```

2. **Configure browser automation**
   ```json
   {
     "browser": {
       "enabled": true,
       "headless": false,
       "default_browser": "chromium",
       "capture_screenshots": true
     }
   }
   ```

## Hook System Setup

UCF extends the cc-sessions hook system. Ensure hooks are executable:

```bash
chmod +x .claude/hooks/*.py
```

### Custom Hooks

You can extend UCF with custom hooks:

```python
# .claude/hooks/custom-ucf-hook.py
#!/usr/bin/env python3
"""Custom UCF hook example."""

import json
import sys

def main():
    input_data = json.load(sys.stdin)
    tool_name = input_data.get("tool_name", "")
    
    # Custom UCF logic here
    if tool_name == "ucf-command":
        # Handle UCF command executions
        pass
    
    sys.exit(0)

if __name__ == "__main__":
    main()
```

## Testing Your Installation

### 1. Basic Functionality Test

```elisp
;; In Emacs, test basic UCF functions
M-x ucf-status                    ; Should show framework status
M-x ucf-personas-list-available   ; Should list 9 personas
M-x ucf-worktree-list            ; Should show current worktrees
```

### 2. Create Test Task

```elisp
;; Create a simple test task
M-x ucf-create-task
;; Task name: test-setup
;; Priority: m-
;; Task type: experiment-
;; Persona: research
```

### 3. Test Orchestration

```elisp
;; Test project orchestration
M-x ucf-orchestrate-project
;; Project type: web-application
```

### 4. Test MCP Integration

```bash
# Check MCP queue files are created
ls sessions/mcp/
cat sessions/mcp/whatsapp_queue.json
```

## Troubleshooting

### Common Issues

**❌ "UCF mode failed to initialize"**
```elisp
;; Check if project root is detected
(message "Project root: %s" (ucf--find-project-root))

;; Manually set sessions directory
(setq ucf-sessions-dir "/full/path/to/sessions")
```

**❌ "Personas not loading"**
```bash
# Check personas directory structure
ls -la sessions/personas/
# Should show JSON files for each persona

# Regenerate default personas
rm sessions/personas/*.json
M-x ucf-personas-load-definitions
```

**❌ "Git worktree commands failing"**
```bash
# Check git version and worktree support
git --version  # Should be 2.30+
git worktree --help

# Check git configuration
git config user.name
git config user.email
```

**❌ "DAIC mode not working"**
```bash
# Check DAIC state file
cat .claude/state/daic-mode.json
# Should show {"mode": "discussion"} or {"mode": "implementation"}

# Check hooks are executable
ls -la .claude/hooks/*.py
chmod +x .claude/hooks/*.py
```

**❌ "MCP notifications not working"**
```bash
# Check MCP configuration
cat sessions/mcp/integrations.json

# Verify queue files are created
ls sessions/mcp/*.json

# Check MCP server status (if using external servers)
ps aux | grep mcp
```

### Debug Mode

Enable debugging for detailed troubleshooting:

```elisp
;; Enable UCF debugging
(setq ucf-debug t)

;; Check detailed status
M-x ucf-status

;; View debug logs
(switch-to-buffer "*Messages*")
```

### Reset UCF State

If you need to reset UCF completely:

```bash
# Reset state files
echo '{"mode": "discussion"}' > .claude/state/daic-mode.json
echo '{"task": null, "branch": null, "services": [], "updated": "'$(date +%Y-%m-%d)'"}' > .claude/state/current_task.json

# Clear MCP queues
rm sessions/mcp/*.json

# Reset personas
M-x ucf-personas-deactivate-all
```

## Advanced Configuration

### Custom Project Templates

Create custom orchestration templates in `sessions/orchestrator/project-patterns.json`:

```json
{
  "my-custom-project": {
    "name": "my-custom-project",
    "description": "Custom project template",
    "required_personas": ["architect", "custom-persona"],
    "optional_personas": ["security", "performance"],
    "complexity_modifiers": {
      "custom-feature": 2
    }
  }
}
```

### Custom Commands

Add custom commands to `sessions/prompts/command-library.json`:

```json
{
  "my-custom-command": {
    "name": "ucf-my-command",
    "description": "My custom UCF command",
    "template": "Execute custom logic for {target} with {approach}",
    "personas": ["architect"],
    "parameters": ["target", "approach"]
  }
}
```

### Workspace Customization

Customize Emacs workspace layouts:

```elisp
(defun my-custom-ucf-layout ()
  "Custom UCF workspace layout."
  (interactive)
  (delete-other-windows)
  (split-window-right)
  (split-window-below)
  ;; Custom layout logic here
  )

(setq ucf-custom-layout-function 'my-custom-ucf-layout)
```

## Next Steps

Once UCF is installed and configured:

1. **Read the User Guide** - Learn core concepts and workflows
2. **Try the Examples** - Work through example projects in `sessions/examples/`
3. **Customize Personas** - Adapt personas to your specific needs
4. **Integrate Tools** - Connect with your existing development tools
5. **Share Feedback** - Help improve UCF by reporting issues and suggestions

## Getting Help

- **Documentation**: Check `README.md` and `sessions/knowledge/`
- **Examples**: Review `sessions/examples/` for common patterns
- **Issues**: Report problems on the GitHub repository
- **Community**: Join discussions and share experiences

---

**You're ready to experience the power of the Ultimate Claude Framework! 🚀**
