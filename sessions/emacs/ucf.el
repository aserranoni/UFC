;;; ucf.el --- Ultimate Claude Framework for Emacs -*- lexical-binding: t; -*-

;; Copyright (C) 2025

;; Author: Ultimate Claude Framework
;; Version: 1.0.0
;; Package-Requires: ((emacs "28.1") (org "9.0") (magit "3.0"))
;; Keywords: claude, ai, productivity, orchestration
;; Homepage: https://github.com/your-org/ultimate-claude-framework

;;; Commentary:

;; Ultimate Claude Framework (UCF) provides Emacs-based orchestration
;; for multi-agent Claude Code workflows, combining the best of
;; SuperClaudeCode, cc-sessions, and tmux-orchestrator within Emacs.
;;
;; Key features:
;; - Emacs-based multi-agent orchestration (replaces tmux)
;; - 9 cognitive personas with specialized capabilities
;; - Git worktree management integration
;; - org-mode task coordination
;; - MCP service integration (WhatsApp, org-roam, browser)
;; - 22 specialized UCF commands

;;; Code:

(require 'org)
(require 'org-agenda)
(require 'json)
(require 'magit nil t)

;;; Customization Groups

(defgroup ucf nil
  "Ultimate Claude Framework for Emacs."
  :group 'tools
  :prefix "ucf-")

(defcustom ucf-sessions-dir nil
  "Directory containing UCF sessions and configuration.
If nil, will be auto-detected from project structure."
  :type '(choice (const :tag "Auto-detect" nil)
                 (directory :tag "Custom directory"))
  :group 'ucf)

(defcustom ucf-default-persona "architect"
  "Default persona for UCF operations."
  :type '(choice (const "architect")
                 (const "frontend") 
                 (const "backend")
                 (const "security")
                 (const "performance")
                 (const "qa")
                 (const "devops")
                 (const "research")
                 (const "mentor"))
  :group 'ucf)

(defcustom ucf-orchestration-layout 'horizontal
  "Default layout for orchestration buffers."
  :type '(choice (const horizontal)
                 (const vertical)
                 (const tabs))
  :group 'ucf)

(defcustom ucf-auto-notify-completion t
  "Automatically notify via MCP when tasks complete."
  :type 'boolean
  :group 'ucf)

;;; Variables

(defvar ucf--current-task nil
  "Current UCF task being worked on.")

(defvar ucf--active-personas '()
  "List of currently active personas.")

(defvar ucf--orchestration-buffers '()
  "Alist of (persona . buffer) for orchestration.")

(defvar ucf--project-root nil
  "Root directory of current UCF project.")

;;; Utility Functions

(defun ucf--find-project-root ()
  "Find the UCF project root by looking for .claude directory."
  (or ucf--project-root
      (setq ucf--project-root
            (locate-dominating-file default-directory ".claude"))))

(defun ucf--get-sessions-dir ()
  "Get the UCF sessions directory."
  (or ucf-sessions-dir
      (when-let ((root (ucf--find-project-root)))
        (expand-file-name "sessions" root))))

(defun ucf--load-json-file (filepath)
  "Load and parse JSON file at FILEPATH."
  (when (file-exists-p filepath)
    (with-temp-buffer
      (insert-file-contents filepath)
      (json-parse-buffer :object-type 'alist :array-type 'list))))

(defun ucf--save-json-file (filepath data)
  "Save DATA as JSON to FILEPATH."
  (with-temp-file filepath
    (insert (json-encode data))))

(defun ucf--get-current-task ()
  "Get current task from state file."
  (when-let* ((root (ucf--find-project-root))
              (state-file (expand-file-name ".claude/state/current_task.json" root)))
    (ucf--load-json-file state-file)))

;;; Persona Management

(defun ucf-activate-persona (persona)
  "Activate PERSONA for current work session."
  (interactive
   (list (completing-read "Persona: "
                          '("architect" "frontend" "backend" "security" 
                            "performance" "qa" "devops" "research" "mentor")
                          nil t nil nil ucf-default-persona)))
  (unless (member persona ucf--active-personas)
    (push persona ucf--active-personas))
  (message "Activated persona: %s" persona)
  (ucf--update-mode-line))

(defun ucf-deactivate-persona (persona)
  "Deactivate PERSONA."
  (interactive
   (list (completing-read "Deactivate persona: " ucf--active-personas nil t)))
  (setq ucf--active-personas (delete persona ucf--active-personas))
  (ucf--cleanup-persona-buffer persona)
  (message "Deactivated persona: %s" persona)
  (ucf--update-mode-line))

(defun ucf--update-mode-line ()
  "Update mode line with active personas."
  (setq-default mode-line-format
                (append mode-line-format
                        (when ucf--active-personas
                          `((:eval (format " [UCF:%s]" 
                                           (string-join ucf--active-personas ","))))))))

;;; Orchestration System (Emacs-based, replacing tmux)

(defun ucf-orchestrate-project (project-type &optional team-size)
  "Start Emacs-based orchestration for PROJECT-TYPE with optional TEAM-SIZE."
  (interactive
   (list (completing-read "Project type: "
                          '("web-application" "api-service" "frontend-app" "infrastructure")
                          nil t)
         (when current-prefix-arg
           (read-number "Team size (default auto): "))))
  
  (let* ((team (ucf--compose-team project-type team-size))
         (orchestration-buffers '()))
    
    ;; Create orchestration workspace
    (ucf--setup-orchestration-workspace team project-type)
    
    ;; Notify about team assembly
    (when ucf-auto-notify-completion
      (ucf--notify-mcp "team_assembled" 
                       (format "Assembled %s team: %s" project-type (string-join team ", "))))
    
    (message "Orchestrated %s project with team: %s" project-type (string-join team ", "))))

(defun ucf--compose-team (project-type &optional team-size)
  "Compose optimal team for PROJECT-TYPE with optional TEAM-SIZE."
  (let ((base-teams '((web-application . ("architect" "frontend" "backend" "qa"))
                      (api-service . ("architect" "backend" "security" "qa"))
                      (frontend-app . ("architect" "frontend" "performance" "qa"))
                      (infrastructure . ("architect" "devops" "security")))))
    (or (alist-get (intern project-type) base-teams)
        '("architect" "frontend" "backend"))))

(defun ucf--setup-orchestration-workspace (team project-type)
  "Set up Emacs workspace for TEAM orchestration of PROJECT-TYPE."
  ;; Clear existing orchestration
  (ucf--cleanup-orchestration)
  
  ;; Create main orchestration buffer
  (let ((orchestrator-buffer (get-buffer-create "*UCF-Orchestrator*")))
    (with-current-buffer orchestrator-buffer
      (erase-buffer)
      (org-mode)
      (insert (format "#+TITLE: UCF Orchestration - %s\n" project-type))
      (insert (format "#+DATE: %s\n\n" (format-time-string "%Y-%m-%d %H:%M")))
      
      ;; Team overview
      (insert "* Team Overview\n")
      (dolist (persona team)
        (insert (format "** %s :persona:\n" (capitalize persona))
                (format "   - Status: Active\n")
                (format "   - Buffer: [[*%s Workspace][%s-workspace]]\n\n" 
                        (capitalize persona) persona)))
      
      ;; Task coordination
      (insert "* Task Coordination\n")
      (insert "** TODO Set up project structure :architecture:\n")
      (insert "** TODO Implement core features :development:\n") 
      (insert "** TODO Testing and QA :testing:\n")
      (insert "** TODO Deployment preparation :deployment:\n\n")
      
      ;; Communication log
      (insert "* Communication Log\n")
      (insert (format "*** %s Team assembled\n" (format-time-string "%H:%M")))
      (insert (format "    Team: %s\n" (string-join team ", "))))
    
    (switch-to-buffer orchestrator-buffer)
    (push `("orchestrator" . ,orchestrator-buffer) ucf--orchestration-buffers))
  
  ;; Create persona workspaces
  (dolist (persona team)
    (ucf--create-persona-workspace persona project-type))
  
  ;; Arrange windows
  (ucf--arrange-orchestration-windows))

(defun ucf--create-persona-workspace (persona project-type)
  "Create workspace buffer for PERSONA working on PROJECT-TYPE."
  (let* ((buffer-name (format "*UCF-%s*" (capitalize persona)))
         (buffer (get-buffer-create buffer-name)))
    (with-current-buffer buffer
      (erase-buffer)
      (org-mode)
      (insert (format "#+TITLE: %s Workspace - %s\n" (capitalize persona) project-type))
      (insert (format "#+PERSONA: %s\n\n" persona))
      
      ;; Persona-specific sections
      (pcase persona
        ("architect"
         (insert "* System Design\n** TODO Architecture overview\n** TODO Component design\n\n")
         (insert "* Technical Decisions\n\n")
         (insert "* Integration Points\n\n"))
        ("frontend"
         (insert "* UI/UX Implementation\n** TODO Component structure\n** TODO Styling system\n\n")
         (insert "* User Experience\n\n")
         (insert "* Performance Considerations\n\n"))
        ("backend"
         (insert "* API Development\n** TODO Endpoint design\n** TODO Data models\n\n")
         (insert "* Database Design\n\n")
         (insert "* Performance & Security\n\n"))
        ("qa"
         (insert "* Test Strategy\n** TODO Test plan\n** TODO Test cases\n\n")
         (insert "* Quality Gates\n\n")
         (insert "* Bug Reports\n\n"))
        (_ 
         (insert (format "* %s Tasks\n** TODO Review assignments\n\n" (capitalize persona)))
         (insert "* Notes\n\n")
         (insert "* Progress Log\n\n")))
      
      ;; Common sections for all personas
      (insert "* Communication\n")
      (insert "** Coordination with team\n")
      (insert "** Questions for other personas\n\n")
      
      (insert "* Work Log\n")
      (insert (format "*** %s Started %s workspace\n" 
                      (format-time-string "%H:%M") persona)))
    
    (push `(,persona . ,buffer) ucf--orchestration-buffers)
    (ucf-activate-persona persona)))

(defun ucf--arrange-orchestration-windows ()
  "Arrange orchestration windows according to layout preference."
  (delete-other-windows)
  (pcase ucf-orchestration-layout
    ('horizontal (ucf--arrange-horizontal))
    ('vertical (ucf--arrange-vertical))  
    ('tabs (ucf--arrange-tabs))))

(defun ucf--arrange-horizontal ()
  "Arrange orchestration buffers horizontally."
  (let ((buffers (mapcar #'cdr ucf--orchestration-buffers))
        (window-count (length ucf--orchestration-buffers)))
    (switch-to-buffer (car buffers))
    (dolist (buffer (cdr buffers))
      (split-window-right)
      (other-window 1)
      (switch-to-buffer buffer))
    (balance-windows)))

(defun ucf--arrange-vertical ()
  "Arrange orchestration buffers vertically."
  (let ((buffers (mapcar #'cdr ucf--orchestration-buffers)))
    (switch-to-buffer (car buffers))
    (dolist (buffer (cdr buffers))
      (split-window-below)
      (other-window 1)
      (switch-to-buffer buffer))
    (balance-windows)))

(defun ucf--arrange-tabs ()
  "Arrange orchestration buffers as tabs."
  (when (fboundp 'tab-bar-mode)
    (tab-bar-mode 1)
    (dolist (buffer-entry ucf--orchestration-buffers)
      (let ((persona (car buffer-entry))
            (buffer (cdr buffer-entry)))
        (tab-new)
        (tab-rename (format "UCF-%s" (capitalize persona)))
        (switch-to-buffer buffer)))))

;;; Task Management

(defun ucf-create-task (task-name priority task-type &optional persona)
  "Create new UCF task with TASK-NAME, PRIORITY, TASK-TYPE, and optional PERSONA."
  (interactive
   (list (read-string "Task name: ")
         (completing-read "Priority: " '("h-" "m-" "l-" "?-") nil t)
         (completing-read "Task type: " 
                          '("implement-" "fix-" "refactor-" "research-" 
                            "experiment-" "migrate-" "test-" "docs-") nil t)
         (completing-read "Persona (optional): "
                          '("architect" "frontend" "backend" "security" 
                            "performance" "qa" "devops" "research" "mentor")
                          nil nil)))
  
  (when-let ((sessions-dir (ucf--get-sessions-dir)))
    (let* ((task-filename (format "%s%s%s.md" priority task-type task-name))
           (task-path (expand-file-name (concat "tasks/" task-filename) sessions-dir))
           (task-content (ucf--generate-task-content task-name priority task-type persona)))
      
      ;; Ensure tasks directory exists
      (make-directory (file-name-directory task-path) t)
      
      ;; Create task file
      (with-temp-file task-path
        (insert task-content))
      
      ;; Update current task state
      (ucf--update-current-task (file-name-sans-extension task-filename))
      
      ;; Open task file
      (find-file task-path)
      
      ;; Activate persona if specified
      (when (and persona (not (string-empty-p persona)))
        (ucf-activate-persona persona))
      
      (message "Created UCF task: %s" task-filename))))

(defun ucf--generate-task-content (task-name priority task-type persona)
  "Generate task file content for TASK-NAME with PRIORITY, TASK-TYPE, and PERSONA."
  (let ((branch-name (format "feature/%s%s" task-type task-name)))
    (format "---
task: %s%s%s
branch: %s
status: pending
created: %s
modules: []
ucf_persona: %s
ucf_orchestration: enabled
---

# %s

## Problem/Goal
%s implementation with UCF framework.

## Success Criteria
- [ ] Core functionality implemented
- [ ] Tests passing
- [ ] Documentation updated
- [ ] Code review completed

## UCF Configuration
- **Primary Persona**: %s
- **Orchestration**: Emacs-based
- **MCP Integration**: Enabled

## Context Files
<!-- Will be populated by context-gathering agent -->

## User Notes
<!-- Task-specific requirements and notes -->

## Work Log
- [%s] Task created with UCF framework
"
            priority task-type task-name
            branch-name
            (format-time-string "%Y-%m-%d")
            (or persona "none")
            (capitalize (replace-regexp-in-string "-$" "" task-type))
            (capitalize (replace-regexp-in-string "-$" "" task-type))
            (or persona "General")
            (format-time-string "%Y-%m-%d"))))

(defun ucf--update-current-task (task-name)
  "Update current task state with TASK-NAME."
  (when-let* ((root (ucf--find-project-root))
              (state-file (expand-file-name ".claude/state/current_task.json" root)))
    (let ((state-data `((task . ,task-name)
                        (branch . ,(format "feature/%s" 
                                           (replace-regexp-in-string "^[hml?]-" "" task-name)))
                        (services . [])
                        (updated . ,(format-time-string "%Y-%m-%d"))
                        (ucf_enabled . t))))
      (ucf--save-json-file state-file state-data))))

;;; MCP Integration

(defun ucf--notify-mcp (event-type message &optional context)
  "Send notification to MCP services with EVENT-TYPE, MESSAGE, and optional CONTEXT."
  (when-let ((sessions-dir (ucf--get-sessions-dir)))
    (let* ((mcp-dir (expand-file-name "mcp" sessions-dir))
           (notification `((event_type . ,event-type)
                          (message . ,message)
                          (context . ,(or context (make-hash-table)))
                          (timestamp . ,(format-time-string "%Y-%m-%dT%H:%M:%S"))
                          (source . "ucf-emacs"))))
      
      ;; Ensure MCP directory exists
      (make-directory mcp-dir t)
      
      ;; Queue for WhatsApp if auto-notify enabled
      (when ucf-auto-notify-completion
        (let ((whatsapp-file (expand-file-name "whatsapp_queue.json" mcp-dir)))
          (ucf--append-to-json-queue whatsapp-file notification)))
      
      ;; Always capture to org-roam
      (let ((org-roam-file (expand-file-name "org_roam_captures.json" mcp-dir)))
        (ucf--append-to-json-queue org-roam-file notification)))))

(defun ucf--append-to-json-queue (filepath notification)
  "Append NOTIFICATION to JSON queue at FILEPATH."
  (let ((queue (if (file-exists-p filepath)
                   (ucf--load-json-file filepath)
                 '())))
    (push notification queue)
    (ucf--save-json-file filepath queue)))

;;; Git Worktree Integration

(defun ucf-setup-worktree-for-task (&optional task-name)
  "Set up git worktree for TASK-NAME or current task."
  (interactive)
  (let* ((current-task (or task-name (alist-get 'task (ucf--get-current-task))))
         (branch-name (format "feature/%s" 
                             (replace-regexp-in-string "^[hml?]-" "" current-task)))
         (worktree-path (format "../%s-wt-%s" 
                               (file-name-nondirectory (ucf--find-project-root))
                               current-task)))
    
    (if current-task
        (progn
          (shell-command (format "git worktree add -b %s %s" branch-name worktree-path))
          (message "Created worktree for %s at %s" current-task worktree-path))
      (message "No current task found"))))

;;; Commands and Keybindings

(defun ucf-command (command-name &rest args)
  "Execute UCF COMMAND-NAME with ARGS."
  (interactive
   (let* ((command-lib-file (expand-file-name "prompts/command-library.json" 
                                             (ucf--get-sessions-dir)))
          (command-lib (when (file-exists-p command-lib-file)
                        (ucf--load-json-file command-lib-file)))
          (available-commands (ucf--extract-command-names command-lib)))
     (list (completing-read "UCF Command: " available-commands nil t))))
  
  (message "Executing UCF command: %s" command-name)
  ;; Implementation would integrate with Claude Code to execute the command
  ;; For now, just show the command template
  (ucf--show-command-template command-name))

(defun ucf--extract-command-names (command-lib)
  "Extract command names from COMMAND-LIB structure."
  (let ((commands '()))
    (when command-lib
      (dolist (category (alist-get 'categories command-lib))
        (dolist (command (alist-get 'commands (cdr category)))
          (push (alist-get 'name (cdr command)) commands))))
    (nreverse commands)))

(defun ucf--show-command-template (command-name)
  "Show template for COMMAND-NAME in a dedicated buffer."
  (let* ((buffer (get-buffer-create "*UCF Command Template*"))
         (command-lib-file (expand-file-name "prompts/command-library.json" 
                                            (ucf--get-sessions-dir)))
         (command-lib (ucf--load-json-file command-lib-file))
         (template (ucf--find-command-template command-name command-lib)))
    
    (with-current-buffer buffer
      (erase-buffer)
      (insert (format "UCF Command: %s\n\n" command-name))
      (when template
        (insert "Template:\n")
        (insert template)
        (insert "\n\nPress C-c C-c to execute this command."))
      (ucf-command-mode))
    
    (pop-to-buffer buffer)))

;;; UCF Command Mode

(define-derived-mode ucf-command-mode text-mode "UCF-Cmd"
  "Major mode for UCF command templates."
  (local-set-key (kbd "C-c C-c") 'ucf-execute-command-template))

(defun ucf-execute-command-template ()
  "Execute the current UCF command template."
  (interactive)
  (message "Executing UCF command template...")
  ;; Would integrate with Claude Code here
  )

;;; Key Bindings

(defvar ucf-mode-map
  (let ((map (make-sparse-keymap)))
    (define-key map (kbd "C-c c t") 'ucf-create-task)
    (define-key map (kbd "C-c c o") 'ucf-orchestrate-project)
    (define-key map (kbd "C-c c p") 'ucf-activate-persona)
    (define-key map (kbd "C-c c P") 'ucf-deactivate-persona)
    (define-key map (kbd "C-c c w") 'ucf-setup-worktree-for-task)
    (define-key map (kbd "C-c c x") 'ucf-command)
    (define-key map (kbd "C-c c s") 'ucf-status)
    map)
  "Keymap for UCF minor mode.")

;;; Minor Mode

(define-minor-mode ucf-mode
  "Ultimate Claude Framework integration for Emacs."
  :lighter " UCF"
  :keymap ucf-mode-map
  :global t
  (if ucf-mode
      (progn
        (ucf--initialize)
        (message "UCF mode enabled"))
    (ucf--cleanup)
    (message "UCF mode disabled")))

(defun ucf--initialize ()
  "Initialize UCF mode."
  (setq ucf--project-root (ucf--find-project-root))
  (when ucf--project-root
    (setq ucf--current-task (ucf--get-current-task))
    (ucf--update-mode-line)))

(defun ucf--cleanup ()
  "Clean up UCF mode."
  (ucf--cleanup-orchestration)
  (setq ucf--active-personas '())
  (ucf--update-mode-line))

(defun ucf--cleanup-orchestration ()
  "Clean up orchestration buffers."
  (dolist (buffer-entry ucf--orchestration-buffers)
    (when-let ((buffer (cdr buffer-entry)))
      (when (buffer-live-p buffer)
        (kill-buffer buffer))))
  (setq ucf--orchestration-buffers '()))

(defun ucf--cleanup-persona-buffer (persona)
  "Clean up buffer for PERSONA."
  (when-let ((buffer (alist-get persona ucf--orchestration-buffers)))
    (when (buffer-live-p buffer)
      (kill-buffer buffer))
    (setq ucf--orchestration-buffers
          (assoc-delete persona ucf--orchestration-buffers))))

;;; Status and Information

(defun ucf-status ()
  "Show UCF framework status."
  (interactive)
  (let ((status-buffer (get-buffer-create "*UCF Status*")))
    (with-current-buffer status-buffer
      (erase-buffer)
      (insert "UCF Framework Status\n")
      (insert "=====================\n\n")
      
      (insert (format "Project Root: %s\n" (or ucf--project-root "Not found")))
      (insert (format "Sessions Dir: %s\n" (or (ucf--get-sessions-dir) "Not found")))
      (insert (format "Current Task: %s\n" (or (alist-get 'task ucf--current-task) "None")))
      (insert (format "Active Personas: %s\n" 
                      (if ucf--active-personas
                          (string-join ucf--active-personas ", ")
                        "None")))
      (insert (format "Orchestration Buffers: %d\n" (length ucf--orchestration-buffers)))
      (insert (format "Auto-notify: %s\n\n" (if ucf-auto-notify-completion "Enabled" "Disabled")))
      
      (when ucf--orchestration-buffers
        (insert "Active Orchestration:\n")
        (dolist (buffer-entry ucf--orchestration-buffers)
          (insert (format "  - %s: %s\n" 
                          (capitalize (car buffer-entry))
                          (buffer-name (cdr buffer-entry)))))))
    
    (pop-to-buffer status-buffer)))

;;; Utility Functions for Command Integration

(defun ucf--find-command-template (command-name command-lib)
  "Find template for COMMAND-NAME in COMMAND-LIB."
  ;; Simplified implementation - would need full JSON parsing
  "Template lookup not yet implemented")

(provide 'ucf)

;;; ucf.el ends here