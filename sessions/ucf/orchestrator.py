"""Team Orchestrator - Multi-agent coordination inspired by tmux-orchestrator."""

import json
from pathlib import Path
from typing import Dict, List, Optional, Any, Tuple
from dataclasses import dataclass
from enum import Enum

class ComplexityLevel(Enum):
    """Project complexity levels."""
    SIMPLE = 1
    MODERATE = 2
    COMPLEX = 3
    ENTERPRISE = 4

@dataclass
class TeamMember:
    """Individual team member configuration."""
    persona: str
    role: str
    responsibilities: List[str]
    workload: float = 0.0
    active: bool = True

@dataclass
class ProjectPattern:
    """Pattern for project types and their requirements."""
    name: str
    description: str
    required_personas: List[str]
    optional_personas: List[str]
    complexity_modifiers: Dict[str, int]

class TeamManager:
    """Manager for team composition and orchestration."""
    
    def __init__(self, orchestrator_dir: Path):
        """Initialize the team manager."""
        self.orchestrator_dir = orchestrator_dir
        self._team_templates: Dict[str, Dict] = {}
        self._project_patterns: Dict[str, ProjectPattern] = {}
        self._workload_rules: Dict[str, Any] = {}
        self._active_team: List[TeamMember] = []
        self._load_configurations()
    
    def _load_configurations(self):
        """Load orchestrator configurations."""
        if not self.orchestrator_dir.exists():
            self._create_default_configurations()
        
        # Load team templates
        templates_file = self.orchestrator_dir / "team-templates.json"
        if templates_file.exists():
            with open(templates_file) as f:
                self._team_templates = json.load(f)
        
        # Load project patterns
        patterns_file = self.orchestrator_dir / "project-patterns.json"
        if patterns_file.exists():
            with open(patterns_file) as f:
                patterns_data = json.load(f)
                for name, data in patterns_data.items():
                    self._project_patterns[name] = ProjectPattern(**data)
        
        # Load workload rules
        rules_file = self.orchestrator_dir / "workload-rules.json"
        if rules_file.exists():
            with open(rules_file) as f:
                self._workload_rules = json.load(f)
    
    def _create_default_configurations(self):
        """Create default orchestrator configurations."""
        self.orchestrator_dir.mkdir(parents=True, exist_ok=True)
        
        # Default team templates
        team_templates = {
            "minimal": {
                "description": "Minimal team for simple tasks",
                "members": ["architect"],
                "max_size": 2
            },
            "standard": {
                "description": "Standard development team",
                "members": ["architect", "frontend", "backend", "qa"],
                "max_size": 5
            },
            "full-stack": {
                "description": "Full-stack development team",
                "members": ["architect", "frontend", "backend", "security", "qa", "devops"],
                "max_size": 8
            },
            "research": {
                "description": "Research-focused team",
                "members": ["research", "architect", "mentor"],
                "max_size": 4
            }
        }
        
        # Default project patterns
        project_patterns = {
            "web-application": {
                "name": "web-application",
                "description": "Full-stack web application",
                "required_personas": ["architect", "frontend", "backend"],
                "optional_personas": ["security", "performance", "qa", "devops"],
                "complexity_modifiers": {
                    "authentication": 1,
                    "database": 1,
                    "api": 1,
                    "real-time": 2,
                    "microservices": 3
                }
            },
            "api-service": {
                "name": "api-service",
                "description": "Backend API service",
                "required_personas": ["architect", "backend"],
                "optional_personas": ["security", "performance", "qa", "devops"],
                "complexity_modifiers": {
                    "authentication": 1,
                    "database": 1,
                    "caching": 1,
                    "distributed": 2
                }
            },
            "frontend-app": {
                "name": "frontend-app",
                "description": "Frontend application",
                "required_personas": ["architect", "frontend"],
                "optional_personas": ["performance", "qa"],
                "complexity_modifiers": {
                    "spa": 1,
                    "ssr": 2,
                    "pwa": 2,
                    "mobile": 3
                }
            },
            "infrastructure": {
                "name": "infrastructure",
                "description": "Infrastructure and deployment",
                "required_personas": ["architect", "devops"],
                "optional_personas": ["security", "performance"],
                "complexity_modifiers": {
                    "containers": 1,
                    "orchestration": 2,
                    "multi-cloud": 3,
                    "compliance": 2
                }
            }
        }
        
        # Default workload rules
        workload_rules = {
            "max_concurrent_tasks": 3,
            "complexity_multiplier": {
                "simple": 1.0,
                "moderate": 1.5,
                "complex": 2.5,
                "enterprise": 4.0
            },
            "persona_capacity": {
                "architect": 2.0,
                "frontend": 1.5,
                "backend": 1.5,
                "security": 1.0,
                "performance": 1.0,
                "qa": 1.5,
                "devops": 1.0,
                "research": 2.0,
                "mentor": 1.0
            }
        }
        
        # Write configuration files
        with open(self.orchestrator_dir / "team-templates.json", 'w') as f:
            json.dump(team_templates, f, indent=2)
        
        with open(self.orchestrator_dir / "project-patterns.json", 'w') as f:
            json.dump(project_patterns, f, indent=2)
        
        with open(self.orchestrator_dir / "workload-rules.json", 'w') as f:
            json.dump(workload_rules, f, indent=2)
    
    def compose_team(self, project_type: str, complexity: int = 1, 
                    features: Optional[List[str]] = None) -> List[str]:
        """Compose an optimal team for the given project."""
        if project_type not in self._project_patterns:
            # Default to standard template
            template = self._team_templates.get("standard", {})
            return template.get("members", ["architect"])
        
        pattern = self._project_patterns[project_type]
        team = pattern.required_personas.copy()
        
        # Calculate actual complexity
        actual_complexity = complexity
        if features:
            for feature in features:
                modifier = pattern.complexity_modifiers.get(feature, 0)
                actual_complexity += modifier
        
        # Add optional personas based on complexity
        if actual_complexity >= 2:
            team.extend(pattern.optional_personas[:2])
        if actual_complexity >= 4:
            team.extend(pattern.optional_personas[2:])
        
        # Remove duplicates and limit team size
        team = list(dict.fromkeys(team))  # Preserves order
        max_size = min(8, 3 + actual_complexity)  # Dynamic sizing
        
        return team[:max_size]
    
    def activate_team(self, personas: List[str]) -> List[TeamMember]:
        """Activate a team with the specified personas."""
        self._active_team.clear()
        
        for persona in personas:
            member = TeamMember(
                persona=persona,
                role=self._get_default_role(persona),
                responsibilities=self._get_default_responsibilities(persona),
                workload=0.0,
                active=True
            )
            self._active_team.append(member)
        
        return self._active_team
    
    def _get_default_role(self, persona: str) -> str:
        """Get default role for a persona."""
        role_mapping = {
            "architect": "System Designer",
            "frontend": "UI Developer", 
            "backend": "Backend Developer",
            "security": "Security Engineer",
            "performance": "Performance Engineer",
            "qa": "Quality Engineer",
            "devops": "DevOps Engineer",
            "research": "Research Engineer",
            "mentor": "Technical Mentor"
        }
        return role_mapping.get(persona, "Developer")
    
    def _get_default_responsibilities(self, persona: str) -> List[str]:
        """Get default responsibilities for a persona."""
        responsibilities = {
            "architect": ["System design", "Architecture decisions", "Technical leadership"],
            "frontend": ["UI implementation", "User experience", "Frontend testing"],
            "backend": ["API development", "Database design", "Backend services"],
            "security": ["Security review", "Vulnerability assessment", "Access control"],
            "performance": ["Performance optimization", "Profiling", "Monitoring"],
            "qa": ["Test planning", "Quality assurance", "Test automation"],
            "devops": ["Deployment", "CI/CD", "Infrastructure management"],
            "research": ["Technical research", "Analysis", "Documentation"],
            "mentor": ["Code review", "Guidance", "Knowledge sharing"]
        }
        return responsibilities.get(persona, ["Development tasks"])
    
    def orchestrate_execution(self, tasks: List[str], team: List[str]) -> Dict[str, Any]:
        """Orchestrate execution of tasks across team members."""
        if not self._active_team:
            self.activate_team(team)
        
        # Simple task distribution algorithm
        task_assignments = {}
        available_members = [m for m in self._active_team if m.active]
        
        for i, task in enumerate(tasks):
            member = available_members[i % len(available_members)]
            if member.persona not in task_assignments:
                task_assignments[member.persona] = []
            task_assignments[member.persona].append(task)
            member.workload += 1.0
        
        return {
            "assignments": task_assignments,
            "team_status": [
                {
                    "persona": m.persona,
                    "role": m.role,
                    "workload": m.workload,
                    "active": m.active
                } for m in self._active_team
            ],
            "coordination_plan": self._generate_coordination_plan(task_assignments)
        }
    
    def _generate_coordination_plan(self, assignments: Dict[str, List[str]]) -> Dict[str, Any]:
        """Generate a coordination plan for the team."""
        return {
            "communication_schedule": "Daily standups at task transitions",
            "integration_points": "After each major milestone",
            "quality_gates": "Before any commits or deployments",
            "escalation_path": "architect -> mentor -> user"
        }
    
    def get_team_status(self) -> Dict[str, Any]:
        """Get current team status."""
        return {
            "active_team": [
                {
                    "persona": m.persona,
                    "role": m.role,
                    "responsibilities": m.responsibilities,
                    "workload": m.workload,
                    "active": m.active
                } for m in self._active_team
            ],
            "total_workload": sum(m.workload for m in self._active_team),
            "available_capacity": sum(
                self._workload_rules.get("persona_capacity", {}).get(m.persona, 1.0) - m.workload 
                for m in self._active_team
            )
        }
    
    def get_templates(self) -> List[str]:
        """Get available team templates."""
        return list(self._team_templates.keys())
    
    def get_project_patterns(self) -> List[str]:
        """Get available project patterns."""
        return list(self._project_patterns.keys())