;;; ucf-tasks.el --- UCF Task Management for Emacs -*- lexical-binding: t; -*-

;; Copyright (C) 2025

;; Author: Ultimate Claude Framework
;; Version: 1.0.0
;; Package-Requires: ((emacs "28.1") (org "9.0"))
;; Keywords: claude, tasks, productivity

;;; Commentary:

;; Task management functions for UCF, providing Emacs integration
;; with the cc-sessions task system and UCF enhancements.

;;; Code:

(require 'org)
(require 'org-agenda)

;;; Task Creation and Management

(defun ucf-tasks-list ()
  "List all available UCF tasks."
  (interactive)
  (when-let* ((sessions-dir (ucf--get-sessions-dir))
              (tasks-dir (expand-file-name "tasks" sessions-dir)))
    (if (file-directory-p tasks-dir)
        (let ((task-files (directory-files tasks-dir nil "\\.md$"))
              (task-buffer (get-buffer-create "*UCF Tasks*")))
          
          (with-current-buffer task-buffer
            (erase-buffer)
            (org-mode)
            (insert "#+TITLE: UCF Tasks\n")
            (insert "#+STARTUP: overview\n\n")
            
            ;; Group tasks by priority
            (let ((high-tasks '())
                  (medium-tasks '())
                  (low-tasks '())
                  (investigate-tasks '()))
              
              (dolist (task-file task-files)
                (unless (string= task-file "TEMPLATE.md")
                  (let ((task-info (ucf-tasks--parse-task-file 
                                   (expand-file-name task-file tasks-dir))))
                    (when task-info
                      (pcase (alist-get 'priority task-info)
                        ("h-" (push task-info high-tasks))
                        ("m-" (push task-info medium-tasks))
                        ("l-" (push task-info low-tasks))
                        ("?-" (push task-info investigate-tasks)))))))
              
              ;; Display tasks by priority
              (ucf-tasks--insert-task-section "High Priority" high-tasks)
              (ucf-tasks--insert-task-section "Medium Priority" medium-tasks)
              (ucf-tasks--insert-task-section "Low Priority" low-tasks)
              (ucf-tasks--insert-task-section "Investigate" investigate-tasks)))
          
          (pop-to-buffer task-buffer))
      (message "Tasks directory not found: %s" tasks-dir))))

(defun ucf-tasks--parse-task-file (filepath)
  "Parse task file at FILEPATH and extract metadata."
  (when (file-exists-p filepath)
    (with-temp-buffer
      (insert-file-contents filepath)
      (goto-char (point-min))
      (when (looking-at "^---$")
        (let ((frontmatter-end (save-excursion
                                (forward-line 1)
                                (re-search-forward "^---$" nil t))))
          (when frontmatter-end
            (let ((frontmatter (buffer-substring-no-properties 
                               (line-beginning-position 2)
                               (line-beginning-position 0))))
              (ucf-tasks--parse-frontmatter frontmatter filepath))))))))

(defun ucf-tasks--parse-frontmatter (frontmatter filepath)
  "Parse FRONTMATTER text and return task metadata with FILEPATH."
  (let ((task-info `((filepath . ,filepath)))
        (lines (split-string frontmatter "\n" t)))
    (dolist (line lines)
      (when (string-match "^\\([^:]+\\):\\s-*\\(.+\\)$" line)
        (let ((key (intern (match-string 1 line)))
              (value (string-trim (match-string 2 line))))
          (push (cons key value) task-info))))
    
    ;; Extract priority from task name
    (when-let ((task-name (alist-get 'task task-info)))
      (when (string-match "^\\([hml?]-\\)" task-name)
        (push (cons 'priority (match-string 1 task-name)) task-info)))
    
    task-info))

(defun ucf-tasks--insert-task-section (section-title tasks)
  "Insert SECTION-TITLE with TASKS list in current buffer."
  (when tasks
    (insert (format "* %s\n" section-title))
    (dolist (task (sort tasks (lambda (a b) 
                               (string< (alist-get 'task a) (alist-get 'task b)))))
      (let* ((task-name (alist-get 'task task))
             (status (alist-get 'status task))
             (created (alist-get 'created task))
             (persona (alist-get 'ucf_persona task))
             (filepath (alist-get 'filepath task))
             (status-indicator (pcase status
                               ("completed" "✓")
                               ("in-progress" "⚠")
                               ("blocked" "✗")
                               (_ "○"))))
        (insert (format "** %s %s" status-indicator task-name))
        (when persona
          (insert (format " :%s:" persona)))
        (insert "\n")
        (insert (format "   :PROPERTIES:\n"))
        (insert (format "   :STATUS: %s\n" (or status "pending")))
        (insert (format "   :CREATED: %s\n" (or created "unknown")))
        (insert (format "   :FILE: [[file:%s][%s]]\n" filepath (file-name-nondirectory filepath)))
        (when persona
          (insert (format "   :PERSONA: %s\n" persona)))
        (insert (format "   :END:\n\n"))))
    (insert "\n")))

;;; Task Switching and Navigation

(defun ucf-switch-to-task ()
  "Switch to a different UCF task."
  (interactive)
  (when-let* ((sessions-dir (ucf--get-sessions-dir))
              (tasks-dir (expand-file-name "tasks" sessions-dir)))
    (if (file-directory-p tasks-dir)
        (let* ((task-files (seq-filter 
                           (lambda (f) (and (string-suffix-p ".md" f)
                                           (not (string= f "TEMPLATE.md"))))
                           (directory-files tasks-dir)))
               (task-names (mapcar (lambda (f) (file-name-sans-extension f)) task-files))
               (selected-task (completing-read "Switch to task: " task-names nil t)))
          
          (when selected-task
            ;; Update current task state
            (ucf--update-current-task selected-task)
            
            ;; Open task file
            (let ((task-file (expand-file-name (concat selected-task ".md") tasks-dir)))
              (find-file task-file))
            
            ;; Extract and activate persona if specified
            (let* ((task-info (ucf-tasks--parse-task-file 
                              (expand-file-name (concat selected-task ".md") tasks-dir)))
                   (persona (alist-get 'ucf_persona task-info)))
              (when (and persona (not (string= persona "none")))
                (ucf-activate-persona persona)))
            
            (message "Switched to task: %s" selected-task)))
      (message "Tasks directory not found"))))

;;; Task Status Management

(defun ucf-update-task-status (new-status)
  "Update current task status to NEW-STATUS."
  (interactive 
   (list (completing-read "New status: " 
                         '("pending" "in-progress" "completed" "blocked") nil t)))
  
  (when-let* ((current-task (alist-get 'task (ucf--get-current-task)))
              (sessions-dir (ucf--get-sessions-dir))
              (task-file (expand-file-name (format "tasks/%s.md" current-task) sessions-dir)))
    
    (if (file-exists-p task-file)
        (progn
          (with-temp-file task-file
            (insert-file-contents task-file)
            (goto-char (point-min))
            (when (re-search-forward "^status:\\s-*\\(.+\\)$" nil t)
              (replace-match (format "status: %s" new-status) nil nil)))
          
          ;; Add work log entry
          (ucf-add-work-log-entry (format "Status changed to: %s" new-status))
          
          ;; Notify via MCP if completed
          (when (string= new-status "completed")
            (ucf--notify-mcp "task_completed" 
                            (format "Task %s completed" current-task)
                            `((task . ,current-task) (status . ,new-status))))
          
          (message "Updated task %s status to: %s" current-task new-status))
      (message "Task file not found: %s" task-file))))

(defun ucf-add-work-log-entry (entry)
  "Add ENTRY to current task's work log."
  (interactive "sWork log entry: ")
  
  (when-let* ((current-task (alist-get 'task (ucf--get-current-task)))
              (sessions-dir (ucf--get-sessions-dir))
              (task-file (expand-file-name (format "tasks/%s.md" current-task) sessions-dir)))
    
    (if (file-exists-p task-file)
        (progn
          (with-temp-file task-file
            (insert-file-contents task-file)
            (goto-char (point-max))
            
            ;; Find or create Work Log section
            (if (re-search-backward "^## Work Log" nil t)
                (progn
                  (goto-char (point-max))
                  (unless (looking-at "^$")
                    (insert "\n")))
              ;; Add Work Log section if not found
              (goto-char (point-max))
              (insert "\n## Work Log\n"))
            
            ;; Add new entry
            (insert (format "- [%s] %s\n" 
                           (format-time-string "%Y-%m-%d %H:%M")
                           entry)))
          
          (message "Added work log entry to %s" current-task))
      (message "Task file not found: %s" task-file))))

;;; Task Templates and Creation Helpers

(defun ucf-create-task-from-template (template-name task-name)
  "Create new task from TEMPLATE-NAME with TASK-NAME."
  (interactive
   (list (completing-read "Template: " 
                         '("feature" "bugfix" "research" "experiment" "documentation") nil t)
         (read-string "Task name: ")))
  
  (let* ((priority (completing-read "Priority: " '("h-" "m-" "l-" "?-") nil t))
         (task-type (ucf-tasks--get-task-type-for-template template-name))
         (persona (ucf-tasks--get-default-persona-for-template template-name)))
    
    (ucf-create-task task-name priority task-type persona)))

(defun ucf-tasks--get-task-type-for-template (template-name)
  "Get appropriate task type for TEMPLATE-NAME."
  (pcase template-name
    ("feature" "implement-")
    ("bugfix" "fix-")
    ("research" "research-")
    ("experiment" "experiment-")
    ("documentation" "docs-")
    (_ "implement-")))

(defun ucf-tasks--get-default-persona-for-template (template-name)
  "Get default persona for TEMPLATE-NAME."
  (pcase template-name
    ("feature" "architect")
    ("bugfix" "backend")
    ("research" "research")
    ("experiment" "research")
    ("documentation" "mentor")
    (_ "architect")))

;;; Task Analytics and Reporting

(defun ucf-task-analytics ()
  "Show task analytics and statistics."
  (interactive)
  (when-let* ((sessions-dir (ucf--get-sessions-dir))
              (tasks-dir (expand-file-name "tasks" sessions-dir)))
    
    (let ((analytics-buffer (get-buffer-create "*UCF Task Analytics*"))
          (task-stats (ucf-tasks--gather-task-statistics tasks-dir)))
      
      (with-current-buffer analytics-buffer
        (erase-buffer)
        (org-mode)
        (insert "#+TITLE: UCF Task Analytics\n")
        (insert "#+DATE: " (format-time-string "%Y-%m-%d") "\n\n")
        
        ;; Overall statistics
        (insert "* Overall Statistics\n")
        (insert (format "- Total tasks: %d\n" (alist-get 'total task-stats)))
        (insert (format "- Completed: %d (%.1f%%)\n" 
                        (alist-get 'completed task-stats)
                        (* 100.0 (/ (float (alist-get 'completed task-stats))
                                   (alist-get 'total task-stats)))))
        (insert (format "- In progress: %d\n" (alist-get 'in-progress task-stats)))
        (insert (format "- Pending: %d\n" (alist-get 'pending task-stats)))
        (insert (format "- Blocked: %d\n\n" (alist-get 'blocked task-stats)))
        
        ;; Priority breakdown
        (insert "* Priority Breakdown\n")
        (let ((priority-stats (alist-get 'by-priority task-stats)))
          (dolist (priority '("h-" "m-" "l-" "?-"))
            (let ((count (or (alist-get priority priority-stats) 0)))
              (insert (format "- %s: %d tasks\n" 
                             (pcase priority
                               ("h-" "High")
                               ("m-" "Medium") 
                               ("l-" "Low")
                               ("?-" "Investigate"))
                             count)))))
        (insert "\n")
        
        ;; Persona usage
        (insert "* Persona Usage\n")
        (let ((persona-stats (alist-get 'by-persona task-stats)))
          (dolist (persona-entry (sort persona-stats 
                                      (lambda (a b) (> (cdr a) (cdr b)))))
            (insert (format "- %s: %d tasks\n" 
                           (capitalize (car persona-entry))
                           (cdr persona-entry))))))
      
      (pop-to-buffer analytics-buffer))))

(defun ucf-tasks--gather-task-statistics (tasks-dir)
  "Gather task statistics from TASKS-DIR."
  (let ((total 0)
        (completed 0)
        (in-progress 0)
        (pending 0)
        (blocked 0)
        (by-priority (make-hash-table :test 'equal))
        (by-persona (make-hash-table :test 'equal)))
    
    (when (file-directory-p tasks-dir)
      (dolist (task-file (directory-files tasks-dir nil "\\.md$"))
        (unless (string= task-file "TEMPLATE.md")
          (let ((task-info (ucf-tasks--parse-task-file 
                           (expand-file-name task-file tasks-dir))))
            (when task-info
              (setq total (1+ total))
              
              ;; Status counts
              (let ((status (or (alist-get 'status task-info) "pending")))
                (pcase status
                  ("completed" (setq completed (1+ completed)))
                  ("in-progress" (setq in-progress (1+ in-progress)))
                  ("blocked" (setq blocked (1+ blocked)))
                  (_ (setq pending (1+ pending)))))
              
              ;; Priority counts
              (let ((priority (alist-get 'priority task-info)))
                (when priority
                  (puthash priority 
                          (1+ (gethash priority by-priority 0))
                          by-priority)))
              
              ;; Persona counts
              (let ((persona (alist-get 'ucf_persona task-info)))
                (when (and persona (not (string= persona "none")))
                  (puthash persona 
                          (1+ (gethash persona by-persona 0))
                          by-persona))))))))
    
    `((total . ,total)
      (completed . ,completed)
      (in-progress . ,in-progress)
      (pending . ,pending)
      (blocked . ,blocked)
      (by-priority . ,(hash-table-to-alist by-priority))
      (by-persona . ,(hash-table-to-alist by-persona)))))

(defun hash-table-to-alist (hash-table)
  "Convert HASH-TABLE to alist."
  (let ((alist '()))
    (maphash (lambda (key value)
               (push (cons key value) alist))
             hash-table)
    alist))

;;; Integration with org-agenda

(defun ucf-add-tasks-to-agenda ()
  "Add UCF tasks to org-agenda."
  (interactive)
  (when-let* ((sessions-dir (ucf--get-sessions-dir))
              (tasks-dir (expand-file-name "tasks" sessions-dir)))
    
    ;; Create agenda file for UCF tasks
    (let ((agenda-file (expand-file-name "ucf-agenda.org" sessions-dir)))
      (with-temp-file agenda-file
        (insert "#+TITLE: UCF Tasks Agenda\n")
        (insert "#+STARTUP: overview\n\n")
        
        (dolist (task-file (directory-files tasks-dir nil "\\.md$"))
          (unless (string= task-file "TEMPLATE.md")
            (let ((task-info (ucf-tasks--parse-task-file 
                             (expand-file-name task-file tasks-dir))))
              (when task-info
                (let* ((task-name (alist-get 'task task-info))
                       (status (alist-get 'status task-info))
                       (created (alist-get 'created task-info))
                       (persona (alist-get 'ucf_persona task-info))
                       (todo-keyword (pcase status
                                     ("completed" "DONE")
                                     ("in-progress" "ACTIVE")
                                     ("blocked" "BLOCKED")
                                     (_ "TODO"))))
                  
                  (insert (format "* %s %s" todo-keyword task-name))
                  (when persona
                    (insert (format " :%s:" persona)))
                  (insert "\n")
                  (when created
                    (insert (format "  SCHEDULED: <%s>\n" created)))
                  (insert (format "  :PROPERTIES:\n"))
                  (insert (format "  :UCF_TASK: %s\n" task-name))
                  (insert (format "  :STATUS: %s\n" status))
                  (insert (format "  :FILE: %s\n" (expand-file-name task-file tasks-dir)))
                  (insert (format "  :END:\n\n")))))))
      
      ;; Add to org-agenda-files if not already present
      (add-to-list 'org-agenda-files agenda-file)
      (message "UCF tasks added to org-agenda: %s" agenda-file))))

(provide 'ucf-tasks)

;;; ucf-tasks.el ends here