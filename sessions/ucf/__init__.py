"""Ultimate Claude Framework - A synthesis of SuperClaudeCode, cc-sessions, and tmux-orchestrator."""

from .core import UltimateClaudeFramework
from .personas import PersonaEngine
from .orchestrator import TeamManager
from .worktree import WorktreeManager

__version__ = "1.0.0"
__all__ = ["UltimateClaudeFramework", "PersonaEngine", "TeamManager", "WorktreeManager"]