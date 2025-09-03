;;; ucf-worktree.el --- UCF Git Worktree Management for Emacs -*- lexical-binding: t; -*-

;; Copyright (C) 2025

;; Author: Ultimate Claude Framework
;; Version: 1.0.0
;; Package-Requires: ((emacs "28.1") (magit "3.0"))
;; Keywords: claude, git, worktree

;;; Commentary:

;; Git worktree management functions for UCF, providing Emacs integration
;; with advanced git worktree operations for multi-branch development.

;;; Code:

(require 'magit nil t)

;;; Worktree Creation and Management

(defun ucf-worktree-create-for-task (&optional task-name)
  "Create git worktree for TASK-NAME or current task."
  (interactive)
  (let* ((current-task (or task-name 
                          (alist-get 'task (ucf--get-current-task))))
         (project-root (ucf--find-project-root)))
    
    (if (and current-task project-root)
        (let* ((clean-task-name (replace-regexp-in-string "^[hml?]-" "" current-task))
               (branch-name (format "feature/%s" clean-task-name))
               (worktree-name (format "wt-%s" current-task))
               (worktree-path (expand-file-name 
                              (format "../%s-%s" 
                                      (file-name-nondirectory project-root)
                                      worktree-name)
                              project-root)))
          
          ;; Check if worktree already exists
          (if (file-exists-p worktree-path)
              (message "Worktree already exists: %s" worktree-path)
            
            ;; Create worktree
            (let ((default-directory project-root))
              (if (ucf-worktree--branch-exists-p branch-name)
                  ;; Branch exists, create worktree from it
                  (shell-command (format "git worktree add %s %s" 
                                        (shell-quote-argument worktree-path)
                                        branch-name))
                ;; Branch doesn't exist, create worktree and branch
                (shell-command (format "git worktree add -b %s %s"
                                      branch-name
                                      (shell-quote-argument worktree-path)))))
            
            ;; Switch to worktree if creation succeeded
            (if (file-exists-p worktree-path)
                (progn
                  (ucf-worktree-switch-to worktree-path)
                  (message "Created and switched to worktree: %s" worktree-path))
              (message "Failed to create worktree for %s" current-task))))
      (message "No current task or project root found"))))

(defun ucf-worktree--branch-exists-p (branch-name)
  "Check if BRANCH-NAME exists in the repository."
  (= 0 (shell-command (format "git show-ref --verify --quiet refs/heads/%s" branch-name))))

(defun ucf-worktree-list ()
  "List all git worktrees for the current project."
  (interactive)
  (when-let ((project-root (ucf--find-project-root)))
    (let ((worktrees-buffer (get-buffer-create "*UCF Worktrees*"))
          (default-directory project-root))
      
      (with-current-buffer worktrees-buffer
        (erase-buffer)
        (insert "UCF Git Worktrees\n")
        (insert "==================\n\n")
        
        (let ((worktree-output (shell-command-to-string "git worktree list --porcelain")))
          (if (string-empty-p (string-trim worktree-output))
              (insert "No worktrees found.\n")
            
            (let ((worktrees (ucf-worktree--parse-worktree-list worktree-output)))
              (insert (format "Found %d worktree(s):\n\n" (length worktrees)))
              
              (dolist (worktree worktrees)
                (let* ((path (alist-get 'path worktree))
                       (branch (alist-get 'branch worktree))
                       (commit (alist-get 'commit worktree))
                       (bare (alist-get 'bare worktree))
                       (detached (alist-get 'detached worktree))
                       (is-main (string= path project-root))
                       (is-ucf (string-match-p "wt-[hml?]-" (file-name-nondirectory path))))
                  
                  (insert (format "%s %s\n"
                                 (cond (is-main "🏠") (is-ucf "⚡") (t "📁"))
                                 (file-name-nondirectory path)))
                  (insert (format "   Path: %s\n" path))
                  (insert (format "   Branch: %s%s\n" 
                                 (or branch "unknown")
                                 (cond (bare " (bare)")
                                       (detached " (detached)")
                                       (t ""))))
                  (insert (format "   Commit: %s\n" 
                                 (if commit (substring commit 0 8) "unknown")))
                  (when is-ucf
                    (insert (format "   UCF Task: %s\n" 
                                   (ucf-worktree--extract-task-name path))))
                  (insert "\n"))))))
        
        (goto-char (point-min))
        (special-mode)
        (local-set-key (kbd "RET") 'ucf-worktree-switch-at-point)
        (local-set-key (kbd "d") 'ucf-worktree-delete-at-point)
        (local-set-key (kbd "r") 'ucf-worktree-refresh)
        (local-set-key (kbd "q") 'quit-window))
      
      (pop-to-buffer worktrees-buffer))))

(defun ucf-worktree--parse-worktree-list (output)
  "Parse git worktree list OUTPUT into structured data."
  (let ((worktrees '())
        (current-worktree '()))
    
    (dolist (line (split-string output "\n" t))
      (cond
       ((string-prefix-p "worktree " line)
        (when current-worktree
          (push (nreverse current-worktree) worktrees))
        (setq current-worktree (list (cons 'path (substring line 9)))))
       
       ((string-prefix-p "HEAD " line)
        (push (cons 'commit (substring line 5)) current-worktree))
       
       ((string-prefix-p "branch " line)
        (push (cons 'branch (substring line 7)) current-worktree))
       
       ((string= "bare" line)
        (push (cons 'bare t) current-worktree))
       
       ((string= "detached" line)
        (push (cons 'detached t) current-worktree))))
    
    (when current-worktree
      (push (nreverse current-worktree) worktrees))
    
    (nreverse worktrees)))

(defun ucf-worktree--extract-task-name (worktree-path)
  "Extract UCF task name from WORKTREE-PATH."
  (when (string-match "wt-\\([hml?]-[^/]+\\)" worktree-path)
    (match-string 1 worktree-path)))

(defun ucf-worktree-switch-at-point ()
  "Switch to worktree at point in worktree list."
  (interactive)
  (save-excursion
    (beginning-of-line)
    (when (re-search-forward "Path: \\(.+\\)$" (line-end-position 2) t)
      (let ((worktree-path (match-string 1)))
        (ucf-worktree-switch-to worktree-path)))))

(defun ucf-worktree-delete-at-point ()
  "Delete worktree at point in worktree list."
  (interactive)
  (save-excursion
    (beginning-of-line)
    (when (re-search-forward "Path: \\(.+\\)$" (line-end-position 2) t)
      (let ((worktree-path (match-string 1)))
        (when (yes-or-no-p (format "Delete worktree %s? " worktree-path))
          (ucf-worktree-delete worktree-path)
          (ucf-worktree-refresh))))))

(defun ucf-worktree-refresh ()
  "Refresh worktree list display."
  (interactive)
  (ucf-worktree-list))

(defun ucf-worktree-switch-to (worktree-path)
  "Switch to WORKTREE-PATH."
  (interactive "DWorktree path: ")
  (if (file-exists-p worktree-path)
      (let ((default-directory worktree-path))
        ;; Close current project files
        (dolist (buffer (buffer-list))
          (when (buffer-file-name buffer)
            (with-current-buffer buffer
              (when (and buffer-file-name
                        (not (string-match-p worktree-path buffer-file-name)))
                (kill-buffer buffer)))))
        
        ;; Switch to worktree directory
        (find-file worktree-path)
        
        ;; Update UCF context for this worktree
        (ucf-worktree--update-context-for-worktree worktree-path)
        
        (message "Switched to worktree: %s" worktree-path))
    (message "Worktree path does not exist: %s" worktree-path)))

(defun ucf-worktree--update-context-for-worktree (worktree-path)
  "Update UCF context when switching to WORKTREE-PATH."
  (when-let ((task-name (ucf-worktree--extract-task-name worktree-path)))
    ;; Update current task state if this is a UCF worktree
    (let ((state-data `((task . ,task-name)
                       (branch . ,(format "feature/%s" 
                                         (replace-regexp-in-string "^[hml?]-" "" task-name)))
                       (services . [])
                       (updated . ,(format-time-string "%Y-%m-%d"))
                       (ucf_enabled . t)
                       (worktree_path . ,worktree-path))))
      
      ;; Update state file in the main project
      (when-let* ((main-project (ucf--find-project-root))
                  (state-file (expand-file-name ".claude/state/current_task.json" main-project)))
        (ucf--save-json-file state-file state-data))
      
      ;; Load task-specific persona if available
      (when-let* ((sessions-dir (ucf--get-sessions-dir))
                  (task-file (expand-file-name (format "tasks/%s.md" task-name) sessions-dir))
                  (task-info (ucf-tasks--parse-task-file task-file))
                  (persona (alist-get 'ucf_persona task-info)))
        (when (and persona (not (string= persona "none")))
          (ucf-activate-persona persona)))
      
      (setq ucf--current-task task-name))))

(defun ucf-worktree-delete (worktree-path)
  "Delete WORKTREE-PATH."
  (interactive "DWorktree path to delete: ")
  (when-let ((project-root (ucf--find-project-root)))
    (let ((default-directory project-root))
      (if (string= worktree-path project-root)
          (message "Cannot delete main worktree")
        (let ((result (shell-command (format "git worktree remove %s" 
                                            (shell-quote-argument worktree-path)))))
          (if (= result 0)
              (message "Deleted worktree: %s" worktree-path)
            (message "Failed to delete worktree: %s" worktree-path)))))))

;;; Worktree Synchronization

(defun ucf-worktree-sync-all ()
  "Synchronize all worktrees to their expected branches."
  (interactive)
  (when-let ((project-root (ucf--find-project-root)))
    (let ((default-directory project-root)
          (sync-results '()))
      
      (dolist (worktree (ucf-worktree--get-all-worktrees))
        (let* ((path (alist-get 'path worktree))
               (expected-branch (alist-get 'branch worktree))
               (result (ucf-worktree--sync-worktree path expected-branch)))
          (push (cons path result) sync-results)))
      
      ;; Display results
      (let ((results-buffer (get-buffer-create "*UCF Worktree Sync*")))
        (with-current-buffer results-buffer
          (erase-buffer)
          (insert "UCF Worktree Synchronization Results\n")
          (insert "====================================\n\n")
          
          (dolist (result sync-results)
            (let ((path (car result))
                  (success (cdr result)))
              (insert (format "%s %s\n" 
                             (if success "✓" "✗")
                             (file-name-nondirectory path)))))
          
          (goto-char (point-min)))
        
        (pop-to-buffer results-buffer)))))

(defun ucf-worktree--get-all-worktrees ()
  "Get all worktrees for current project."
  (let ((output (shell-command-to-string "git worktree list --porcelain")))
    (ucf-worktree--parse-worktree-list output)))

(defun ucf-worktree--sync-worktree (worktree-path expected-branch)
  "Sync WORKTREE-PATH to EXPECTED-BRANCH."
  (if (not (file-exists-p worktree-path))
      nil
    (let ((default-directory worktree-path))
      ;; Check current branch
      (let ((current-branch (string-trim 
                            (shell-command-to-string "git symbolic-ref --short HEAD 2>/dev/null || echo 'detached'"))))
        (if (string= current-branch expected-branch)
            t
          ;; Try to checkout expected branch
          (= 0 (shell-command (format "git checkout %s 2>/dev/null" expected-branch))))))))

;;; Worktree Cleanup

(defun ucf-worktree-cleanup-completed ()
  "Clean up worktrees for completed tasks."
  (interactive)
  (when-let ((sessions-dir (ucf--get-sessions-dir)))
    (let ((completed-tasks (ucf-worktree--get-completed-tasks sessions-dir))
          (cleaned-count 0))
      
      (when completed-tasks
        (dolist (task completed-tasks)
          (let ((worktree-path (ucf-worktree--get-path-for-task task)))
            (when (and worktree-path (file-exists-p worktree-path))
              (when (yes-or-no-p (format "Delete worktree for completed task %s? " task))
                (ucf-worktree-delete worktree-path)
                (setq cleaned-count (1+ cleaned-count))))))
        
        (message "Cleaned up %d worktree(s)" cleaned-count))
      
      (when (= cleaned-count 0)
        (message "No worktrees to clean up")))))

(defun ucf-worktree--get-completed-tasks (sessions-dir)
  "Get list of completed task names from SESSIONS-DIR."
  (let ((completed-tasks '())
        (tasks-dir (expand-file-name "tasks" sessions-dir)))
    
    (when (file-directory-p tasks-dir)
      (dolist (task-file (directory-files tasks-dir nil "\\.md$"))
        (unless (string= task-file "TEMPLATE.md")
          (let ((task-info (ucf-tasks--parse-task-file 
                           (expand-file-name task-file tasks-dir))))
            (when (and task-info 
                      (string= (alist-get 'status task-info) "completed"))
              (push (file-name-sans-extension task-file) completed-tasks))))))
    
    completed-tasks))

(defun ucf-worktree--get-path-for-task (task-name)
  "Get worktree path for TASK-NAME."
  (when-let ((project-root (ucf--find-project-root)))
    (expand-file-name 
     (format "../%s-wt-%s" 
             (file-name-nondirectory project-root)
             task-name)
     project-root)))

;;; Integration with Magit

(defun ucf-worktree-magit-status ()
  "Open magit-status for current worktree."
  (interactive)
  (if (fboundp 'magit-status)
      (magit-status)
    (message "Magit not available")))

(defun ucf-worktree-create-and-checkout (task-name branch-name)
  "Create worktree for TASK-NAME on BRANCH-NAME and switch to it."
  (interactive
   (list (read-string "Task name: ")
         (read-string "Branch name: " "feature/")))
  
  (when-let ((project-root (ucf--find-project-root)))
    (let* ((worktree-name (format "wt-%s" task-name))
           (worktree-path (expand-file-name 
                          (format "../%s-%s" 
                                  (file-name-nondirectory project-root)
                                  worktree-name)
                          project-root))
           (default-directory project-root))
      
      ;; Create worktree with branch
      (let ((result (shell-command (format "git worktree add -b %s %s"
                                           branch-name
                                           (shell-quote-argument worktree-path)))))
        (if (= result 0)
            (progn
              (ucf-worktree-switch-to worktree-path)
              (message "Created worktree %s on branch %s" task-name branch-name))
          (message "Failed to create worktree"))))))

;;; Quick Actions

(defun ucf-worktree-quick-switch ()
  "Quick switch between worktrees."
  (interactive)
  (when-let* ((project-root (ucf--find-project-root))
              (worktrees (ucf-worktree--get-all-worktrees))
              (worktree-names (mapcar (lambda (wt) 
                                       (let ((path (alist-get 'path wt)))
                                         (cons (file-name-nondirectory path) path)))
                                     worktrees))
              (selected (completing-read "Switch to worktree: " worktree-names nil t)))
    
    (let ((worktree-path (alist-get selected worktree-names nil nil #'string=)))
      (ucf-worktree-switch-to worktree-path))))

(defun ucf-worktree-current-info ()
  "Show information about current worktree."
  (interactive)
  (let* ((current-dir default-directory)
         (branch (string-trim (shell-command-to-string 
                              "git symbolic-ref --short HEAD 2>/dev/null || echo 'detached'")))
         (commit (string-trim (shell-command-to-string "git rev-parse --short HEAD")))
         (worktree-info (format "Worktree: %s\nBranch: %s\nCommit: %s"
                               (file-name-nondirectory current-dir)
                               branch
                               commit)))
    
    (message "%s" worktree-info)))

(provide 'ucf-worktree)

;;; ucf-worktree.el ends here