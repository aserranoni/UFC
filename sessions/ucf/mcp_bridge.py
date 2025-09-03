"""MCP Bridge - Enhanced integration with Model Context Protocol servers."""

import json
import asyncio
from pathlib import Path
from typing import Dict, List, Optional, Any, Callable
from dataclasses import dataclass
from datetime import datetime

@dataclass
class MCPIntegration:
    """MCP service integration configuration."""
    name: str
    description: str
    capabilities: List[str]
    notification_types: List[str]
    persona_affinity: List[str] = None
    auto_notify: bool = True

@dataclass
class NotificationEvent:
    """Notification event data."""
    event_type: str
    message: str
    context: Dict[str, Any]
    priority: str = "medium"
    timestamp: datetime = None
    
    def __post_init__(self):
        if self.timestamp is None:
            self.timestamp = datetime.now()

class MCPBridge:
    """Bridge for integrating MCP services with UCF framework."""
    
    def __init__(self, sessions_dir: Path):
        """Initialize the MCP bridge."""
        self.sessions_dir = sessions_dir
        self.mcp_config_dir = sessions_dir / "mcp"
        self._integrations: Dict[str, MCPIntegration] = {}
        self._notification_queue: List[NotificationEvent] = []
        self._event_handlers: Dict[str, List[Callable]] = {}
        self._setup_mcp_config()
        self._load_integrations()
    
    def _setup_mcp_config(self):
        """Set up MCP configuration directory and files."""
        self.mcp_config_dir.mkdir(exist_ok=True)
        
        # Create default integration configs
        integrations_file = self.mcp_config_dir / "integrations.json"
        if not integrations_file.exists():
            self._create_default_integrations()
    
    def _create_default_integrations(self):
        """Create default MCP integrations configuration."""
        integrations = {
            "whatsapp": {
                "name": "whatsapp",
                "description": "WhatsApp notifications and team coordination",
                "capabilities": [
                    "send_notifications",
                    "progress_updates",
                    "team_coordination",
                    "task_completion_alerts",
                    "error_notifications"
                ],
                "notification_types": [
                    "task_started",
                    "task_completed", 
                    "task_blocked",
                    "team_assembled",
                    "error_occurred",
                    "milestone_reached"
                ],
                "persona_affinity": ["mentor", "devops", "architect"],
                "auto_notify": True
            },
            "org-roam": {
                "name": "org-roam",
                "description": "Knowledge management and research integration",
                "capabilities": [
                    "create_research_nodes",
                    "link_tasks_to_knowledge",
                    "capture_decisions",
                    "store_patterns",
                    "cross_reference"
                ],
                "notification_types": [
                    "knowledge_captured",
                    "pattern_identified",
                    "decision_documented",
                    "research_completed"
                ],
                "persona_affinity": ["research", "architect", "mentor"],
                "auto_notify": False
            },
            "browser": {
                "name": "browser",
                "description": "Browser automation and UI interaction",
                "capabilities": [
                    "ui_testing",
                    "documentation_capture",
                    "research_automation",
                    "deployment_verification",
                    "monitoring_dashboards"
                ],
                "notification_types": [
                    "ui_test_completed",
                    "deployment_verified", 
                    "research_captured",
                    "monitoring_alert"
                ],
                "persona_affinity": ["frontend", "qa", "devops"],
                "auto_notify": False
            }
        }
        
        integrations_file = self.mcp_config_dir / "integrations.json"
        with open(integrations_file, 'w') as f:
            json.dump(integrations, f, indent=2)
    
    def _load_integrations(self):
        """Load MCP integrations from configuration."""
        integrations_file = self.mcp_config_dir / "integrations.json"
        if integrations_file.exists():
            with open(integrations_file) as f:
                data = json.load(f)
                for name, config in data.items():
                    integration = MCPIntegration(**config)
                    self._integrations[name] = integration
    
    def register_event_handler(self, event_type: str, handler: Callable):
        """Register an event handler for specific event types."""
        if event_type not in self._event_handlers:
            self._event_handlers[event_type] = []
        self._event_handlers[event_type].append(handler)
    
    def emit_event(self, event: NotificationEvent):
        """Emit an event to registered handlers and MCP services."""
        # Add to notification queue
        self._notification_queue.append(event)
        
        # Call registered handlers
        handlers = self._event_handlers.get(event.event_type, [])
        for handler in handlers:
            try:
                handler(event)
            except Exception as e:
                print(f"Error in event handler: {e}")
        
        # Route to appropriate MCP services
        self._route_to_mcp_services(event)
    
    def _route_to_mcp_services(self, event: NotificationEvent):
        """Route events to appropriate MCP services."""
        for name, integration in self._integrations.items():
            if (integration.auto_notify and 
                event.event_type in integration.notification_types):
                self._send_to_mcp_service(name, event)
    
    def _send_to_mcp_service(self, service_name: str, event: NotificationEvent):
        """Send event to specific MCP service."""
        if service_name == "whatsapp":
            self._send_whatsapp_notification(event)
        elif service_name == "org-roam":
            self._capture_to_org_roam(event)
        elif service_name == "browser":
            self._trigger_browser_action(event)
    
    def _send_whatsapp_notification(self, event: NotificationEvent):
        """Send notification via WhatsApp MCP."""
        # This would integrate with the actual WhatsApp MCP server
        # For now, store the notification for later processing
        notification_data = {
            "service": "whatsapp",
            "event_type": event.event_type,
            "message": event.message,
            "context": event.context,
            "priority": event.priority,
            "timestamp": event.timestamp.isoformat()
        }
        
        # Write to notification file that can be picked up by WhatsApp MCP
        notifications_file = self.mcp_config_dir / "whatsapp_queue.json"
        notifications = []
        if notifications_file.exists():
            with open(notifications_file) as f:
                notifications = json.load(f)
        
        notifications.append(notification_data)
        with open(notifications_file, 'w') as f:
            json.dump(notifications, f, indent=2)
    
    def _capture_to_org_roam(self, event: NotificationEvent):
        """Capture event to org-roam knowledge base."""
        capture_data = {
            "service": "org-roam",
            "event_type": event.event_type,
            "title": f"UCF Event: {event.event_type}",
            "content": event.message,
            "context": event.context,
            "timestamp": event.timestamp.isoformat(),
            "tags": ["ucf", event.event_type, event.priority]
        }
        
        # Write to org-roam capture file
        captures_file = self.mcp_config_dir / "org_roam_captures.json"
        captures = []
        if captures_file.exists():
            with open(captures_file) as f:
                captures = json.load(f)
        
        captures.append(capture_data)
        with open(captures_file, 'w') as f:
            json.dump(captures, f, indent=2)
    
    def _trigger_browser_action(self, event: NotificationEvent):
        """Trigger browser-based action."""
        action_data = {
            "service": "browser",
            "event_type": event.event_type,
            "action": event.context.get("browser_action", "navigate"),
            "params": event.context,
            "timestamp": event.timestamp.isoformat()
        }
        
        # Write to browser actions file
        actions_file = self.mcp_config_dir / "browser_actions.json"
        actions = []
        if actions_file.exists():
            with open(actions_file) as f:
                actions = json.load(f)
        
        actions.append(action_data)
        with open(actions_file, 'w') as f:
            json.dump(actions, f, indent=2)
    
    # UCF-specific integration methods
    
    def notify_task_started(self, task_name: str, persona: str, team: List[str]):
        """Notify about task start with UCF context."""
        event = NotificationEvent(
            event_type="task_started",
            message=f"Task '{task_name}' started with persona '{persona}'",
            context={
                "task_name": task_name,
                "persona": persona,
                "team": team,
                "ucf_event": True
            },
            priority="medium"
        )
        self.emit_event(event)
    
    def notify_task_completed(self, task_name: str, results: Dict[str, Any]):
        """Notify about task completion."""
        event = NotificationEvent(
            event_type="task_completed",
            message=f"Task '{task_name}' completed successfully",
            context={
                "task_name": task_name,
                "results": results,
                "ucf_event": True
            },
            priority="high"
        )
        self.emit_event(event)
    
    def notify_team_assembled(self, project: str, team: List[str], session_name: str):
        """Notify about team assembly for orchestration."""
        event = NotificationEvent(
            event_type="team_assembled",
            message=f"Team assembled for project '{project}': {', '.join(team)}",
            context={
                "project": project,
                "team": team,
                "session_name": session_name,
                "ucf_event": True
            },
            priority="medium"
        )
        self.emit_event(event)
    
    def capture_decision(self, decision: str, context: Dict[str, Any], persona: str):
        """Capture important decisions to knowledge base."""
        event = NotificationEvent(
            event_type="decision_documented",
            message=f"Decision captured: {decision}",
            context={
                "decision": decision,
                "context": context,
                "persona": persona,
                "ucf_event": True,
                "browser_action": "create_knowledge_node"
            },
            priority="medium"
        )
        self.emit_event(event)
    
    def capture_pattern(self, pattern_name: str, description: str, examples: List[str]):
        """Capture reusable patterns to knowledge base."""
        event = NotificationEvent(
            event_type="pattern_identified",
            message=f"Pattern identified: {pattern_name}",
            context={
                "pattern_name": pattern_name,
                "description": description,
                "examples": examples,
                "ucf_event": True
            },
            priority="low"
        )
        self.emit_event(event)
    
    def notify_error(self, error_type: str, message: str, context: Dict[str, Any]):
        """Notify about errors with high priority."""
        event = NotificationEvent(
            event_type="error_occurred",
            message=f"Error in UCF: {error_type} - {message}",
            context={
                "error_type": error_type,
                "error_message": message,
                "context": context,
                "ucf_event": True
            },
            priority="high"
        )
        self.emit_event(event)
    
    def notify_milestone(self, milestone: str, progress: float, context: Dict[str, Any]):
        """Notify about milestone achievements."""
        event = NotificationEvent(
            event_type="milestone_reached",
            message=f"Milestone reached: {milestone} ({progress:.0%} complete)",
            context={
                "milestone": milestone,
                "progress": progress,
                "context": context,
                "ucf_event": True
            },
            priority="medium"
        )
        self.emit_event(event)
    
    # Integration management methods
    
    def get_integrations(self) -> Dict[str, MCPIntegration]:
        """Get all configured MCP integrations."""
        return self._integrations.copy()
    
    def get_integration_status(self, service_name: str) -> Dict[str, Any]:
        """Get status of specific MCP integration."""
        if service_name not in self._integrations:
            return {"status": "not_configured"}
        
        integration = self._integrations[service_name]
        
        # Check for pending notifications/actions
        pending_count = 0
        if service_name == "whatsapp":
            queue_file = self.mcp_config_dir / "whatsapp_queue.json"
            if queue_file.exists():
                with open(queue_file) as f:
                    pending_count = len(json.load(f))
        elif service_name == "org-roam":
            captures_file = self.mcp_config_dir / "org_roam_captures.json"
            if captures_file.exists():
                with open(captures_file) as f:
                    pending_count = len(json.load(f))
        elif service_name == "browser":
            actions_file = self.mcp_config_dir / "browser_actions.json"
            if actions_file.exists():
                with open(actions_file) as f:
                    pending_count = len(json.load(f))
        
        return {
            "status": "configured",
            "capabilities": integration.capabilities,
            "auto_notify": integration.auto_notify,
            "pending_items": pending_count,
            "persona_affinity": integration.persona_affinity
        }
    
    def flush_notifications(self, service_name: Optional[str] = None):
        """Flush pending notifications for a service or all services."""
        if service_name:
            self._flush_service_notifications(service_name)
        else:
            for name in self._integrations.keys():
                self._flush_service_notifications(name)
    
    def _flush_service_notifications(self, service_name: str):
        """Flush notifications for a specific service."""
        if service_name == "whatsapp":
            queue_file = self.mcp_config_dir / "whatsapp_queue.json"
            if queue_file.exists():
                queue_file.unlink()
        elif service_name == "org-roam":
            captures_file = self.mcp_config_dir / "org_roam_captures.json"
            if captures_file.exists():
                captures_file.unlink()
        elif service_name == "browser":
            actions_file = self.mcp_config_dir / "browser_actions.json"
            if actions_file.exists():
                actions_file.unlink()
    
    def get_notification_history(self, limit: int = 50) -> List[Dict[str, Any]]:
        """Get recent notification history."""
        return [
            {
                "event_type": event.event_type,
                "message": event.message,
                "context": event.context,
                "priority": event.priority,
                "timestamp": event.timestamp.isoformat()
            }
            for event in self._notification_queue[-limit:]
        ]