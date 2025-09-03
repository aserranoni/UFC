"""Git Worktree Manager - Advanced git worktree management for multi-branch development."""

import subprocess
import json
from pathlib import Path
from typing import Dict, List, Optional, Any, Tuple
from dataclasses import dataclass

@dataclass
class Worktree:
    """Worktree information."""
    path: Path
    branch: str
    commit: str
    is_bare: bool = False
    is_detached: bool = False

class WorktreeManager:
    """Manager for git worktree operations."""
    
    def __init__(self, project_root: Path):
        """Initialize the worktree manager."""
        self.project_root = project_root
        self._worktrees: Dict[str, Worktree] = {}
        self._refresh_worktrees()
    
    def _refresh_worktrees(self):
        """Refresh the list of existing worktrees."""
        try:
            result = subprocess.run(
                ["git", "worktree", "list", "--porcelain"],
                cwd=str(self.project_root),
                capture_output=True,
                text=True,
                timeout=10
            )
            
            if result.returncode == 0:
                self._parse_worktree_list(result.stdout)
        except (subprocess.TimeoutExpired, subprocess.SubprocessError, FileNotFoundError):
            # Git not available or not a git repo
            pass
    
    def _parse_worktree_list(self, output: str):
        """Parse git worktree list output."""
        self._worktrees.clear()
        current_worktree = {}
        
        for line in output.strip().split('\n'):
            if not line:
                if current_worktree:
                    self._add_parsed_worktree(current_worktree)
                    current_worktree = {}
                continue
            
            if line.startswith('worktree '):
                current_worktree['path'] = Path(line[9:])
            elif line.startswith('HEAD '):
                current_worktree['commit'] = line[5:]
            elif line.startswith('branch '):
                current_worktree['branch'] = line[7:]
            elif line == 'bare':
                current_worktree['is_bare'] = True
            elif line == 'detached':
                current_worktree['is_detached'] = True
        
        if current_worktree:
            self._add_parsed_worktree(current_worktree)
    
    def _add_parsed_worktree(self, data: Dict[str, Any]):
        """Add a parsed worktree to the collection."""
        path = data.get('path')
        if path:
            worktree = Worktree(
                path=path,
                branch=data.get('branch', 'unknown'),
                commit=data.get('commit', 'unknown'),
                is_bare=data.get('is_bare', False),
                is_detached=data.get('is_detached', False)
            )
            self._worktrees[str(path)] = worktree
    
    def setup_for_task(self, task_name: str, branch_name: str) -> Optional[Path]:
        """Set up worktree for a specific task."""
        # Generate worktree path
        worktree_name = f"wt-{task_name}"
        worktree_path = self.project_root.parent / f"{self.project_root.name}-{worktree_name}"
        
        try:
            # Check if branch exists
            result = subprocess.run(
                ["git", "show-ref", "--verify", f"refs/heads/{branch_name}"],
                cwd=str(self.project_root),
                capture_output=True,
                timeout=5
            )
            
            if result.returncode == 0:
                # Branch exists, create worktree from it
                cmd = ["git", "worktree", "add", str(worktree_path), branch_name]
            else:
                # Branch doesn't exist, create worktree and branch
                cmd = ["git", "worktree", "add", "-b", branch_name, str(worktree_path)]
            
            result = subprocess.run(
                cmd,
                cwd=str(self.project_root),
                capture_output=True,
                text=True,
                timeout=30
            )
            
            if result.returncode == 0:
                self._refresh_worktrees()
                return worktree_path
            else:
                print(f"Failed to create worktree: {result.stderr}")
                return None
                
        except (subprocess.TimeoutExpired, subprocess.SubprocessError) as e:
            print(f"Error creating worktree: {e}")
            return None
    
    def create_worktree(self, path: Path, branch: Optional[str] = None, 
                       base_commit: str = "HEAD") -> bool:
        """Create a new worktree."""
        try:
            cmd = ["git", "worktree", "add"]
            
            if branch:
                # Check if branch exists
                result = subprocess.run(
                    ["git", "show-ref", "--verify", f"refs/heads/{branch}"],
                    cwd=str(self.project_root),
                    capture_output=True,
                    timeout=5
                )
                
                if result.returncode != 0:
                    # Branch doesn't exist, create it
                    cmd.extend(["-b", branch])
            
            cmd.append(str(path))
            
            if branch:
                cmd.append(branch)
            else:
                cmd.append(base_commit)
            
            result = subprocess.run(
                cmd,
                cwd=str(self.project_root),
                capture_output=True,
                text=True,
                timeout=30
            )
            
            if result.returncode == 0:
                self._refresh_worktrees()
                return True
            else:
                print(f"Failed to create worktree: {result.stderr}")
                return False
                
        except (subprocess.TimeoutExpired, subprocess.SubprocessError) as e:
            print(f"Error creating worktree: {e}")
            return False
    
    def remove_worktree(self, path: Path, force: bool = False) -> bool:
        """Remove a worktree."""
        try:
            cmd = ["git", "worktree", "remove"]
            if force:
                cmd.append("--force")
            cmd.append(str(path))
            
            result = subprocess.run(
                cmd,
                cwd=str(self.project_root),
                capture_output=True,
                text=True,
                timeout=30
            )
            
            if result.returncode == 0:
                self._refresh_worktrees()
                return True
            else:
                print(f"Failed to remove worktree: {result.stderr}")
                return False
                
        except (subprocess.TimeoutExpired, subprocess.SubprocessError) as e:
            print(f"Error removing worktree: {e}")
            return False
    
    def cleanup_completed_tasks(self, completed_tasks: List[str]) -> int:
        """Clean up worktrees for completed tasks."""
        cleaned = 0
        
        for task in completed_tasks:
            worktree_name = f"wt-{task}"
            worktree_path = self.project_root.parent / f"{self.project_root.name}-{worktree_name}"
            
            if str(worktree_path) in self._worktrees:
                if self.remove_worktree(worktree_path):
                    cleaned += 1
        
        return cleaned
    
    def sync_worktree_branches(self) -> Dict[str, bool]:
        """Sync all worktrees to their expected branches."""
        results = {}
        
        for path_str, worktree in self._worktrees.items():
            if worktree.is_bare or worktree.is_detached:
                continue
            
            try:
                # Check if we're on the right branch
                result = subprocess.run(
                    ["git", "symbolic-ref", "--short", "HEAD"],
                    cwd=str(worktree.path),
                    capture_output=True,
                    text=True,
                    timeout=5
                )
                
                if result.returncode == 0:
                    current_branch = result.stdout.strip()
                    if current_branch == worktree.branch:
                        results[path_str] = True
                    else:
                        # Try to checkout correct branch
                        checkout_result = subprocess.run(
                            ["git", "checkout", worktree.branch],
                            cwd=str(worktree.path),
                            capture_output=True,
                            timeout=10
                        )
                        results[path_str] = (checkout_result.returncode == 0)
                else:
                    results[path_str] = False
                    
            except (subprocess.TimeoutExpired, subprocess.SubprocessError):
                results[path_str] = False
        
        return results
    
    def list_worktrees(self) -> List[Dict[str, Any]]:
        """List all current worktrees."""
        self._refresh_worktrees()
        
        return [
            {
                "path": str(worktree.path),
                "branch": worktree.branch,
                "commit": worktree.commit[:8] if len(worktree.commit) > 8 else worktree.commit,
                "is_bare": worktree.is_bare,
                "is_detached": worktree.is_detached,
                "exists": worktree.path.exists()
            }
            for worktree in self._worktrees.values()
        ]
    
    def get_worktree_for_task(self, task_name: str) -> Optional[Dict[str, Any]]:
        """Get worktree information for a specific task."""
        worktree_name = f"wt-{task_name}"
        worktree_path = self.project_root.parent / f"{self.project_root.name}-{worktree_name}"
        
        worktree = self._worktrees.get(str(worktree_path))
        if worktree:
            return {
                "path": str(worktree.path),
                "branch": worktree.branch,
                "commit": worktree.commit,
                "is_bare": worktree.is_bare,
                "is_detached": worktree.is_detached,
                "exists": worktree.path.exists()
            }
        return None
    
    def get_current_worktree(self) -> Optional[Dict[str, Any]]:
        """Get information about the current worktree."""
        try:
            # Get current working directory's git root
            result = subprocess.run(
                ["git", "rev-parse", "--show-toplevel"],
                capture_output=True,
                text=True,
                timeout=5
            )
            
            if result.returncode == 0:
                git_root = Path(result.stdout.strip())
                worktree = self._worktrees.get(str(git_root))
                if worktree:
                    return {
                        "path": str(worktree.path),
                        "branch": worktree.branch,
                        "commit": worktree.commit,
                        "is_bare": worktree.is_bare,
                        "is_detached": worktree.is_detached,
                        "exists": worktree.path.exists()
                    }
        except (subprocess.TimeoutExpired, subprocess.SubprocessError):
            pass
        
        return None