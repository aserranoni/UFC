"""Core Ultimate Claude Framework implementation."""

import json
import subprocess
from pathlib import Path
from typing import Dict, List, Optional, Any
from dataclasses import dataclass
from .personas import PersonaEngine
from .orchestrator import TeamManager
from .worktree import WorktreeManager

@dataclass
class TaskSpec:
    """Task specification for framework operations."""
    name: str
    priority: str  # h-, m-, l-, ?-
    task_type: str  # implement-, fix-, refactor-, etc.
    description: str
    modules: List[str]
    persona: Optional[str] = None

@dataclass
class FrameworkConfig:
    """Configuration for the Ultimate Claude Framework."""
    project_root: Path
    sessions_dir: Path
    claude_dir: Path
    personas_enabled: bool = True
    orchestration_enabled: bool = True
    worktree_management: bool = True
    mcp_integrations: List[str] = None

    def __post_init__(self):
        if self.mcp_integrations is None:
            self.mcp_integrations = ["whatsapp", "org-roam", "browser"]

class UltimateClaudeFramework:
    """Main framework class integrating all UCF capabilities."""
    
    def __init__(self, config: Optional[FrameworkConfig] = None):
        """Initialize the Ultimate Claude Framework."""
        if config is None:
            config = self._load_default_config()
        
        self.config = config
        self.persona_engine = PersonaEngine(self.config.sessions_dir / "personas")
        self.team_manager = TeamManager(self.config.sessions_dir / "orchestrator")
        self.worktree_manager = WorktreeManager(self.config.project_root)
        
        # Load existing cc-sessions state
        self._load_sessions_state()
    
    def _load_default_config(self) -> FrameworkConfig:
        """Load default configuration from project structure."""
        project_root = self._find_project_root()
        return FrameworkConfig(
            project_root=project_root,
            sessions_dir=project_root / "sessions",
            claude_dir=project_root / ".claude"
        )
    
    def _find_project_root(self) -> Path:
        """Find project root by looking for .claude directory."""
        current = Path.cwd()
        while current.parent != current:
            if (current / ".claude").exists():
                return current
            current = current.parent
        raise RuntimeError("Could not find project root (.claude directory)")
    
    def _load_sessions_state(self):
        """Load current sessions state and integrate with UCF."""
        state_file = self.config.claude_dir / "state" / "current_task.json"
        if state_file.exists():
            try:
                with open(state_file) as f:
                    self.current_task_state = json.load(f)
            except Exception:
                self.current_task_state = {}
        else:
            self.current_task_state = {}
    
    def create_task(self, task_spec: TaskSpec, auto_setup: bool = True) -> Path:
        """Create a new task using UCF enhancements."""
        # Generate task filename
        task_filename = f"{task_spec.priority}{task_spec.task_type}{task_spec.name}.md"
        task_path = self.config.sessions_dir / "tasks" / task_filename
        
        # Create task directory if needed for complex tasks
        if len(task_spec.modules) > 3 or task_spec.priority == "h-":
            task_dir = self.config.sessions_dir / "tasks" / task_filename.replace(".md", "")
            task_dir.mkdir(exist_ok=True)
            task_path = task_dir / "README.md"
        
        # Generate task content with UCF enhancements
        content = self._generate_task_content(task_spec)
        
        # Write task file
        with open(task_path, 'w') as f:
            f.write(content)
        
        # Auto-setup if requested
        if auto_setup:
            self.setup_task_environment(task_filename.replace(".md", ""))
        
        return task_path
    
    def _generate_task_content(self, task_spec: TaskSpec) -> str:
        """Generate task file content with UCF enhancements."""
        branch_type = "feature/"  # Default, could be enhanced with mapping
        
        content = f"""---
task: {task_spec.priority}{task_spec.task_type}{task_spec.name}
branch: {branch_type}{task_spec.task_type}{task_spec.name}
status: pending
created: {self._get_current_date()}
modules: {task_spec.modules}
ucf_persona: {task_spec.persona or 'none'}
ucf_team_size: auto
---

# {task_spec.description}

## Problem/Goal
{task_spec.description}

## Success Criteria
- [ ] Initial implementation complete
- [ ] Tests pass
- [ ] Documentation updated

## UCF Configuration
- **Primary Persona**: {task_spec.persona or 'General'}
- **Team Composition**: Auto-determined based on complexity
- **Worktree Management**: Enabled

## Context Files
<!-- Will be populated by context-gathering agent -->

## User Notes
<!-- Task-specific notes -->

## Work Log
- [{self._get_current_date()}] Task created with UCF
"""
        return content
    
    def setup_task_environment(self, task_name: str):
        """Set up complete environment for a task."""
        # Update current task state
        task_state = {
            "task": task_name,
            "branch": f"feature/{task_name.replace('h-', '').replace('m-', '').replace('l-', '').replace('?-', '')}",
            "services": [],  # Will be populated from task file
            "updated": self._get_current_date(),
            "ucf_enabled": True
        }
        
        # Write state file
        state_file = self.config.claude_dir / "state" / "current_task.json"
        with open(state_file, 'w') as f:
            json.dump(task_state, f, indent=2)
        
        # Set up worktree if needed
        if self.config.worktree_management:
            self.worktree_manager.setup_for_task(task_name, task_state["branch"])
    
    def activate_persona(self, persona_name: str, context: Optional[str] = None) -> str:
        """Activate a specific persona for current operations."""
        return self.persona_engine.activate(persona_name, context)
    
    def compose_team(self, project_type: str, complexity: int = 1) -> List[str]:
        """Compose a team for the given project using orchestrator."""
        return self.team_manager.compose_team(project_type, complexity)
    
    def execute_with_orchestration(self, tasks: List[str], team: List[str]) -> Dict[str, Any]:
        """Execute tasks with team orchestration."""
        return self.team_manager.orchestrate_execution(tasks, team)
    
    def _get_current_date(self) -> str:
        """Get current date in YYYY-MM-DD format."""
        import datetime
        return datetime.date.today().strftime("%Y-%m-%d")
    
    def get_status(self) -> Dict[str, Any]:
        """Get comprehensive framework status."""
        return {
            "current_task": self.current_task_state,
            "personas_available": self.persona_engine.list_personas(),
            "team_templates": self.team_manager.get_templates(),
            "worktrees": self.worktree_manager.list_worktrees(),
            "mcp_integrations": self.config.mcp_integrations
        }