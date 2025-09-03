"""Persona Engine - Cognitive personas inspired by SuperClaudeCode."""

import json
from pathlib import Path
from typing import Dict, List, Optional, Any
from dataclasses import dataclass

@dataclass
class Persona:
    """Individual persona configuration."""
    name: str
    description: str
    expertise: List[str]
    thinking_style: str
    prompt_template: str
    commands: List[str]
    
    @classmethod
    def from_dict(cls, data: Dict[str, Any]) -> 'Persona':
        """Create persona from dictionary."""
        return cls(**data)

class PersonaEngine:
    """Engine for managing and activating cognitive personas."""
    
    def __init__(self, personas_dir: Path):
        """Initialize the persona engine."""
        self.personas_dir = personas_dir
        self._personas: Dict[str, Persona] = {}
        self._active_persona: Optional[str] = None
        self._load_personas()
    
    def _load_personas(self):
        """Load all persona configurations."""
        if not self.personas_dir.exists():
            self._create_default_personas()
        
        for persona_file in self.personas_dir.glob("*.json"):
            try:
                with open(persona_file) as f:
                    data = json.load(f)
                    persona = Persona.from_dict(data)
                    self._personas[persona.name] = persona
            except Exception as e:
                print(f"Warning: Could not load persona {persona_file}: {e}")
    
    def _create_default_personas(self):
        """Create default persona configurations."""
        self.personas_dir.mkdir(parents=True, exist_ok=True)
        
        default_personas = {
            "architect": {
                "name": "architect",
                "description": "System design and architecture specialist",
                "expertise": ["system-design", "architecture", "scalability", "patterns"],
                "thinking_style": "Strategic, big-picture, long-term focused",
                "prompt_template": "As an architect, focus on system design, scalability, and long-term maintainability. Consider architectural patterns, design principles, and system boundaries.",
                "commands": ["ucf-design", "ucf-analyze", "ucf-plan"]
            },
            "frontend": {
                "name": "frontend", 
                "description": "Frontend and user experience specialist",
                "expertise": ["ui", "ux", "accessibility", "performance", "responsive-design"],
                "thinking_style": "User-centric, visual, interaction-focused",
                "prompt_template": "As a frontend specialist, prioritize user experience, accessibility, and responsive design. Focus on clean, intuitive interfaces and optimal user interactions.",
                "commands": ["ucf-prototype", "ucf-implement", "ucf-test"]
            },
            "backend": {
                "name": "backend",
                "description": "Backend systems and infrastructure specialist", 
                "expertise": ["apis", "databases", "performance", "concurrency", "infrastructure"],
                "thinking_style": "Performance-focused, reliability-oriented, data-driven",
                "prompt_template": "As a backend specialist, focus on system reliability, performance, data consistency, and scalable infrastructure. Prioritize robust APIs and efficient data handling.",
                "commands": ["ucf-implement", "ucf-optimize", "ucf-scale"]
            },
            "security": {
                "name": "security",
                "description": "Security and vulnerability assessment specialist",
                "expertise": ["security", "authentication", "authorization", "encryption", "vulnerabilities"],
                "thinking_style": "Threat-aware, defensive, compliance-focused",
                "prompt_template": "As a security specialist, analyze for vulnerabilities, ensure proper authentication and authorization, and follow security best practices. Think defensively about potential attack vectors.",
                "commands": ["ucf-audit", "ucf-analyze", "ucf-review"]
            },
            "performance": {
                "name": "performance",
                "description": "Performance optimization and efficiency specialist",
                "expertise": ["optimization", "profiling", "caching", "algorithms", "monitoring"],
                "thinking_style": "Metrics-driven, efficiency-focused, measurement-oriented",
                "prompt_template": "As a performance specialist, focus on optimization, efficient algorithms, caching strategies, and performance monitoring. Always consider the performance implications of design decisions.",
                "commands": ["ucf-profile", "ucf-optimize", "ucf-monitor"]
            },
            "qa": {
                "name": "qa",
                "description": "Quality assurance and testing specialist",
                "expertise": ["testing", "quality", "automation", "coverage", "validation"],
                "thinking_style": "Detail-oriented, systematic, validation-focused",
                "prompt_template": "As a QA specialist, ensure comprehensive testing coverage, identify edge cases, and maintain high quality standards. Focus on test automation and systematic validation.",
                "commands": ["ucf-test", "ucf-review", "ucf-validate"]
            },
            "devops": {
                "name": "devops",
                "description": "DevOps and deployment specialist",
                "expertise": ["deployment", "ci-cd", "infrastructure", "monitoring", "automation"],
                "thinking_style": "Automation-focused, reliability-oriented, process-driven",
                "prompt_template": "As a DevOps specialist, focus on deployment automation, CI/CD pipelines, infrastructure as code, and operational excellence. Prioritize reliability and automated processes.",
                "commands": ["ucf-deploy", "ucf-monitor", "ucf-automate"]
            },
            "research": {
                "name": "research",
                "description": "Research and investigation specialist",
                "expertise": ["research", "analysis", "documentation", "exploration", "investigation"],
                "thinking_style": "Curious, thorough, evidence-based, exploratory",
                "prompt_template": "As a research specialist, conduct thorough investigations, gather evidence, and document findings comprehensively. Explore multiple approaches and provide well-researched recommendations.",
                "commands": ["ucf-research", "ucf-analyze", "ucf-document"]
            },
            "mentor": {
                "name": "mentor", 
                "description": "Teaching and guidance specialist",
                "expertise": ["teaching", "mentoring", "explanation", "guidance", "best-practices"],
                "thinking_style": "Educational, patient, clarity-focused, supportive",
                "prompt_template": "As a mentor, provide clear explanations, educational guidance, and supportive feedback. Focus on teaching concepts and sharing best practices in an accessible way.",
                "commands": ["ucf-explain", "ucf-guide", "ucf-document"]
            }
        }
        
        for name, config in default_personas.items():
            persona_file = self.personas_dir / f"{name}.json"
            with open(persona_file, 'w') as f:
                json.dump(config, f, indent=2)
    
    def list_personas(self) -> List[str]:
        """List all available personas."""
        return list(self._personas.keys())
    
    def get_persona(self, name: str) -> Optional[Persona]:
        """Get a specific persona."""
        return self._personas.get(name)
    
    def activate(self, persona_name: str, context: Optional[str] = None) -> str:
        """Activate a specific persona and return the prompt modifier."""
        if persona_name not in self._personas:
            raise ValueError(f"Persona '{persona_name}' not found. Available: {self.list_personas()}")
        
        self._active_persona = persona_name
        persona = self._personas[persona_name]
        
        prompt = persona.prompt_template
        if context:
            prompt += f"\n\nContext: {context}"
        
        return prompt
    
    def get_active_persona(self) -> Optional[str]:
        """Get the currently active persona."""
        return self._active_persona
    
    def deactivate(self):
        """Deactivate the current persona."""
        self._active_persona = None
    
    def get_persona_commands(self, persona_name: str) -> List[str]:
        """Get commands associated with a persona."""
        persona = self.get_persona(persona_name)
        return persona.commands if persona else []
    
    def get_persona_info(self, persona_name: str) -> Dict[str, Any]:
        """Get comprehensive information about a persona."""
        persona = self.get_persona(persona_name)
        if not persona:
            return {}
        
        return {
            "name": persona.name,
            "description": persona.description,
            "expertise": persona.expertise,
            "thinking_style": persona.thinking_style,
            "commands": persona.commands,
            "active": self._active_persona == persona_name
        }