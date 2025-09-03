"""Tmux Session Manager - Multi-project orchestration inspired by tmux-orchestrator."""

import subprocess
import json
import time
from pathlib import Path
from typing import Dict, List, Optional, Any, Tuple
from dataclasses import dataclass

@dataclass
class TmuxWindow:
    """Tmux window configuration."""
    name: str
    path: str
    command: Optional[str] = None
    persona: Optional[str] = None
    split_layout: Optional[str] = None

@dataclass
class TmuxSession:
    """Tmux session configuration."""
    name: str
    project: str
    windows: List[TmuxWindow]
    base_path: Path
    team: List[str] = None
    active: bool = False

class TmuxManager:
    """Manager for tmux sessions and multi-project orchestration."""
    
    def __init__(self, project_root: Path, sessions_dir: Path):
        """Initialize the tmux manager."""
        self.project_root = project_root
        self.sessions_dir = sessions_dir
        self.tmux_config_dir = sessions_dir / "tmux"
        self._sessions: Dict[str, TmuxSession] = {}
        self._ensure_tmux_config()
        self._load_session_configs()
    
    def _ensure_tmux_config(self):
        """Ensure tmux configuration directory exists."""
        self.tmux_config_dir.mkdir(exist_ok=True)
        
        # Create default session templates
        templates_file = self.tmux_config_dir / "session-templates.json"
        if not templates_file.exists():
            self._create_default_templates()
    
    def _create_default_templates(self):
        """Create default tmux session templates."""
        templates = {
            "development": {
                "description": "Standard development session",
                "windows": [
                    {
                        "name": "main",
                        "path": ".",
                        "command": None,
                        "persona": "architect"
                    },
                    {
                        "name": "frontend",
                        "path": "./frontend",
                        "command": "npm run dev",
                        "persona": "frontend"
                    },
                    {
                        "name": "backend",
                        "path": "./backend",
                        "command": "python manage.py runserver",
                        "persona": "backend"
                    },
                    {
                        "name": "tests",
                        "path": ".",
                        "command": "npm run test:watch",
                        "persona": "qa"
                    }
                ]
            },
            "fullstack": {
                "description": "Full-stack development with monitoring",
                "windows": [
                    {
                        "name": "orchestrator",
                        "path": ".",
                        "command": None,
                        "persona": "architect",
                        "split_layout": "main-horizontal"
                    },
                    {
                        "name": "frontend",
                        "path": "./frontend",
                        "command": "npm run dev",
                        "persona": "frontend"
                    },
                    {
                        "name": "backend",
                        "path": "./backend", 
                        "command": "python manage.py runserver",
                        "persona": "backend"
                    },
                    {
                        "name": "database",
                        "path": "./database",
                        "command": "tail -f logs/db.log",
                        "persona": "backend"
                    },
                    {
                        "name": "monitoring",
                        "path": ".",
                        "command": "htop",
                        "persona": "devops"
                    },
                    {
                        "name": "logs",
                        "path": "./logs",
                        "command": "tail -f *.log",
                        "persona": "devops"
                    }
                ]
            },
            "research": {
                "description": "Research and analysis session",
                "windows": [
                    {
                        "name": "research",
                        "path": ".",
                        "command": None,
                        "persona": "research"
                    },
                    {
                        "name": "notes",
                        "path": "./research",
                        "command": "emacs notes.org",
                        "persona": "research"
                    },
                    {
                        "name": "experiments",
                        "path": "./experiments",
                        "command": None,
                        "persona": "research"
                    }
                ]
            },
            "microservices": {
                "description": "Microservices development session",
                "windows": [
                    {
                        "name": "orchestrator",
                        "path": ".",
                        "command": "docker-compose up",
                        "persona": "devops"
                    },
                    {
                        "name": "user-service",
                        "path": "./services/user",
                        "command": "npm run dev",
                        "persona": "backend"
                    },
                    {
                        "name": "auth-service", 
                        "path": "./services/auth",
                        "command": "npm run dev",
                        "persona": "security"
                    },
                    {
                        "name": "api-gateway",
                        "path": "./services/gateway",
                        "command": "npm run dev",
                        "persona": "backend"
                    },
                    {
                        "name": "monitoring",
                        "path": "./monitoring",
                        "command": "npm run start",
                        "persona": "devops"
                    }
                ]
            }
        }
        
        templates_file = self.tmux_config_dir / "session-templates.json"
        with open(templates_file, 'w') as f:
            json.dump(templates, f, indent=2)
    
    def _load_session_configs(self):
        """Load existing session configurations."""
        for config_file in self.tmux_config_dir.glob("*.session.json"):
            try:
                with open(config_file) as f:
                    data = json.load(f)
                    session = self._parse_session_config(data)
                    self._sessions[session.name] = session
            except Exception as e:
                print(f"Warning: Could not load session config {config_file}: {e}")
    
    def _parse_session_config(self, data: Dict[str, Any]) -> TmuxSession:
        """Parse session configuration from JSON."""
        windows = [
            TmuxWindow(**window_data) 
            for window_data in data.get("windows", [])
        ]
        
        return TmuxSession(
            name=data["name"],
            project=data["project"],
            windows=windows,
            base_path=Path(data["base_path"]),
            team=data.get("team", []),
            active=False
        )
    
    def create_session(self, name: str, project: str, template: str = "development",
                      team: Optional[List[str]] = None, custom_windows: Optional[List[Dict]] = None) -> bool:
        """Create a new tmux session."""
        # Load template
        templates_file = self.tmux_config_dir / "session-templates.json"
        if templates_file.exists():
            with open(templates_file) as f:
                templates = json.load(f)
        else:
            templates = {}
        
        if template not in templates and not custom_windows:
            print(f"Template '{template}' not found and no custom windows provided")
            return False
        
        # Use custom windows or template
        window_configs = custom_windows or templates[template]["windows"]
        
        # Create session object
        windows = [TmuxWindow(**config) for config in window_configs]
        session = TmuxSession(
            name=name,
            project=project,
            windows=windows,
            base_path=self.project_root,
            team=team or [],
            active=False
        )
        
        # Create tmux session
        if self._create_tmux_session(session):
            self._sessions[name] = session
            self._save_session_config(session)
            return True
        
        return False
    
    def _create_tmux_session(self, session: TmuxSession) -> bool:
        """Create the actual tmux session."""
        try:
            # Check if tmux is available
            result = subprocess.run(
                ["tmux", "--version"],
                capture_output=True,
                timeout=5
            )
            if result.returncode != 0:
                print("Tmux is not available")
                return False
            
            # Create new session (detached)
            result = subprocess.run([
                "tmux", "new-session", "-d", "-s", session.name,
                "-c", str(session.base_path)
            ], capture_output=True, timeout=10)
            
            if result.returncode != 0:
                print(f"Failed to create tmux session: {result.stderr.decode()}")
                return False
            
            # Create windows
            for i, window in enumerate(session.windows):
                window_path = session.base_path / window.path if window.path != "." else session.base_path
                
                if i == 0:
                    # Rename the first window
                    subprocess.run([
                        "tmux", "rename-window", "-t", f"{session.name}:0", window.name
                    ], timeout=5)
                    subprocess.run([
                        "tmux", "send-keys", "-t", f"{session.name}:{window.name}",
                        f"cd {window_path}", "Enter"
                    ], timeout=5)
                else:
                    # Create new window
                    subprocess.run([
                        "tmux", "new-window", "-t", session.name, "-n", window.name,
                        "-c", str(window_path)
                    ], timeout=5)
                
                # Set up splits if specified
                if window.split_layout:
                    if window.split_layout == "main-horizontal":
                        subprocess.run([
                            "tmux", "split-window", "-t", f"{session.name}:{window.name}",
                            "-h", "-c", str(window_path)
                        ], timeout=5)
                    elif window.split_layout == "main-vertical":
                        subprocess.run([
                            "tmux", "split-window", "-t", f"{session.name}:{window.name}",
                            "-v", "-c", str(window_path)
                        ], timeout=5)
                
                # Execute command if specified
                if window.command:
                    subprocess.run([
                        "tmux", "send-keys", "-t", f"{session.name}:{window.name}",
                        window.command, "Enter"
                    ], timeout=5)
                
                # Add persona information as a comment
                if window.persona:
                    subprocess.run([
                        "tmux", "send-keys", "-t", f"{session.name}:{window.name}",
                        f"# Persona: {window.persona}", "Enter"
                    ], timeout=5)
            
            # Select first window
            subprocess.run([
                "tmux", "select-window", "-t", f"{session.name}:0"
            ], timeout=5)
            
            return True
            
        except (subprocess.TimeoutExpired, subprocess.SubprocessError) as e:
            print(f"Error creating tmux session: {e}")
            return False
    
    def _save_session_config(self, session: TmuxSession):
        """Save session configuration to file."""
        config_data = {
            "name": session.name,
            "project": session.project,
            "base_path": str(session.base_path),
            "team": session.team,
            "windows": [
                {
                    "name": w.name,
                    "path": w.path,
                    "command": w.command,
                    "persona": w.persona,
                    "split_layout": w.split_layout
                } for w in session.windows
            ]
        }
        
        config_file = self.tmux_config_dir / f"{session.name}.session.json"
        with open(config_file, 'w') as f:
            json.dump(config_data, f, indent=2)
    
    def list_sessions(self) -> List[Dict[str, Any]]:
        """List all tmux sessions (active and configured)."""
        sessions_info = []
        
        # Get active tmux sessions
        active_sessions = self._get_active_tmux_sessions()
        
        for name, session in self._sessions.items():
            is_active = name in active_sessions
            sessions_info.append({
                "name": session.name,
                "project": session.project,
                "team": session.team,
                "windows": len(session.windows),
                "active": is_active,
                "tmux_info": active_sessions.get(name) if is_active else None
            })
        
        return sessions_info
    
    def _get_active_tmux_sessions(self) -> Dict[str, Dict[str, Any]]:
        """Get information about active tmux sessions."""
        try:
            result = subprocess.run([
                "tmux", "list-sessions", "-F", "#{session_name}:#{session_windows}:#{session_created}"
            ], capture_output=True, text=True, timeout=10)
            
            if result.returncode == 0:
                active_sessions = {}
                for line in result.stdout.strip().split('\n'):
                    if line:
                        parts = line.split(':')
                        if len(parts) >= 3:
                            name, windows, created = parts[0], parts[1], parts[2]
                            active_sessions[name] = {
                                "windows": int(windows),
                                "created": created
                            }
                return active_sessions
        except (subprocess.TimeoutExpired, subprocess.SubprocessError):
            pass
        
        return {}
    
    def attach_session(self, name: str) -> bool:
        """Attach to a tmux session."""
        if name not in self._sessions:
            print(f"Session '{name}' not found")
            return False
        
        try:
            # Check if session is running
            result = subprocess.run([
                "tmux", "has-session", "-t", name
            ], capture_output=True, timeout=5)
            
            if result.returncode != 0:
                # Session not running, create it
                session = self._sessions[name]
                if not self._create_tmux_session(session):
                    return False
            
            # Attach to session
            subprocess.run([
                "tmux", "attach-session", "-t", name
            ], timeout=5)
            
            return True
            
        except (subprocess.TimeoutExpired, subprocess.SubprocessError) as e:
            print(f"Error attaching to session: {e}")
            return False
    
    def kill_session(self, name: str) -> bool:
        """Kill a tmux session."""
        try:
            result = subprocess.run([
                "tmux", "kill-session", "-t", name
            ], capture_output=True, timeout=10)
            
            return result.returncode == 0
            
        except (subprocess.TimeoutExpired, subprocess.SubprocessError):
            return False
    
    def orchestrate_multi_project(self, projects: List[str], coordination_mode: str = "parallel") -> Dict[str, Any]:
        """Orchestrate multiple projects simultaneously."""
        orchestration_results = {}
        
        for project in projects:
            # Create or ensure session exists for project
            session_name = f"ucf-{project}"
            
            if session_name not in self._sessions:
                # Auto-detect project type and create appropriate session
                project_type = self._detect_project_type(project)
                template = self._get_template_for_project_type(project_type)
                
                success = self.create_session(
                    name=session_name,
                    project=project,
                    template=template
                )
                orchestration_results[project] = {
                    "session_created": success,
                    "session_name": session_name,
                    "project_type": project_type
                }
            else:
                orchestration_results[project] = {
                    "session_exists": True,
                    "session_name": session_name
                }
        
        # Create master orchestration session
        if coordination_mode == "master":
            self._create_master_session(list(orchestration_results.keys()))
        
        return orchestration_results
    
    def _detect_project_type(self, project: str) -> str:
        """Auto-detect project type based on files/structure."""
        project_path = self.project_root / project
        
        if not project_path.exists():
            return "development"
        
        # Check for common files/directories
        if (project_path / "package.json").exists():
            if (project_path / "next.config.js").exists():
                return "fullstack"
            elif (project_path / "src").exists():
                return "development"
        
        if (project_path / "docker-compose.yml").exists():
            return "microservices"
        
        if (project_path / "requirements.txt").exists() or (project_path / "setup.py").exists():
            return "development"
        
        return "development"
    
    def _get_template_for_project_type(self, project_type: str) -> str:
        """Get appropriate template for project type."""
        template_mapping = {
            "web-application": "fullstack",
            "api-service": "development", 
            "frontend-app": "development",
            "microservices": "microservices",
            "research": "research"
        }
        return template_mapping.get(project_type, "development")
    
    def _create_master_session(self, projects: List[str]) -> bool:
        """Create a master orchestration session."""
        windows = [
            {
                "name": "orchestrator",
                "path": ".",
                "command": None,
                "persona": "architect"
            }
        ]
        
        # Add window for each project
        for project in projects:
            windows.append({
                "name": f"proj-{project}",
                "path": f"./{project}",
                "command": f"tmux attach-session -t ucf-{project}",
                "persona": "architect"
            })
        
        return self.create_session(
            name="ucf-orchestrator",
            project="multi-project",
            custom_windows=windows
        )