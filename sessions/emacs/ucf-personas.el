;;; ucf-personas.el --- UCF Persona Management for Emacs -*- lexical-binding: t; -*-

;; Copyright (C) 2025

;; Author: Ultimate Claude Framework
;; Version: 1.0.0
;; Package-Requires: ((emacs "28.1"))
;; Keywords: claude, personas, ai

;;; Commentary:

;; Persona management functions for UCF, providing specialized cognitive
;; perspectives and command templates for different development roles.

;;; Code:

;;; Persona Definitions and Management

(defvar ucf-personas--definitions nil
  "Cached persona definitions.")

(defvar ucf-personas--active-contexts '()
  "Active persona contexts and their prompts.")

(defun ucf-personas-load-definitions ()
  "Load persona definitions from JSON configuration."
  (when-let* ((sessions-dir (ucf--get-sessions-dir))
              (personas-dir (expand-file-name "personas" sessions-dir)))
    
    (setq ucf-personas--definitions (make-hash-table :test 'equal))
    
    (dolist (persona-file (directory-files personas-dir nil "\\.json$"))
      (when-let ((persona-data (ucf--load-json-file 
                               (expand-file-name persona-file personas-dir))))
        (let ((persona-name (alist-get 'name persona-data)))
          (when persona-name
            (puthash persona-name persona-data ucf-personas--definitions)))))
    
    ucf-personas--definitions))

(defun ucf-personas-get-definition (persona-name)
  "Get definition for PERSONA-NAME."
  (unless ucf-personas--definitions
    (ucf-personas-load-definitions))
  (gethash persona-name ucf-personas--definitions))

(defun ucf-personas-list-available ()
  "List all available personas."
  (unless ucf-personas--definitions
    (ucf-personas-load-definitions))
  (hash-table-keys ucf-personas--definitions))

;;; Persona Activation and Context

(defun ucf-personas-activate-with-context (persona-name context)
  "Activate PERSONA-NAME with specific CONTEXT."
  (interactive
   (list (completing-read "Persona: " (ucf-personas-list-available) nil t)
         (read-string "Context: ")))
  
  (when-let ((persona-def (ucf-personas-get-definition persona-name)))
    (let* ((prompt-template (alist-get 'prompt_template persona-def))
           (thinking-style (alist-get 'thinking_style persona-def))
           (expertise (alist-get 'expertise persona-def))
           (full-prompt (format "%s\n\nThinking style: %s\nExpertise: %s\nContext: %s"
                               prompt-template thinking-style 
                               (string-join expertise ", ") context)))
      
      ;; Store active context
      (setf (alist-get persona-name ucf-personas--active-contexts nil nil #'string=)
            `((context . ,context)
              (prompt . ,full-prompt)
              (activated . ,(current-time))))
      
      ;; Activate in UCF
      (ucf-activate-persona persona-name)
      
      ;; Show persona context buffer
      (ucf-personas--show-context-buffer persona-name full-prompt context))))

(defun ucf-personas--show-context-buffer (persona-name prompt context)
  "Show context buffer for PERSONA-NAME with PROMPT and CONTEXT."
  (let ((buffer-name (format "*UCF Persona: %s*" (capitalize persona-name)))
        (buffer (get-buffer-create (format "*UCF Persona: %s*" (capitalize persona-name)))))
    
    (with-current-buffer buffer
      (erase-buffer)
      (insert (format "UCF Persona: %s\n" (capitalize persona-name)))
      (insert (make-string (+ 13 (length persona-name)) ?=))
      (insert "\n\n")
      
      (insert "Context: " context "\n\n")
      (insert "Active Prompt:\n")
      (insert (make-string 14 ?-) "\n")
      (insert prompt "\n\n")
      
      (insert "Commands:\n")
      (insert "---------\n")
      (when-let ((persona-def (ucf-personas-get-definition persona-name)))
        (let ((commands (alist-get 'commands persona-def)))
          (dolist (command commands)
            (insert (format "- %s\n" command)))))
      
      (insert "\nPress 'C-c C-c' to execute UCF command with this persona.\n")
      (insert "Press 'C-c C-d' to deactivate this persona.\n")
      
      (ucf-persona-context-mode)
      (local-set-key (kbd "C-c C-c") 
                     (lambda () (interactive) (ucf-personas-execute-command persona-name)))
      (local-set-key (kbd "C-c C-d") 
                     (lambda () (interactive) (ucf-personas-deactivate persona-name))))
    
    (pop-to-buffer buffer)))

(define-derived-mode ucf-persona-context-mode text-mode "UCF-Persona"
  "Major mode for UCF persona context buffers."
  (setq buffer-read-only t))

;;; Persona Command Execution

(defun ucf-personas-execute-command (persona-name)
  "Execute UCF command with PERSONA-NAME context."
  (interactive
   (list (if ucf--active-personas
             (completing-read "Execute with persona: " ucf--active-personas nil t)
           (completing-read "Activate and execute with persona: " 
                           (ucf-personas-list-available) nil t))))
  
  (when-let* ((persona-def (ucf-personas-get-definition persona-name))
              (available-commands (alist-get 'commands persona-def))
              (selected-command (completing-read 
                                (format "Execute %s command: " persona-name)
                                available-commands nil t)))
    
    ;; Load command template
    (when-let* ((sessions-dir (ucf--get-sessions-dir))
                (command-lib-file (expand-file-name "prompts/command-library.json" sessions-dir))
                (command-lib (ucf--load-json-file command-lib-file))
                (command-template (ucf-personas--find-command-template selected-command command-lib)))
      
      ;; Create execution buffer
      (ucf-personas--create-execution-buffer persona-name selected-command command-template))))

(defun ucf-personas--find-command-template (command-name command-lib)
  "Find template for COMMAND-NAME in COMMAND-LIB."
  (when command-lib
    (let ((categories (alist-get 'categories command-lib))
          (found-template nil))
      
      ;; Search through all categories
      (dolist (category categories)
        (let ((commands (alist-get 'commands (cdr category))))
          (dolist (command commands)
            (let ((cmd-data (cdr command)))
              (when (string= (alist-get 'name cmd-data) command-name)
                (setq found-template cmd-data))))))
      
      found-template)))

(defun ucf-personas--create-execution-buffer (persona-name command-name template)
  "Create execution buffer for PERSONA-NAME executing COMMAND-NAME with TEMPLATE."
  (let* ((buffer-name (format "*UCF Execute: %s-%s*" persona-name command-name))
         (buffer (get-buffer-create buffer-name)))
    
    (with-current-buffer buffer
      (erase-buffer)
      (insert (format "UCF Command Execution: %s with %s persona\n" 
                      command-name (capitalize persona-name)))
      (insert (make-string 60 ?=) "\n\n")
      
      (when template
        (insert "Command: " (alist-get 'name template) "\n")
        (insert "Description: " (alist-get 'description template) "\n")
        (insert "Template: " (alist-get 'template template) "\n\n")
        
        (insert "Parameters:\n")
        (let ((parameters (alist-get 'parameters template)))
          (dolist (param parameters)
            (insert (format "- %s: \n" param))))
        
        (insert "\nExamples:\n")
        (let ((examples (alist-get 'examples template)))
          (dolist (example examples)
            (insert (format "- %s\n" example))))
        
        (insert "\n" (make-string 40 ?-) "\n")
        (insert "Fill in the parameters above and press C-c C-c to execute.\n"))
      
      (ucf-command-execution-mode)
      (local-set-key (kbd "C-c C-c") 
                     (lambda () (interactive) 
                       (ucf-personas--execute-filled-template persona-name command-name))))
    
    (pop-to-buffer buffer)))

(define-derived-mode ucf-command-execution-mode text-mode "UCF-Exec"
  "Major mode for UCF command execution buffers.")

(defun ucf-personas--execute-filled-template (persona-name command-name)
  "Execute filled template for PERSONA-NAME and COMMAND-NAME."
  (let ((buffer-content (buffer-string)))
    ;; This would integrate with Claude Code to actually execute the command
    ;; For now, just show a confirmation
    (message "Executing %s command with %s persona..." command-name persona-name)
    
    ;; Log the execution
    (ucf-personas--log-command-execution persona-name command-name buffer-content)))

(defun ucf-personas--log-command-execution (persona-name command-name content)
  "Log execution of PERSONA-NAME COMMAND-NAME with CONTENT."
  (when-let ((sessions-dir (ucf--get-sessions-dir)))
    (let* ((log-dir (expand-file-name "logs" sessions-dir))
           (log-file (expand-file-name "persona-commands.log" log-dir)))
      
      ;; Ensure log directory exists
      (make-directory log-dir t)
      
      ;; Append to log
      (with-temp-buffer
        (insert (format "[%s] %s executed %s\n" 
                       (format-time-string "%Y-%m-%d %H:%M:%S")
                       persona-name command-name))
        (insert "Content:\n" content "\n")
        (insert (make-string 60 ?-) "\n\n")
        (append-to-file (point-min) (point-max) log-file)))))

;;; Persona Switching and Management

(defun ucf-personas-switch (new-persona &optional context)
  "Switch from current persona to NEW-PERSONA with optional CONTEXT."
  (interactive
   (list (completing-read "Switch to persona: " (ucf-personas-list-available) nil t)
         (when current-prefix-arg (read-string "Context: "))))
  
  ;; Deactivate current personas
  (dolist (persona ucf--active-personas)
    (ucf-deactivate-persona persona))
  
  ;; Activate new persona
  (if context
      (ucf-personas-activate-with-context new-persona context)
    (ucf-activate-persona new-persona))
  
  (message "Switched to %s persona" new-persona))

(defun ucf-personas-show-active ()
  "Show all active personas and their contexts."
  (interactive)
  (let ((status-buffer (get-buffer-create "*UCF Active Personas*")))
    (with-current-buffer status-buffer
      (erase-buffer)
      (insert "UCF Active Personas\n")
      (insert "===================\n\n")
      
      (if ucf--active-personas
          (dolist (persona ucf--active-personas)
            (insert (format "• %s" (capitalize persona)))
            (when-let ((context-info (alist-get persona ucf-personas--active-contexts 
                                                nil nil #'string=)))
              (insert (format " - %s" (alist-get 'context context-info))))
            (insert "\n"))
        (insert "No active personas.\n"))
      
      (insert "\nPersona Contexts:\n")
      (insert "-----------------\n")
      (dolist (context-entry ucf-personas--active-contexts)
        (let ((persona-name (car context-entry))
              (context-data (cdr context-entry)))
          (insert (format "%s: %s\n" 
                         (capitalize persona-name)
                         (alist-get 'context context-data))))))
    
    (pop-to-buffer status-buffer)))

;;; Persona Collaboration

(defun ucf-personas-collaborate (personas task-description)
  "Set up collaboration between PERSONAS for TASK-DESCRIPTION."
  (interactive
   (list (completing-read-multiple "Personas to collaborate: " 
                                   (ucf-personas-list-available))
         (read-string "Task description: ")))
  
  (let ((collab-buffer (get-buffer-create "*UCF Persona Collaboration*")))
    (with-current-buffer collab-buffer
      (erase-buffer)
      (org-mode)
      (insert "#+TITLE: UCF Persona Collaboration\n")
      (insert (format "#+DATE: %s\n" (format-time-string "%Y-%m-%d %H:%M")))
      (insert (format "#+TASK: %s\n\n" task-description))
      
      (insert "* Collaboration Overview\n")
      (insert (format "Task: %s\n" task-description))
      (insert (format "Participants: %s\n\n" (string-join personas ", ")))
      
      (insert "* Persona Assignments\n")
      (dolist (persona personas)
        (when-let ((persona-def (ucf-personas-get-definition persona)))
          (let ((expertise (alist-get 'expertise persona-def))
                (thinking-style (alist-get 'thinking_style persona-def)))
            (insert (format "** %s :persona:\n" (capitalize persona)))
            (insert (format "   - Expertise: %s\n" (string-join expertise ", ")))
            (insert (format "   - Thinking style: %s\n" thinking-style))
            (insert (format "   - TODO Assign specific responsibilities\n\n")))))
      
      (insert "* Communication Protocol\n")
      (insert "- Regular check-ins via org-mode updates\n")
      (insert "- Shared context in collaboration buffer\n")
      (insert "- Integration points clearly marked\n\n")
      
      (insert "* Work Distribution\n")
      (insert "** Phase 1: Analysis and Planning\n")
      (insert "** Phase 2: Implementation\n") 
      (insert "** Phase 3: Integration and Testing\n\n")
      
      (insert "* Progress Log\n")
      (insert (format "- [%s] Collaboration initiated\n" 
                     (format-time-string "%H:%M"))))
    
    ;; Activate all personas
    (dolist (persona personas)
      (ucf-activate-persona persona))
    
    ;; Set up workspace arrangement
    (ucf-personas--arrange-collaboration-workspace personas collab-buffer)
    
    (message "Set up collaboration between: %s" (string-join personas ", "))))

(defun ucf-personas--arrange-collaboration-workspace (personas collab-buffer)
  "Arrange workspace for PERSONAS collaboration with COLLAB-BUFFER."
  (delete-other-windows)
  (switch-to-buffer collab-buffer)
  
  ;; Create persona-specific windows
  (let ((window-count (length personas)))
    (when (> window-count 1)
      ;; Split main window
      (if (> window-count 2)
          ;; Multiple personas: use grid layout
          (progn
            (split-window-right)
            (when (> window-count 3)
              (split-window-below)
              (other-window 1)
              (split-window-below)))
        ;; Two personas: simple split
        (split-window-right))
      
      ;; Assign persona buffers to windows
      (let ((window-list (window-list)))
        (dotimes (i (min (length personas) (length window-list)))
          (let ((persona (nth i personas))
                (window (nth i window-list)))
            (select-window window)
            (when-let ((persona-buffer (get-buffer (format "*UCF-%s*" (capitalize persona)))))
              (switch-to-buffer persona-buffer))))))))

;;; Persona Analytics and Insights

(defun ucf-personas-analytics ()
  "Show analytics about persona usage and effectiveness."
  (interactive)
  (let ((analytics-buffer (get-buffer-create "*UCF Persona Analytics*")))
    (with-current-buffer analytics-buffer
      (erase-buffer)
      (insert "UCF Persona Analytics\n")
      (insert "=====================\n\n")
      
      ;; Usage statistics
      (insert "Usage Statistics:\n")
      (insert "-----------------\n")
      (when ucf-personas--active-contexts
        (dolist (context-entry ucf-personas--active-contexts)
          (let* ((persona-name (car context-entry))
                 (context-data (cdr context-entry))
                 (activated-time (alist-get 'activated context-data)))
            (insert (format "%s: Active since %s\n" 
                           (capitalize persona-name)
                           (format-time-string "%H:%M" activated-time))))))
      
      ;; Load command execution log
      (when-let* ((sessions-dir (ucf--get-sessions-dir))
                  (log-file (expand-file-name "logs/persona-commands.log" sessions-dir)))
        (when (file-exists-p log-file)
          (insert "\nRecent Command Executions:\n")
          (insert "--------------------------\n")
          (with-temp-buffer
            (insert-file-contents log-file)
            (let ((log-content (buffer-string)))
              (insert (substring log-content (max 0 (- (length log-content) 1000))))))))))
    
    (pop-to-buffer analytics-buffer)))

;;; Persona Deactivation

(defun ucf-personas-deactivate (persona-name)
  "Deactivate PERSONA-NAME and clean up its context."
  (interactive
   (list (if ucf--active-personas
             (completing-read "Deactivate persona: " ucf--active-personas nil t)
           (message "No active personas to deactivate"))))
  
  (when persona-name
    ;; Remove from active contexts
    (setq ucf-personas--active-contexts 
          (assoc-delete persona-name ucf-personas--active-contexts #'string=))
    
    ;; Deactivate in UCF
    (ucf-deactivate-persona persona-name)
    
    ;; Close persona buffers
    (let ((persona-buffer-name (format "*UCF Persona: %s*" (capitalize persona-name))))
      (when-let ((buffer (get-buffer persona-buffer-name)))
        (kill-buffer buffer)))
    
    (message "Deactivated persona: %s" persona-name)))

(defun ucf-personas-deactivate-all ()
  "Deactivate all personas."
  (interactive)
  (dolist (persona ucf--active-personas)
    (ucf-personas-deactivate persona))
  (message "Deactivated all personas"))

;;; Persona Presets and Quick Actions

(defun ucf-personas-quick-architect ()
  "Quickly activate architect persona for system design."
  (interactive)
  (ucf-personas-activate-with-context "architect" "System design and architecture"))

(defun ucf-personas-quick-debug ()
  "Quickly activate backend persona for debugging."
  (interactive)
  (ucf-personas-activate-with-context "backend" "Debugging and troubleshooting"))

(defun ucf-personas-quick-review ()
  "Quickly activate qa persona for code review."
  (interactive)
  (ucf-personas-activate-with-context "qa" "Code review and quality assurance"))

(defun ucf-personas-quick-security ()
  "Quickly activate security persona for security review."
  (interactive)
  (ucf-personas-activate-with-context "security" "Security analysis and review"))

;;; Integration with UCF Core

(defun ucf-personas-integrate-with-task (task-name)
  "Integrate persona context with TASK-NAME."
  (when-let* ((sessions-dir (ucf--get-sessions-dir))
              (task-file (expand-file-name (format "tasks/%s.md" task-name) sessions-dir))
              (task-info (ucf-tasks--parse-task-file task-file)))
    
    (let ((task-persona (alist-get 'ucf_persona task-info)))
      (when (and task-persona (not (string= task-persona "none")))
        (ucf-personas-activate-with-context 
         task-persona 
         (format "Working on task: %s" task-name))))))

(provide 'ucf-personas)

;;; ucf-personas.el ends here